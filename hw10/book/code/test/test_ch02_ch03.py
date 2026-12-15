"""第 2 章（messages 就是記憶）與第 3 章（文字標籤工具）的互動迴圈。"""

import subprocess
import unittest
from unittest import mock

from helpers import fake_llm, run_main, temp_workdir, text, user_contents


class Ch02MessagesTest(unittest.TestCase):
    def test_啟動時說明指令與離開方式(self):
        with fake_llm([]):
            out, _ = run_main("ch02_messages.py", ["exit"])
        for word in ("/show", "/forget", "/amnesia", "/exit"):
            self.assertIn(word, out.splitlines()[0])

    def test_各種離開寫法都不會送給模型(self):
        for word in ("exit", "quit", "/exit", "/quit", "EXIT", "/Exit"):
            with self.subTest(word=word), fake_llm([]) as fake:
                run_main("ch02_messages.py", [word, "這句不該被讀到"])
                self.assertEqual(fake.calls, [])

    def test_未知的斜線指令不送給模型(self):
        with fake_llm([]) as fake:
            out, _ = run_main("ch02_messages.py", ["/help", "exit"])
        self.assertEqual(fake.calls, [])
        self.assertIn("未知指令：/help", out)

    def test_每次都重送完整歷史(self):
        with fake_llm([text("嗨"), text("你叫小明")]) as fake:
            out, _ = run_main("ch02_messages.py", ["我叫小明", "我叫什麼？", "exit"])
        self.assertEqual(user_contents(fake.calls[1]["messages"]), ["我叫小明", "我叫什麼？"])
        self.assertIn("這次送出 2 則訊息", out)
        self.assertIn("這次送出 4 則訊息", out)

    def test_forget_清空後只剩_system(self):
        with fake_llm([text("嗨"), text("不知道")]) as fake:
            run_main("ch02_messages.py", ["我叫小明", "/forget", "我叫什麼？", "exit"])
        self.assertEqual(user_contents(fake.calls[1]["messages"]), ["我叫什麼？"])

    def test_amnesia_模式只送_system_加最新一句(self):
        with fake_llm([text("嗨"), text("不知道")]) as fake:
            out, _ = run_main("ch02_messages.py", ["我叫小明", "/amnesia", "我叫什麼？", "exit"])
        sent = fake.calls[1]["messages"]
        self.assertEqual([m["role"] for m in sent], ["system", "user"])
        self.assertIn("這次送出 2 則訊息", out.split("失憶模式：開")[1])

    def test_按_Ctrl_D_正常離開不噴錯(self):
        with fake_llm([]):
            run_main("ch02_messages.py", [])  # 沒有答案 → input 丟 EOFError

    def test_按_Ctrl_C_正常離開不噴錯(self):
        with fake_llm([]):
            run_main("ch02_messages.py", [KeyboardInterrupt()])

    def test_API_出錯不會讓程式崩潰_也不留下沒回答的訊息(self):
        with fake_llm([RuntimeError("HTTP 500：伺服器錯誤"), text("你好")]) as fake:
            out, _ = run_main("ch02_messages.py", ["第一句", "第二句", "exit"])
        self.assertIn("HTTP 500", out)
        self.assertEqual(user_contents(fake.calls[1]["messages"]), ["第二句"])


class Ch03TextToolsTest(unittest.TestCase):
    def run_ch03(self, replies, answers):
        with temp_workdir(), fake_llm(replies) as fake:
            out, keyboard = run_main("ch03_text_tools.py", answers)
        return out, keyboard, fake

    def test_沒有輸出的指令會回報結束碼(self):
        out, _, fake = self.run_ch03([text("<shell>touch test.md</shell>"), text("已建立 test.md")],
                                     ["建 test.md", "y", "exit"])
        fed_back = fake.calls[1]["messages"][-1]
        self.assertEqual(fed_back["role"], "user")
        self.assertIn("結束碼 0", fed_back["content"])
        self.assertIn("已建立 test.md", out)

    def test_system_prompt_要求做完就停(self):
        _, _, fake = self.run_ch03([text("好")], ["嗨", "exit"])
        system = fake.calls[0]["messages"][0]["content"]
        self.assertIn("不要重複執行", system)

    def test_使用者拒絕時告訴模型(self):
        _, _, fake = self.run_ch03([text("<shell>rm a</shell>"), text("好，不刪")], ["刪 a", "n", "exit"])
        self.assertIn("使用者拒絕執行", fake.calls[1]["messages"][-1]["content"])

    def test_模型一直要執行指令時_最多_MAX_ROUNDS_回合(self):
        replies = [text("<shell>ls</shell>")] * 5
        out, _, fake = self.run_ch03(replies, ["看看", "n", "n", "n", "n", "n", "exit"])
        self.assertEqual(len(fake.calls), 5)
        self.assertIn("已達最大回合數", out)

    def test_指令逾時不會讓程式崩潰(self):
        timeout = subprocess.TimeoutExpired(cmd="sleep 999", timeout=30)
        with mock.patch("subprocess.run", side_effect=timeout):
            _, _, fake = self.run_ch03([text("<shell>sleep 999</shell>"), text("逾時了")],
                                       ["等一下", "y", "exit"])
        self.assertIn("逾時", fake.calls[1]["messages"][-1]["content"])

    def test_按_Ctrl_D_正常離開不噴錯(self):
        self.run_ch03([], [])

    def test_API_出錯不會讓程式崩潰(self):
        out, _, fake = self.run_ch03([RuntimeError("HTTP 429：太多請求"), text("嗨")], ["一", "二", "exit"])
        self.assertIn("HTTP 429", out)
        self.assertEqual(user_contents(fake.calls[1]["messages"]), ["二"])


if __name__ == "__main__":
    unittest.main()
