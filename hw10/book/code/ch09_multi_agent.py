"""第 9 章：多 Agent 分工 —— Planner → Executor → Evaluator →（Reviser）。

每個角色都是同一個 run_agent()，差別只在 system prompt 和拿到的工具：
  Planner   ：只能 run_executor（把工作交出去），自己不動手
  Executor  ：有完整工具（經過第 6 章守門員），負責做
  Evaluator ：只有唯讀工具 + submit_verdict，負責檢查
  Reviser   ：就是 Executor，但任務改成「根據 Evaluator 的意見修正」
"""

from ch05_agent_loop import TOOLS as WORK_TOOLS
from ch05_agent_loop import run_agent
from ch06_safety import WORKSPACE, check_shell, guarded_execute

MAX_REVISE = 2


def tool(name, description, properties, required):
    return {"type": "function", "function": {"name": name, "description": description, "parameters": {
        "type": "object", "properties": properties, "required": required}}}


RUN_EXECUTOR = tool("run_executor", "把一項具體的實作工作交給 Executor 執行。", {
    "task": {"type": "string", "description": "要做的具體工作"},
    "verification": {"type": "string", "description": "怎樣算完成，給 Evaluator 檢查用"},
}, ["task"])

SUBMIT_VERDICT = tool("submit_verdict", "提交檢查結果。", {
    "status": {"type": "string", "enum": ["pass", "fail"]},
    "reason": {"type": "string", "description": "判斷理由；fail 時寫出具體要修什麼"},
}, ["status", "reason"])

# Evaluator 拿到同樣的三個工具，但 run_shell 在 evaluate() 裡被限制成只能跑唯讀白名單
READ_ONLY_TOOLS = WORK_TOOLS

PLANNER_SYSTEM = f"""你是 Planner。工作區是 {WORKSPACE}。
能直接回答的問題就直接回答。需要建立、修改檔案或執行東西時，呼叫 run_executor 交辦，
task 要具體，verification 寫清楚完成標準。你自己沒有其他工具。"""

EXECUTOR_SYSTEM = f"""你是 Executor。工作區是 {WORKSPACE}。
用工具完成被交辦的工作，完成後用一段話回報你做了什麼。"""

EVALUATOR_SYSTEM = f"""你是 Evaluator。工作區是 {WORKSPACE}。
用唯讀工具實際檢查成果（讀檔、列目錄、執行檢查指令），不要相信 Executor 的自述。
檢查完一定要呼叫 submit_verdict。你不能修改任何東西。"""


def log(prefix):
    return lambda text: print(f"{prefix}{text}")


def run_executor(task, verification=""):
    print(f"\n── Executor 開始：{task}")
    result = run_agent([{"role": "system", "content": EXECUTOR_SYSTEM},
                        {"role": "user", "content": task}],
                       WORK_TOOLS, guarded_execute, max_steps=15, log=log("   E "))
    for round_no in range(1, MAX_REVISE + 2):
        verdict = evaluate(task, verification, result)
        print(f"── Evaluator：{verdict['status']} — {verdict['reason']}")
        if verdict["status"] == "pass" or round_no > MAX_REVISE:
            return f"結果：{result}\n檢查：{verdict['status']}（{verdict['reason']}）"
        print(f"\n── Reviser 第 {round_no} 輪")
        result = run_agent([{"role": "system", "content": EXECUTOR_SYSTEM},
                            {"role": "user", "content": f"原始任務：{task}\n\n檢查沒通過，原因：{verdict['reason']}\n請修正。"}],
                           WORK_TOOLS, guarded_execute, max_steps=15, log=log("   R "))


def evaluate(task, verification, result):
    verdict = {"status": "fail", "reason": "Evaluator 沒有提交結論"}

    def execute(name, args):
        if name == "submit_verdict":
            status = args.get("status")
            if status not in ("pass", "fail"):  # enum 只是說明書，模型不一定照做，程式要自己檢查
                return f"錯誤：status 只能是 pass 或 fail，你給的是 {status!r}，請重新提交。"
            verdict.update(status=status, reason=args.get("reason", ""))
            return "已收到，請結束。"
        if name == "run_shell" and check_shell(args.get("command", ""))[0] != "allow":
            return "Evaluator 只能執行唯讀白名單內的指令。"
        return guarded_execute(name, args)

    run_agent([{"role": "system", "content": EVALUATOR_SYSTEM},
               {"role": "user", "content": f"任務：{task}\n完成標準：{verification or '依任務判斷'}\n"
                                           f"Executor 的回報：{result}"}],
              READ_ONLY_TOOLS + [SUBMIT_VERDICT], execute, max_steps=10, log=log("   V "))
    return verdict


def planner_execute(name, args):
    if name == "run_executor":
        return run_executor(args.get("task", ""), args.get("verification", ""))
    return f"Planner 沒有 {name} 工具"


if __name__ == "__main__":
    messages = [{"role": "system", "content": PLANNER_SYSTEM}]
    print(f"多 Agent 範例（工作區：{WORKSPACE}，輸入 exit 或 /exit 離開）")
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
            answer = run_agent(messages, [RUN_EXECUTOR], planner_execute, max_steps=5, log=log("P "))
        except KeyboardInterrupt:  # 執行中按 Ctrl+C：只中斷這一輪
            del messages[start:]   # 撤掉這一輪的半成品（可能有 tool_calls 還沒拿到結果）
            print("\n（已中斷這一輪）")
            continue
        except Exception as e:     # 網路或 API 錯誤：同樣撤掉，讓使用者重試
            del messages[start:]
            print(f"（呼叫失敗：{e}）")
            continue
        print(f"\nPlanner：{answer}")
        print(f"（Planner 的 messages 有 {len(messages)} 則；Executor/Evaluator 的對話不會塞進來）")
