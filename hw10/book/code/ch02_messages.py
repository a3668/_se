"""第 2 章：模型沒有記憶，記憶是你每次重送的 messages。

指令：
  /show   印出目前的 messages（看它怎麼一直變長）
  /forget 清空 messages（模型立刻「失憶」）
  /amnesia 切換「不帶歷史」模式：每次只送最新一句
  exit 或 /exit  離開
串流版本請看 ../../model_test/chat.py。
"""

import json

from llm import chat

messages = [{"role": "system", "content": "你是一個簡潔的助理，用繁體中文回答。"}]
amnesia = False

print("聊天範例（指令：/show、/forget、/amnesia，輸入 exit 或 /exit 離開）")
while True:
    try:
        user = input("\n你：").strip()
    except (EOFError, KeyboardInterrupt):  # Ctrl+D / Ctrl+C 直接離開，不噴 traceback
        print()
        break
    if user.lower() in ("exit", "quit", "/exit", "/quit"):
        break
    if user == "/show":
        print(json.dumps(messages, ensure_ascii=False, indent=2))
        continue
    if user == "/forget":
        del messages[1:]
        print("（已清空，只留 system）")
        continue
    if user == "/amnesia":
        amnesia = not amnesia
        print(f"（失憶模式：{'開' if amnesia else '關'}）")
        continue
    if user.startswith("/"):  # 斜線開頭一律當指令，不送給模型
        print(f"（未知指令：{user}）")
        continue
    if not user:
        continue

    messages.append({"role": "user", "content": user})
    to_send = [messages[0], messages[-1]] if amnesia else messages
    sent_count = len(to_send)
    total_chars = sum(len(m["content"] or "") for m in to_send)

    try:
        reply = chat(to_send).get("content") or ""
    except Exception as e:  # 網路或 API 錯誤：撤回這句，讓使用者重試
        messages.pop()
        print(f"（呼叫失敗：{e}）")
        continue
    messages.append({"role": "assistant", "content": reply})

    print(f"AI：{reply}")
    print(f"（這次送出 {sent_count} 則訊息，約 {total_chars} 字）")
