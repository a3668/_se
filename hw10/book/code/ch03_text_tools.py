"""第 3 章：用文字標籤讓模型「動手」。

模型其實只會輸出文字。我們在 system prompt 約定：
想執行指令就輸出 <shell>指令</shell>，程式負責抓出來執行，再把結果貼回去。
這就是 ../../model_test/agent.py 的核心，這裡縮到最小。
"""

import re
import subprocess

from llm import chat

SYSTEM = """你是一個能操作電腦的助理。
需要查看或修改檔案、系統狀態時，只輸出一行：<shell>指令</shell>
我會執行並把結果用 <output>...</output> 給你；「結束碼 0」代表成功。
看到結果後，如果任務已經完成，就直接用繁體中文回報結果，不要再輸出 <shell>，也不要重複執行同一個指令。
不需要指令時，直接用繁體中文回答，不要輸出 <shell>。"""

MAX_ROUNDS = 5
messages = [{"role": "system", "content": SYSTEM}]


def run_shell(cmd):
    try:
        r = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=30)
    except subprocess.TimeoutExpired:
        return "錯誤：指令執行超過 30 秒，已中止（逾時）"
    # 沒有輸出時附上結束碼，否則模型分不出成功或失敗，會一直重試
    return (r.stdout + r.stderr)[:3000] or f"（沒有輸出，結束碼 {r.returncode}）"


def run_turn():
    """一輪對話：模型要指令就執行、把結果貼回去，直到它不再輸出 <shell>。"""
    for _ in range(MAX_ROUNDS):
        reply = chat(messages).get("content") or ""
        messages.append({"role": "assistant", "content": reply})

        # 用正規表示式從「文字」裡把指令挖出來 —— 這一步就是脆弱的來源
        match = re.search(r"<shell>(.*?)</shell>", reply, re.DOTALL)
        if not match:
            print(f"AI：{reply}")
            return

        cmd = match.group(1).strip()
        if input(f"  要執行 `{cmd}` 嗎？[y/N] ").strip().lower() != "y":
            output = "使用者拒絕執行"
        else:
            output = run_shell(cmd)
        print(f"  $ {cmd}\n  {output[:300]}")

        # 工具結果只能偽裝成一則 user 訊息送回去
        messages.append({"role": "user", "content": f"<output>\n{output}\n</output>"})
    print("（已達最大回合數）")


print("文字標籤 Agent（輸入 exit 或 /exit 離開）")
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
        run_turn()
    except KeyboardInterrupt:  # 執行中按 Ctrl+C：只中斷這一輪
        del messages[start:]   # 撤掉這一輪的半成品，下一輪才不會帶著殘缺的歷史
        print("\n（已中斷這一輪）")
    except Exception as e:     # 網路或 API 錯誤：同樣撤掉，讓使用者重試
        del messages[start:]
        print(f"（呼叫失敗：{e}）")
