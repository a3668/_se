"""第 2 章：模型沒有記憶，記憶是你每次重送的 messages。

指令：
  /show   印出目前的 messages（看它怎麼一直變長）
  /forget 清空 messages（模型立刻「失憶」）
  /amnesia 切換「不帶歷史」模式：每次只送最新一句
  exit    離開
串流版本請看 ../../model_test/chat.py。
"""

import json

from llm import chat

messages = [{"role": "system", "content": "你是一個簡潔的助理，用繁體中文回答。"}]
amnesia = False

while True:
    user = input("\n你：").strip()
    if user in ("exit", "quit"):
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
    if not user:
        continue

    messages.append({"role": "user", "content": user})
    to_send = [messages[0], messages[-1]] if amnesia else messages
    reply = chat(to_send).get("content") or ""
    messages.append({"role": "assistant", "content": reply})

    total_chars = sum(len(m["content"] or "") for m in to_send)
    print(f"AI：{reply}")
    print(f"（這次送出 {len(to_send)} 則訊息，約 {total_chars} 字）")
