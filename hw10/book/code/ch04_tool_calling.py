"""第 4 章：原生 tool calling，完整走一趟。

流程只有一輪，但每一步都把 JSON 印出來：
  1. 送出 messages + tools（工具說明書）
  2. 模型回 tool_calls（不是文字，是結構化資料）
  3. 我們執行工具，用 role="tool" + tool_call_id 把結果送回去
  4. 模型看到結果，產生最終回答
執行：python ch04_tool_calling.py "這個資料夾裡有哪些 .py 檔？"
"""

import json
import os
import sys

from llm import assistant_message, chat

# 工具說明書：JSON Schema 描述「有什麼工具、參數長怎樣」
TOOLS = [{
    "type": "function",
    "function": {
        "name": "list_files",
        "description": "列出指定資料夾裡的檔案與子資料夾名稱。",
        "parameters": {
            "type": "object",
            "properties": {
                "path": {"type": "string", "description": "資料夾路徑，預設為目前目錄 ."},
            },
            "required": ["path"],
        },
    },
}]


def list_files(path="."):
    try:
        return "\n".join(sorted(os.listdir(path))) or "（空資料夾）"
    except OSError as e:
        return f"錯誤：{e}"


question = sys.argv[1] if len(sys.argv) > 1 else "目前資料夾裡有哪些檔案？"
messages = [{"role": "user", "content": question}]

print("\n######## 第 1 次呼叫：帶著 tools 問問題 ########")
msg = chat(messages, tools=TOOLS, verbose=True)
messages.append(assistant_message(msg))

tool_calls = msg.get("tool_calls") or []
if not tool_calls:
    print("\n模型沒有呼叫工具，直接回答：", msg.get("content"))
    sys.exit()

for call in tool_calls:
    name = call["function"]["name"]
    args = json.loads(call["function"]["arguments"] or "{}")  # 注意：arguments 是「JSON 字串」
    print(f"\n>>> 模型要求呼叫 {name}({args})，id = {call['id']}")
    # 用 args.get 而不是 **args：模型多給一個沒定義的參數，**args 會直接 TypeError
    result = list_files(args.get("path", ".")) if name == "list_files" else f"未知工具：{name}"
    messages.append({
        "role": "tool",
        "tool_call_id": call["id"],  # 對應是哪一個呼叫的結果
        "content": result,
    })

print("\n######## 第 2 次呼叫：把工具結果送回去 ########")
final = chat(messages, tools=TOOLS, verbose=True)
print("\n=== 最終回答 ===")
print(final.get("content"))
