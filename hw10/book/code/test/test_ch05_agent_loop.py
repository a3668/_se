"""第 5 章：run_agent() 迴圈、工具執行器、互動主程式。"""

import subprocess
import unittest
from unittest import mock

import helpers  # noqa: F401  先設定 sys.path 與假 API key，才能 import 範例
import ch05_agent_loop as ch05
import llm
from helpers import (assert_tool_pairs_valid, calls, fake_llm, run_main, scripted_input,
                     temp_workdir, text, user_contents)


def quiet(*_):
    pass


class RunAgentTest(unittest.TestCase):
    def setUp(self):
        self.executed = []

    def execute(self, name, args):
        self.executed.append((name, args))
        return f"{name} 的結果"

    def run_agent(self, replies, **kwargs):
        messages = [{"role": "system", "content": "s"}, {"role": "user", "content": "u"}]
        with fake_llm(replies) as fake:
            answer = ch05.run_agent(messages, ch05.TOOLS, self.execute, log=quiet, **kwargs)
        return answer, messages, fake

    def test_沒有_tool_calls_就回傳答案(self):
        answer, messages, fake = self.run_agent([text("完成")])
        self.assertEqual(answer, "完成")
        self.assertEqual(len(fake.calls), 1)
        self.assertEqual(messages[-1], {"role": "assistant", "content": "完成"})

    def test_content_是_None_時回傳空字串(self):
        answer, _, _ = self.run_agent([{"role": "assistant", "content": None}])
        self.assertEqual(answer, "")

    def test_一次多個工具_每個都回填對應的_id(self):
        answer, messages, _ = self.run_agent([
            calls(("list_files", {"path": "."}), ("read_file", {"path": "a.py"})),
            text("看完了"),
        ])
        self.assertEqual(answer, "看完了")
        self.assertEqual(self.executed, [("list_files", {"path": "."}), ("read_file", {"path": "a.py"})])
        assert_tool_pairs_valid(self, messages)

    def test_參數不是合法_JSON_回報錯誤讓模型重來(self):
        _, messages, _ = self.run_agent([calls(("read_file", "{path: a.py")), text("重來")])
        self.assertEqual(self.executed, [])
        self.assertIn("不是合法 JSON", messages[3]["content"])
        assert_tool_pairs_valid(self, messages)

    def test_參數是合法_JSON_但不是物件也要擋下(self):
        for raw in ("null", "[]", '"a.py"', "3"):
            with self.subTest(arguments=raw):
                self.executed.clear()
                _, messages, _ = self.run_agent([calls(("read_file", raw)), text("重來")])
                self.assertEqual(self.executed, [])
                self.assertIn("錯誤", messages[3]["content"])

    def test_工具輸出過長會截斷(self):
        def execute(name, args):
            return "x" * (ch05.MAX_TOOL_OUTPUT + 500)

        messages = [{"role": "system", "content": "s"}, {"role": "user", "content": "u"}]
        with fake_llm([calls(("read_file", {"path": "big"})), text("好")]):
            ch05.run_agent(messages, ch05.TOOLS, execute, log=quiet)
        result = messages[3]["content"]
        self.assertLess(len(result), ch05.MAX_TOOL_OUTPUT + 100)
        self.assertIn(f"原長 {ch05.MAX_TOOL_OUTPUT + 500} 字", result)

    def test_達到最大步數就停_而且歷史仍然合法(self):
        replies = [calls(("list_files", {"path": "."})) for _ in range(3)]
        answer, messages, fake = self.run_agent(replies, max_steps=3)
        self.assertEqual(len(fake.calls), 3)
        self.assertIn("已達最大步數 3", answer)
        assert_tool_pairs_valid(self, messages)

    def test_送回去的_assistant_訊息不帶額外欄位(self):
        reply = calls(("list_files", {"path": "."}))
        reply["reasoning_content"] = "想了很久"
        _, messages, _ = self.run_agent([reply, text("好")])
        self.assertNotIn("reasoning_content", messages[2])


class ExecuteToolTest(unittest.TestCase):
    def test_讀不存在的檔案回傳錯誤而不是崩潰(self):
        with temp_workdir():
            self.assertTrue(ch05.execute_tool("read_file", {"path": "nope.txt"}).startswith("錯誤："))

    def test_沒有這個工具(self):
        self.assertIn("沒有叫 delete_all 的工具", ch05.execute_tool("delete_all", {}))

    def test_shell_要先問_拒絕就不執行(self):
        with scripted_input(["n"]), mock.patch.object(ch05, "raw_run_shell") as run:
            self.assertIn("拒絕", ch05.execute_tool("run_shell", {"command": "touch a"}))
        run.assert_not_called()

    def test_shell_回報結束碼(self):
        with temp_workdir(), scripted_input(["y"]):
            self.assertTrue(ch05.execute_tool("run_shell", {"command": "true"}).startswith("exit=0"))

    def test_shell_逾時回報錯誤(self):
        timeout = subprocess.TimeoutExpired(cmd="sleep 999", timeout=60)
        with scripted_input(["y"]), mock.patch("subprocess.run", side_effect=timeout):
            self.assertTrue(ch05.execute_tool("run_shell", {"command": "sleep 999"}).startswith("錯誤："))

    def test_list_files_有預設路徑(self):
        with temp_workdir():
            open("a.txt", "w").close()
            self.assertEqual(ch05.execute_tool("list_files", {}), "a.txt")


class Ch05MainTest(unittest.TestCase):
    def test_啟動提示與離開(self):
        with fake_llm([]) as fake:
            out, _ = run_main("ch05_agent_loop.py", ["/exit"])
        self.assertIn("/exit", out.splitlines()[0])
        self.assertEqual(fake.calls, [])

    def test_未知斜線指令不送給模型(self):
        with fake_llm([]) as fake:
            out, _ = run_main("ch05_agent_loop.py", ["/clear", "exit"])
        self.assertEqual(fake.calls, [])
        self.assertIn("未知指令：/clear", out)

    def test_按_Ctrl_D_正常離開不噴錯(self):
        with fake_llm([]):
            run_main("ch05_agent_loop.py", [])

    def test_API_出錯不崩潰_並撤掉這一輪的半成品(self):
        # 第一輪：模型先要了工具，第二次呼叫時 API 掛掉
        replies = [calls(("list_files", {"path": "."})), RuntimeError("HTTP 502"), text("你好")]
        with temp_workdir(), fake_llm(replies) as fake:
            out, _ = run_main("ch05_agent_loop.py", ["看看", "嗨", "exit"])
        self.assertIn("HTTP 502", out)
        last = fake.calls[-1]["messages"]
        self.assertEqual([m["role"] for m in last], ["system", "user"])
        self.assertEqual(user_contents(last), ["嗨"])

    def test_執行中按_Ctrl_C_只中斷這一輪(self):
        replies = [calls(("run_shell", {"command": "sleep 999"})), text("你好")]
        with temp_workdir(), fake_llm(replies) as fake:
            out, _ = run_main("ch05_agent_loop.py", ["跑", KeyboardInterrupt(), "嗨", "exit"])
        self.assertIn("中斷", out)
        self.assertEqual(user_contents(fake.calls[-1]["messages"]), ["嗨"])


class LlmModuleTest(unittest.TestCase):
    def test_HTTP_錯誤轉成看得懂的訊息(self):
        import io
        import urllib.error

        err = urllib.error.HTTPError("u", 401, "Unauthorized", {}, io.BytesIO(b'{"error":"bad key"}'))
        with mock.patch("urllib.request.urlopen", side_effect=err):
            with self.assertRaises(RuntimeError) as ctx:
                llm.chat([{"role": "user", "content": "hi"}])
        self.assertIn("HTTP 401", str(ctx.exception))
        self.assertIn("bad key", str(ctx.exception))

    def test_assistant_message_只留標準欄位(self):
        msg = {"role": "assistant", "content": "a", "reasoning_content": "r", "refusal": None}
        self.assertEqual(llm.assistant_message(msg), {"role": "assistant", "content": "a"})


if __name__ == "__main__":
    unittest.main()
