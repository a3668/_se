"""測試共用工具：假的模型、假的鍵盤輸入、在 __main__ 模式跑範例程式。

所有測試都不連網：llm.chat 會被換成 FakeLLM，照劇本回傳 assistant 訊息。
執行方式（在 book/code 底下）：python -m unittest discover -s test
"""

import contextlib
import copy
import io
import itertools
import json
import os
import runpy
import sys
import tempfile
from unittest import mock

CODE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if CODE_DIR not in sys.path:
    sys.path.insert(0, CODE_DIR)
# 強制用假 key、預設網址：就算環境裡有真的 key，測試也絕不會打到真的 API
os.environ["NVIDIA_API_KEY"] = "test-key"
for name in ("LLM_API_KEY", "LLM_BASE_URL", "LLM_MODEL"):
    os.environ.pop(name, None)

import llm  # noqa: E402

REAL_CHAT = llm.chat
_ids = itertools.count(1)


# ─── 劇本裡的模型回覆 ───

def text(content):
    """模型直接回答文字。"""
    return {"role": "assistant", "content": content}


def calls(*pairs, content=None):
    """模型要求呼叫工具。pairs 是 (工具名, 參數)；參數給 str 就原樣當 arguments。"""
    return {
        "role": "assistant",
        "content": content,
        "tool_calls": [{
            "id": f"call_{next(_ids)}",
            "type": "function",
            "function": {"name": name, "arguments": args if isinstance(args, str) else json.dumps(args)},
        } for name, args in pairs],
    }


class FakeLLM:
    """取代 llm.chat。replies 可以是清單（依序回傳），或 callable(messages, tools)。

    回覆是 Exception 時直接丟出，用來模擬 API 錯誤。
    每次呼叫都把送出的 messages 深拷貝一份記在 self.calls。
    """

    def __init__(self, replies):
        self.replies = replies if callable(replies) else list(replies)
        self.calls = []

    def __call__(self, messages, tools=None, **kwargs):
        self.calls.append({"messages": copy.deepcopy(messages), "tools": tools})
        if callable(self.replies):
            reply = self.replies(messages, tools)
        elif self.replies:
            reply = self.replies.pop(0)
        else:
            raise AssertionError(f"劇本用完了，模型卻被呼叫了第 {len(self.calls)} 次")
        if isinstance(reply, BaseException):
            raise reply
        return copy.deepcopy(reply)


@contextlib.contextmanager
def fake_llm(replies):
    """把 llm.chat 以及所有 `from llm import chat` 拿到的參照一起換掉。"""
    fake = FakeLLM(replies)
    with contextlib.ExitStack() as stack:
        stack.enter_context(mock.patch.object(llm, "chat", fake))
        for mod in list(sys.modules.values()):
            if mod is not llm and getattr(mod, "chat", None) is REAL_CHAT:
                stack.enter_context(mock.patch.object(mod, "chat", fake))
        yield fake


class ScriptedInput:
    """取代 input()。答案用完就丟 EOFError，等同使用者按 Ctrl+D。"""

    def __init__(self, answers):
        self.answers = list(answers)
        self.prompts = []

    def __call__(self, prompt=""):
        self.prompts.append(prompt)
        if not self.answers:
            raise EOFError
        answer = self.answers.pop(0)
        if isinstance(answer, BaseException):
            raise answer
        return answer


@contextlib.contextmanager
def scripted_input(answers):
    keyboard = ScriptedInput(answers)
    with mock.patch("builtins.input", keyboard):
        yield keyboard


def run_main(filename, answers=(), argv=None):
    """用 __main__ 模式跑一支範例程式，回傳 (stdout, ScriptedInput)。"""
    out = io.StringIO()
    keyboard = ScriptedInput(answers)
    with mock.patch("builtins.input", keyboard), \
            mock.patch.object(sys, "argv", [filename] + list(argv or [])), \
            contextlib.redirect_stdout(out):
        try:
            runpy.run_path(os.path.join(CODE_DIR, filename), run_name="__main__")
        except SystemExit as e:
            if e.code not in (None, 0):
                raise
        except KeyboardInterrupt:
            # 不能讓 KeyboardInterrupt 原樣丟出去，unittest 會整批中止
            raise AssertionError("程式沒有處理 Ctrl+C，直接噴出 KeyboardInterrupt") from None
    return out.getvalue(), keyboard


@contextlib.contextmanager
def temp_workdir():
    """切到一個空的暫存資料夾，結束後切回來並刪掉。"""
    old = os.getcwd()
    with tempfile.TemporaryDirectory() as tmp:
        os.chdir(tmp)
        try:
            yield os.getcwd()  # macOS 上 /var 會被解成 /private/var，用 getcwd 才一致
        finally:
            os.chdir(old)


def user_contents(messages):
    return [m["content"] for m in messages if m["role"] == "user"]


def assert_tool_pairs_valid(test, messages):
    """每個 tool_call 後面都要有對應 id 的 tool 訊息，tool 訊息也不能找不到呼叫者。"""
    pending = set()
    for m in messages:
        if m["role"] == "tool":
            test.assertIn(m["tool_call_id"], pending, f"孤兒 tool 訊息：{m}")
            pending.discard(m["tool_call_id"])
            continue
        test.assertFalse(pending, f"有 tool_call 沒拿到結果就換下一則：{pending}")
        for c in m.get("tool_calls") or []:
            pending.add(c["id"])
    test.assertFalse(pending, f"結尾還有 tool_call 沒有結果：{pending}")
