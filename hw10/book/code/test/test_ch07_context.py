"""第 7 章：壓縮（短期記憶）與 remember（長期記憶）。"""

import os
import unittest
from unittest import mock

import helpers  # noqa: F401  先設定 sys.path 與假 API key，才能 import 範例
import ch07_context as ch07
from helpers import assert_tool_pairs_valid, calls, fake_llm, run_main, temp_workdir, text


def tool_round(question, tool_name="list_files"):
    """一輪完整對話：user → assistant(tool_calls) → tool → assistant(答案)。"""
    call = calls((tool_name, {"path": "."}))
    call_id = call["tool_calls"][0]["id"]
    return [
        {"role": "user", "content": question},
        call,
        {"role": "tool", "tool_call_id": call_id, "content": "a.py"},
        {"role": "assistant", "content": f"{question} 的答案"},
    ]


def conversation(turns):
    messages = [{"role": "system", "content": "系統"}]
    for i in range(turns):
        messages += tool_round(f"問題{i}")
    return messages


class CompactTest(unittest.TestCase):
    def test_回合太少不壓縮(self):
        messages = conversation(ch07.KEEP_LAST_USER_TURNS)
        with fake_llm([]) as fake:
            self.assertFalse(ch07.compact(messages))
        self.assertEqual(fake.calls, [])

    def test_切點落在_user_訊息上(self):
        system, head, tail = ch07.split_for_compact(conversation(4))
        self.assertEqual(system[0]["role"], "system")
        self.assertEqual(tail[0], {"role": "user", "content": "問題2"})
        self.assertEqual(len(head), 8)

    def test_壓縮後保留最近幾輪原文_而且沒有孤兒_tool_訊息(self):
        messages = conversation(4)
        with fake_llm([text("前兩輪問了問題0、問題1")]) as fake:
            self.assertTrue(ch07.compact(messages))

        self.assertEqual(messages[0]["content"], "系統")
        self.assertIn("前兩輪問了問題0、問題1", messages[1]["content"])
        self.assertEqual([m["content"] for m in messages if m["role"] == "user"], ["問題2", "問題3"])
        assert_tool_pairs_valid(self, messages)

        prompt = fake.calls[0]["messages"][0]["content"]
        self.assertIn("問題0", prompt)
        self.assertIn("list_files", prompt)
        self.assertIsNone(fake.calls[0]["tools"])  # 摘要時不給工具

    def test_摘要失敗時不會把對話弄壞(self):
        messages = conversation(4)
        with fake_llm([{"role": "assistant", "content": None}]):
            ch07.compact(messages)
        assert_tool_pairs_valid(self, messages)
        self.assertIn("摘要失敗", messages[1]["content"])


class MemoryTest(unittest.TestCase):
    def setUp(self):
        self._cwd = temp_workdir()
        workdir = self._cwd.__enter__()
        self.addCleanup(self._cwd.__exit__, None, None, None)
        self.memory_file = os.path.join(workdir, "memory.md")
        patcher = mock.patch.object(ch07, "MEMORY_FILE", self.memory_file)
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_沒有記憶檔時是空的(self):
        self.assertEqual(ch07.load_memory(), "")
        self.assertNotIn("<memory>", ch07.build_system())

    def test_記住後寫進檔案_重複的不再寫(self):
        self.assertIn("已記住", ch07.remember("我喜歡 tabs"))
        self.assertIn("已經記過了", ch07.remember("  我喜歡 tabs  "))
        with open(self.memory_file, encoding="utf-8") as f:
            self.assertEqual(f.read(), "- 我喜歡 tabs\n")

    def test_多行的事實壓成一行(self):
        ch07.remember("第一行\n第二行")
        self.assertEqual(ch07.load_memory().splitlines(), ["- 第一行 第二行"])

    def test_空的事實不寫入(self):
        self.assertNotIn("已記住", ch07.remember("   "))
        self.assertEqual(ch07.load_memory(), "")

    def test_記憶放進_system_prompt(self):
        ch07.remember("專案用 Bun")
        self.assertIn("<memory>\n- 專案用 Bun\n</memory>", ch07.build_system())

    def test_execute_把_remember_和其他工具分開處理(self):
        self.assertIn("已記住", ch07.execute("remember", {"fact": "x"}))
        with mock.patch.object(ch07, "guarded_execute", return_value="交給守門員") as guard:
            self.assertEqual(ch07.execute("list_files", {"path": "."}), "交給守門員")
        guard.assert_called_once_with("list_files", {"path": "."})


class Ch07MainTest(unittest.TestCase):
    def test_斜線指令都不送給模型(self):
        with temp_workdir(), fake_llm([]) as fake:
            out, _ = run_main("ch07_context.py", ["/context", "/compact", "/memory", "/nope", "exit"])
        self.assertEqual(fake.calls, [])
        first = out.splitlines()[0]
        for word in ("/context", "/compact", "/memory", "/exit"):
            self.assertIn(word, first)
        self.assertIn("太短，不需要壓縮", out)
        self.assertIn("未知指令：/nope", out)

    def test_超過預算時先自動壓縮再送出(self):
        long_answer = "很長的回答" * 2000
        replies = [text(long_answer), text(long_answer), text(long_answer), text("摘要"), text("第四題答案")]
        with temp_workdir(), fake_llm(replies) as fake:
            out, _ = run_main("ch07_context.py", ["一", "二", "三", "四", "exit"])
        self.assertIn("自動壓縮", out)
        summary_call, last_call = fake.calls[3], fake.calls[4]
        self.assertIsNone(summary_call["tools"])
        sent_users = [m["content"] for m in last_call["messages"] if m["role"] == "user"]
        self.assertEqual(sent_users, ["二", "三", "四"])  # 第一輪被摘要取代
        self.assertIn("摘要", last_call["messages"][1]["content"])

    def test_按_Ctrl_D_正常離開不噴錯(self):
        with temp_workdir(), fake_llm([]):
            run_main("ch07_context.py", [])


if __name__ == "__main__":
    unittest.main()
