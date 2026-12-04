"""第 3 章：用文字標籤讓模型「動手」。

模型其實只會輸出文字。我們在 system prompt 約定：
想執行指令就輸出 <shell>指令</shell>，程式負責抓出來執行，再把結果貼回去。
這就是 ../../model_test/agent.py 的核心，這裡縮到最小。
"""

import re
import subprocess

from llm import chat

SYSTEM = """你是一個能操作電腦的助理。
需要查看檔案或系統狀態時，只輸出一行：<shell>指令</shell>
我會執行並把結果用 <output>...</output> 給你。
不需要指令時，直接用繁體中文回答，不要輸出 <shell>。"""

MAX_ROUNDS = 5
messages = [{"role": "system", "content": SYSTEM}]

while True:
    user = input("\n你：").strip()
    if user in ("exit", "quit"):
        break
    if not user:
        continue
    messages.append({"role": "user", "content": user})

    for _ in range(MAX_ROUNDS):
        reply = chat(messages).get("content") or ""
        messages.append({"role": "assistant", "content": reply})

        # 用正規表示式從「文字」裡把指令挖出來 —— 這一步就是脆弱的來源
        match = re.search(r"<shell>(.*?)</shell>", reply, re.DOTALL)
        if not match:
            print(f"AI：{reply}")
            break

        cmd = match.group(1).strip()
        if input(f"  要執行 `{cmd}` 嗎？[y/N] ").strip().lower() != "y":
            output = "使用者拒絕執行"
        else:
            r = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=30)
            output = (r.stdout + r.stderr)[:3000] or "（無輸出）"
        print(f"  $ {cmd}\n  {output[:300]}")

        # 工具結果只能偽裝成一則 user 訊息送回去
        messages.append({"role": "user", "content": f"<output>\n{output}\n</output>"})
    else:
        print("（已達最大回合數）")
