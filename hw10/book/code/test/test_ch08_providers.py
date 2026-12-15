"""第 8 章：內部格式 ↔ OpenAI / Anthropic 格式的轉換（純函式，不連網）。"""

import json
import unittest

import helpers  # noqa: F401  先設定 sys.path，才能 import 範例
import ch08_providers as ch08
from helpers import run_main


class ToOpenAITest(unittest.TestCase):
    def setUp(self):
        self.body = ch08.to_openai(ch08.conversation, ch08.tools)

    def test_arguments_是_JSON_字串(self):
        call = self.body["messages"][2]["tool_calls"][0]
        self.assertEqual(call["type"], "function")
        self.assertIsInstance(call["function"]["arguments"], str)
        self.assertEqual(json.loads(call["function"]["arguments"]), {"path": "."})

    def test_工具結果是_role_tool(self):
        self.assertEqual(self.body["messages"][3],
                         {"role": "tool", "content": "a.py\nb.py", "tool_call_id": "call_1"})

    def test_system_留在_messages_裡(self):
        self.assertEqual(self.body["messages"][0]["role"], "system")

    def test_工具說明包一層_function(self):
        self.assertEqual(self.body["tools"][0]["function"]["parameters"], ch08.tools[0]["schema"])


class ToAnthropicTest(unittest.TestCase):
    def setUp(self):
        self.body = ch08.to_anthropic(ch08.conversation, ch08.tools)

    def test_system_拿出來放頂層(self):
        self.assertEqual(self.body["system"], "你是助理。")
        self.assertNotIn("system", [m["role"] for m in self.body["messages"]])

    def test_tool_use_的_input_是物件(self):
        block = self.body["messages"][1]["content"][0]
        self.assertEqual(block, {"type": "tool_use", "id": "call_1", "name": "list_files", "input": {"path": "."}})

    def test_工具結果放在_user_訊息的_tool_result_區塊(self):
        self.assertEqual(self.body["messages"][2], {"role": "user", "content": [
            {"type": "tool_result", "tool_use_id": "call_1", "content": "a.py\nb.py"}]})

    def test_max_tokens_必填(self):
        self.assertIn("max_tokens", self.body)

    def test_一次多個工具的結果要放在同一則_user_訊息(self):
        conv = [
            {"role": "user", "content": "讀兩個檔"},
            {"role": "assistant", "content": None, "tool_calls": [
                {"id": "t1", "name": "read_file", "arguments": {"path": "a"}},
                {"id": "t2", "name": "read_file", "arguments": {"path": "b"}}]},
            {"role": "tool", "tool_call_id": "t1", "content": "A"},
            {"role": "tool", "tool_call_id": "t2", "content": "B"},
        ]
        messages = ch08.to_anthropic(conv, [])["messages"]
        self.assertEqual([m["role"] for m in messages], ["user", "assistant", "user"])
        self.assertEqual([b["tool_use_id"] for b in messages[2]["content"]], ["t1", "t2"])

    def test_角色要一來一往(self):
        roles = [m["role"] for m in self.body["messages"]]
        self.assertTrue(all(a != b for a, b in zip(roles, roles[1:])), roles)


class NormalizeTest(unittest.TestCase):
    def test_兩家的工具呼叫正規化後一樣(self):
        a = ch08.normalize_openai(ch08.openai_response)
        b = ch08.normalize_anthropic(ch08.anthropic_response)
        self.assertEqual(a.keys(), b.keys())
        self.assertEqual(a["finish"], b["finish"])
        strip_id = lambda calls: [{k: v for k, v in c.items() if k != "id"} for c in calls]  # noqa: E731
        self.assertEqual(strip_id(a["tool_calls"]), strip_id(b["tool_calls"]))

    def test_兩家的純文字回答正規化後一樣(self):
        a = ch08.normalize_openai({"choices": [{"finish_reason": "stop",
                                                "message": {"role": "assistant", "content": "好"}}]})
        b = ch08.normalize_anthropic({"stop_reason": "end_turn", "content": [{"type": "text", "text": "好"}]})
        self.assertEqual(a, b)

    def test_兩家的長度截斷正規化後一樣(self):
        a = ch08.normalize_openai({"choices": [{"finish_reason": "length",
                                                "message": {"role": "assistant", "content": "好"}}]})
        b = ch08.normalize_anthropic({"stop_reason": "max_tokens", "content": [{"type": "text", "text": "好"}]})
        self.assertEqual(a["finish"], b["finish"])

    def test_OpenAI_空_arguments_當成空物件(self):
        resp = {"choices": [{"finish_reason": "tool_calls", "message": {"content": None, "tool_calls": [
            {"id": "c", "type": "function", "function": {"name": "pwd", "arguments": ""}}]}}]}
        self.assertEqual(ch08.normalize_openai(resp)["tool_calls"][0]["arguments"], {})


class Ch08MainTest(unittest.TestCase):
    def test_不連網也能跑完(self):
        out, _ = run_main("ch08_providers.py")
        self.assertIn("Anthropic 回應 → 內部格式", out)


if __name__ == "__main__":
    unittest.main()
