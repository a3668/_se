"""第 6 章：安全 —— 決定「該不該做」的那一層。

在模型和工具之間插一個守門員（guard），分三級：
  1. 禁止：怎麼問都不做（sudo、rm -rf /、git push…）
  2. 需核准：問使用者 y / N / a（a = 這類動作之後都允許）
  3. 放行：唯讀、且在工作區內
"""

import os
import re
import shlex

from ch05_agent_loop import SYSTEM, TOOLS, raw_list_files, raw_read_file, raw_run_shell, run_agent

WORKSPACE = os.path.abspath(os.getcwd())

FORBIDDEN = [
    (r"(^|[;&|]\s*)(sudo|su|doas)\b", "禁止提權"),
    # 只要是「遞迴刪除」而且目標是 / 或 ~，不管旗標怎麼寫（-rf、-fr、-r -f、-R）都擋
    (r"\brm\b(?=[^;&|]*\s-([a-zA-Z]*[rR]|-recursive))(?=[^;&|]*\s(/|~|\$HOME|\$\{HOME\})/?\*?(\s|$))",
     "禁止遞迴刪除根目錄或家目錄"),
    (r"\b(shutdown|reboot|mkfs|diskutil\s+eraseDisk)\b", "禁止系統/磁碟破壞性操作"),
    (r"\bgit\s+push\b", "禁止推送到遠端"),
    (r"curl[^|]*\|\s*(ba|z)?sh", "禁止下載後直接執行腳本"),
]

READ_ONLY_COMMANDS = {"ls", "pwd", "cat", "head", "tail", "wc", "grep", "find", "echo", "date"}
# 白名單指令配上這些選項就不唯讀了：會刪檔、寫檔，或執行任意程式
UNSAFE_OPTIONS = {"find": {"-delete", "-exec", "-execdir", "-ok", "-okdir", "-fprint", "-fprint0", "-fprintf", "-fls"}}
# $ 也要算：$HOME/.ssh 在字面上看不出是工作區外，shell 展開後才是
SHELL_OPERATORS = re.compile(r"[|&;<>`$]")

approved_kinds = set()  # 使用者按過 a 的類別


def inside_workspace(path):
    full = os.path.abspath(os.path.expanduser(path))
    return os.path.commonpath([full, WORKSPACE]) == WORKSPACE


def ask(kind, detail):
    if kind in approved_kinds:
        return True
    answer = input(f"  ⚠ {detail}\n    允許嗎？[y/N/a] ").strip().lower()
    if answer == "a":
        approved_kinds.add(kind)
    return answer in ("y", "a")


def check_shell(cmd):
    """回傳 (決定, 原因)。決定是 'deny' / 'ask' / 'allow'。"""
    for pattern, reason in FORBIDDEN:
        if re.search(pattern, cmd):
            return "deny", reason
    if SHELL_OPERATORS.search(cmd):
        return "ask", "指令含有管線、重導向或變數展開，無法逐段檢查"
    try:
        argv = shlex.split(cmd)
    except ValueError as e:
        return "deny", f"無法解析指令：{e}"
    if not argv:
        return "deny", "空指令"
    if argv[0] not in READ_ONLY_COMMANDS:
        return "ask", f"`{argv[0]}` 不在唯讀白名單內，可能會修改東西"
    risky = UNSAFE_OPTIONS.get(argv[0], set()) & set(argv[1:])
    if risky:
        return "ask", f"`{argv[0]}` 帶有會修改或執行東西的選項 {' '.join(sorted(risky))}"
    for token in argv[1:]:
        if not token.startswith("-") and ("/" in token or token.startswith("~") or token == "..") \
                and not inside_workspace(token):
            return "ask", f"要存取工作區外的路徑 {token}"
    return "allow", ""


def guarded_execute(name, args):
    try:
        if name in ("list_files", "read_file"):
            path = args.get("path", ".")
            if not inside_workspace(path) and not ask("outside", f"{name} 要讀取工作區外的 {path}"):
                return f"使用者拒絕存取 {path}"
            return raw_list_files(path) if name == "list_files" else raw_read_file(path)

        if name == "run_shell":
            cmd = args["command"]
            decision, reason = check_shell(cmd)
            if decision == "deny":
                return f"已拒絕：{reason}。請改用其他做法，不要重試同一條指令。"
            if decision == "ask" and not ask(reason, f"`{cmd}`：{reason}"):
                return f"使用者拒絕：{cmd}"
            return raw_run_shell(cmd)

        return f"錯誤：沒有叫 {name} 的工具"
    except Exception as e:
        return f"錯誤：{e}"


if __name__ == "__main__":
    messages = [{"role": "system", "content": SYSTEM + f"\n工作區是 {WORKSPACE}，盡量只在裡面操作。"}]
    print(f"有守門員的 Agent（工作區：{WORKSPACE}，輸入 exit 或 /exit 離開）")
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
            answer = run_agent(messages, TOOLS, guarded_execute)
        except KeyboardInterrupt:  # 執行中按 Ctrl+C：只中斷這一輪
            del messages[start:]   # 撤掉這一輪的半成品（可能有 tool_calls 還沒拿到結果）
            print("\n（已中斷這一輪）")
            continue
        except Exception as e:     # 網路或 API 錯誤：同樣撤掉，讓使用者重試
            del messages[start:]
            print(f"（呼叫失敗：{e}）")
            continue
        print(f"AI：{answer}")
