"""第 1 章（單次 HTTP 請求）與第 4 章（一輪 tool calling）。"""

import io
import json
import unittest
from unittest import mock

from helpers import calls, fake_llm, run_main, temp_workdir, text


class FakeHTTPResponse(io.BytesIO):
    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False


class Ch01ApiTest(unittest.TestCase):
    def test_送出正確的_request_並印出回答(self):
        sent = {}

        def fake_urlopen(req, timeout=None):
            sent["url"] = req.full_url
            sent["headers"] = dict(req.header_items())
            sent["body"] = json.loads(req.data.decode())
            return FakeHTTPResponse(json.dumps({
                "choices": [{"message": {"role": "assistant", "content": "因為瑞利散射。"}}],
                "usage": {"prompt_tokens": 10, "completion_tokens": 5},
            }).encode())

        with mock.patch("urllib.request.urlopen", fake_urlopen):
            out, _ = run_main("ch01_api.py", argv=["天空為什麼是藍的？"])

        self.assertTrue(sent["url"].endswith("/chat/completions"))
        self.assertEqual(sent["headers"]["Authorization"], "Bearer test-key")
        self.assertEqual(sent["body"]["messages"], [{"role": "user", "content": "天空為什麼是藍的？"}])
        self.assertIn("model", sent["body"])
        self.assertIn("因為瑞利散射。", out)
        self.assertIn("completion_tokens", out)


class Ch04ToolCallingTest(unittest.TestCase):
    def test_工具結果用_role_tool_加_id_送回去(self):
        with temp_workdir(), fake_llm([calls(("list_files", {"path": "."})), text("沒有檔案。")]) as fake:
            out, _ = run_main("ch04_tool_calling.py")

        self.assertEqual(len(fake.calls), 2)
        second = fake.calls[1]["messages"]
        call_id = second[1]["tool_calls"][0]["id"]
        self.assertEqual(second[2], {"role": "tool", "tool_call_id": call_id, "content": "（空資料夾）"})
        self.assertIn("沒有檔案。", out)

    def test_模型沒呼叫工具就直接結束(self):
        with fake_llm([text("我直接回答。")]) as fake:
            out, _ = run_main("ch04_tool_calling.py")
        self.assertEqual(len(fake.calls), 1)
        self.assertIn("我直接回答。", out)

    def test_模型多給了不認識的參數也不會崩潰(self):
        reply = calls(("list_files", {"path": ".", "recursive": True}))
        with temp_workdir(), fake_llm([reply, text("好了。")]) as fake:
            run_main("ch04_tool_calling.py")
        self.assertEqual(fake.calls[1]["messages"][-1]["role"], "tool")


if __name__ == "__main__":
    unittest.main()
