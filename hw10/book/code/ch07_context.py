"""第 7 章：Context 管理 —— 短期記憶會滿，長期記憶要存檔。

兩個機制：
  1. 壓縮（短期）：messages 太長時，把較舊的部分請模型摘要成一段，保留最近幾輪原文
  2. 長期記憶：remember 工具把重要事實寫進 memory.md，每次啟動放進 system prompt
指令：/context 看目前大小、/compact 手動壓縮、/memory 看長期記憶
"""

import json
import os

from ch05_agent_loop import SYSTEM, TOOLS, run_agent
from ch06_safety import WORKSPACE, guarded_execute
from llm import chat

TOKEN_BUDGET = 6000          # 故意設很小，方便觀察壓縮；真實模型通常有 128k 以上
KEEP_LAST_USER_TURNS = 2     # 壓縮時保留最近幾輪的原文
MEMORY_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "memory.md")


def estimate_tokens(messages):
    """粗估：每 4 個字元約 1 token。中文其實更接近 1 字 1 token，這裡只求量級。"""
    return len(json.dumps(messages, ensure_ascii=False)) // 4


# ─── 1. 壓縮 ───

def split_for_compact(messages):
    """切成 system / 舊的 head / 要保留的 tail。

    關鍵：切點一定要落在 user 訊息上。如果切在 assistant(tool_calls) 和 tool 之間，
    tail 會出現一則找不到「是誰呼叫的」tool 訊息，API 會直接回 400。
    """
    system, rest = messages[:1], messages[1:]
    user_indexes = [i for i, m in enumerate(rest) if m["role"] == "user"]
    if len(user_indexes) <= KEEP_LAST_USER_TURNS:
        return None
    cut = user_indexes[-KEEP_LAST_USER_TURNS]
    return system, rest[:cut], rest[cut:]


def compact(messages):
    parts = split_for_compact(messages)
    if not parts:
        return False
    system, head, tail = parts
    transcript = "\n".join(
        f"[{m['role']}] {m.get('content') or ''}"
        + (f" (tool_calls: {[c['function']['name'] for c in m['tool_calls']]})" if m.get("tool_calls") else "")
        for m in head
    )
    summary = chat([{
        "role": "user",
        "content": "把以下對話壓縮成精簡摘要，保留：使用者目標、已做的決定、重要檔案與結果、尚未完成的事。"
                   "不要保留任何密碼或 API key。只輸出摘要。\n\n" + transcript,
    }]).get("content") or "（摘要失敗）"
    messages[:] = system + [{"role": "assistant", "content": f"[較早對話摘要，僅供參考]\n{summary}"}] + tail
    return True


# ─── 2. 長期記憶 ───

def load_memory():
    if not os.path.exists(MEMORY_FILE):
        return ""
    with open(MEMORY_FILE, encoding="utf-8") as f:
        return f.read().strip()


def remember(fact):
    fact = " ".join(fact.split())  # 多行、多餘空白壓成一行，memory.md 才能一行一條
    if not fact:
        return "錯誤：沒有要記住的內容。"
    existing = load_memory().splitlines()
    line = f"- {fact}"
    if line in existing:
        return "已經記過了。"
    with open(MEMORY_FILE, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    return f"已記住：{fact}"


MEMORY_TOOL = {
    "type": "function",
    "function": {
        "name": "remember",
        "description": "只有在使用者明確要求記住某件事時呼叫，把事實寫入長期記憶。",
        "parameters": {
            "type": "object",
            "properties": {"fact": {"type": "string", "description": "要記住的事實，一句話。"}},
            "required": ["fact"],
        },
    },
}


def execute(name, args):
    if name == "remember":
        return remember(args.get("fact", ""))
    return guarded_execute(name, args)


def build_system():
    memory = load_memory()
    extra = f"\n\n<memory>\n{memory}\n</memory>" if memory else ""
    return SYSTEM + f"\n工作區是 {WORKSPACE}。" + extra


if __name__ == "__main__":
    messages = [{"role": "system", "content": build_system()}]
    tools = TOOLS + [MEMORY_TOOL]
    print(f"有記憶管理的 Agent（預算 {TOKEN_BUDGET} tokens，指令：/context、/compact、/memory，輸入 exit 或 /exit 離開）")
    while True:
        try:
            user = input("\n你：").strip()
        except (EOFError, KeyboardInterrupt):  # Ctrl+D / Ctrl+C 直接離開，不噴 traceback
            print()
            break
        if user.lower() in ("exit", "quit", "/exit", "/quit"):
            break
        if user == "/context":
            print(f"（{len(messages)} 則訊息，約 {estimate_tokens(messages)} tokens / 預算 {TOKEN_BUDGET}）")
            continue
        if user == "/compact":
            try:
                print("（已壓縮）" if compact(messages) else "（太短，不需要壓縮）")
            except Exception as e:
                print(f"（壓縮失敗：{e}）")
            continue
        if user == "/memory":
            print(load_memory() or "（沒有長期記憶）")
            continue
        if user.startswith("/"):  # 斜線開頭一律當指令，不送給模型
            print(f"（未知指令：{user}）")
            continue
        if not user:
            continue

        if estimate_tokens(messages) > TOKEN_BUDGET:
            before = estimate_tokens(messages)
            try:
                if compact(messages):
                    print(f"（自動壓縮：約 {before} → {estimate_tokens(messages)} tokens）")
            except Exception as e:  # 摘要失敗就先不壓縮，對話照常進行
                print(f"（自動壓縮失敗：{e}）")

        start = len(messages)
        messages.append({"role": "user", "content": user})
        try:
            answer = run_agent(messages, tools, execute)
        except KeyboardInterrupt:  # 執行中按 Ctrl+C：只中斷這一輪
            del messages[start:]   # 撤掉這一輪的半成品（可能有 tool_calls 還沒拿到結果）
            print("\n（已中斷這一輪）")
            continue
        except Exception as e:     # 網路或 API 錯誤：同樣撤掉，讓使用者重試
            del messages[start:]
            print(f"（呼叫失敗：{e}）")
            continue
        print(f"AI：{answer}")
