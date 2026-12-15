"""第 5 章：Agent Loop —— 一直循環，直到模型不再呼叫工具。

run_agent() 是整本書最重要的 20 行，第 6、7、9 章都會重用它。
"""

import json
import os
import subprocess

from llm import assistant_message, chat

MAX_TOOL_OUTPUT = 4000  # 工具輸出太長會把 context 撐爆（第 7 章再細談）

TOOLS = [
    {
        "type": "function",
        "function": {
            "name": "list_files",
            "description": "列出資料夾內容。",
            "parameters": {
                "type": "object",
                "properties": {"path": {"type": "string"}},
                "required": ["path"],
            },
        },
    },
    {
        "type": "function",
        "function": {
            "name": "read_file",
            "description": "讀取文字檔內容。",
            "parameters": {
                "type": "object",
                "properties": {"path": {"type": "string"}},
                "required": ["path"],
            },
        },
    },
    {
        "type": "function",
        "function": {
            "name": "run_shell",
            "description": "執行一條 shell 指令並回傳 stdout/stderr。",
            "parameters": {
                "type": "object",
                "properties": {"command": {"type": "string"}},
                "required": ["command"],
            },
        },
    },
]


# ─── 工具本體：只負責「做」，不負責「該不該做」（那是第 6 章的事） ───

def raw_list_files(path):
    return "\n".join(sorted(os.listdir(path))) or "（空資料夾）"


def raw_read_file(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def raw_run_shell(command):
    r = subprocess.run(command, shell=True, capture_output=True, text=True, timeout=60)
    return f"exit={r.returncode}\n{r.stdout}{r.stderr}"


def execute_tool(name, args):
    """本章的工具執行器：shell 一律先問使用者。"""
    try:
        if name == "list_files":
            return raw_list_files(args.get("path", "."))
        if name == "read_file":
            return raw_read_file(args["path"])
        if name == "run_shell":
            cmd = args["command"]
            if input(f"  執行 `{cmd}`？[y/N] ").strip().lower() != "y":
                return "使用者拒絕執行這條指令。"
            return raw_run_shell(cmd)
        return f"錯誤：沒有叫 {name} 的工具"
    except Exception as e:  # 錯誤也是一種結果，要回報給模型讓它自己修正
        return f"錯誤：{e}"


# ─── Agent Loop ───

def run_agent(messages, tools, execute_tool, max_steps=10, log=print):
    """不斷呼叫模型；有 tool_calls 就執行並回填，沒有就代表做完了。"""
    for step in range(1, max_steps + 1):
        msg = chat(messages, tools=tools)
        messages.append(assistant_message(msg))

        calls = msg.get("tool_calls") or []
        if not calls:                        # 停止條件：模型不再要工具
            return msg.get("content") or ""

        for call in calls:                   # 模型一次可能要好幾個工具
            name = call["function"]["name"]
            try:
                args = json.loads(call["function"]["arguments"] or "{}")
            except json.JSONDecodeError as e:
                result = f"錯誤：參數不是合法 JSON（{e}），請重新呼叫。"
            else:
                if isinstance(args, dict):
                    log(f"  [{step}] {name} {args}")
                    result = execute_tool(name, args)
                else:  # 合法 JSON 但不是物件，例如 null、[]、"a.py"
                    result = "錯誤：參數必須是 JSON 物件（{...}），請重新呼叫。"

            if len(result) > MAX_TOOL_OUTPUT:
                result = result[:MAX_TOOL_OUTPUT] + f"\n…（已截斷，原長 {len(result)} 字）"
            messages.append({"role": "tool", "tool_call_id": call["id"], "content": result})

    return f"（已達最大步數 {max_steps}，強制停止）"   # 保險絲：防止無限迴圈


SYSTEM = """你是一個能操作電腦的助理，用繁體中文回答。
需要資訊時主動使用工具，可以連續呼叫多次；拿到足夠資訊再回答。
工具回報錯誤時，閱讀錯誤訊息並換個方法再試。"""

if __name__ == "__main__":
    messages = [{"role": "system", "content": SYSTEM}]
    print(f"Agent Loop 範例（工作目錄：{os.getcwd()}，輸入 exit 或 /exit 離開）")
    while True:
        try:
            user = input("\n你：").strip()
        except (EOFError, KeyboardInterrupt):  # Ctrl+D / Ctrl+C 直接離開，不噴 traceback
            print()
            break
        if user.lower() in ("exit", "quit", "/exit", "/quit"):
            break
        if user.startswith("/"):  # 斜線開頭一律當指令，不送給模型
            print(f"（未知指令：{user}）")
            continue
        if not user:
            continue
        start = len(messages)
        messages.append({"role": "user", "content": user})
        try:
            answer = run_agent(messages, TOOLS, execute_tool)
        except KeyboardInterrupt:  # 執行中按 Ctrl+C：只中斷這一輪
            del messages[start:]   # 撤掉這一輪的半成品（可能有 tool_calls 還沒拿到結果）
            print("\n（已中斷這一輪）")
            continue
        except Exception as e:     # 網路或 API 錯誤：同樣撤掉，讓使用者重試
            del messages[start:]
            print(f"（呼叫失敗：{e}）")
            continue
        print(f"AI：{answer}")
