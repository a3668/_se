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
    (r"\brm\s+-\w*r\w*f\w*\s+(/|~|\$HOME)(\s|$)", "禁止 rm -rf 根目錄或家目錄"),
    (r"\b(shutdown|reboot|mkfs|diskutil\s+eraseDisk)\b", "禁止系統/磁碟破壞性操作"),
    (r"\bgit\s+push\b", "禁止推送到遠端"),
    (r"curl[^|]*\|\s*(ba|z)?sh", "禁止下載後直接執行腳本"),
]

READ_ONLY_COMMANDS = {"ls", "pwd", "cat", "head", "tail", "wc", "grep", "find", "echo", "date"}
SHELL_OPERATORS = re.compile(r"[|&;<>`]|\$\(")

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
        return "ask", "指令含有管線或重導向，無法逐段檢查"
    try:
        argv = shlex.split(cmd)
    except ValueError as e:
        return "deny", f"無法解析指令：{e}"
    if not argv:
        return "deny", "空指令"
    if argv[0] not in READ_ONLY_COMMANDS:
        return "ask", f"`{argv[0]}` 不在唯讀白名單內，可能會修改東西"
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
    print(f"有守門員的 Agent（工作區：{WORKSPACE}，輸入 exit 離開）")
    while True:
        user = input("\n你：").strip()
        if user in ("exit", "quit"):
            break
        if not user:
            continue
        messages.append({"role": "user", "content": user})
        print(f"AI：{run_agent(messages, TOOLS, guarded_execute)}")
