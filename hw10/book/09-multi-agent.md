# 09 多 Agent 分工

## 問題

讓一個 agent 從頭做到尾，常見的失敗是：

- **自己說完成就算完成**：寫完程式就回報「已完成」，沒有真的執行看看。
- **context 被弄髒**：規劃、試錯、讀了一堆檔案的過程全塞在同一個 messages 裡，做到後面忘了一開始要做什麼。
- **球員兼裁判**：同一個 agent 檢查自己的成果，傾向認為自己是對的。

## 核心概念

**一個 agent 就是 `run_agent()` 加上一個 system prompt 和一組工具。**換掉 prompt 和工具，就是一個不同的角色。

| 角色 | 職責 | 工具 | 不能做 |
|---|---|---|---|
| Planner（規劃） | 理解需求、拆解任務、交辦 | `run_executor` | 自己動手改檔案 |
| Executor（執行） | 實際完成被交辦的工作 | 完整工具 | 決定任務範圍 |
| Evaluator（檢查） | 實際檢查成果，給出判決 | 唯讀工具 + `submit_verdict` | 修改任何東西 |
| Reviser（修正） | 根據檢查意見修正 | 同 Executor | — |

流程：

```
使用者 ──▶ Planner ──run_executor──▶ Executor ──結果──▶ Evaluator
                                                           │
                         ◀────── pass ─────────────────────┤
                                                           │ fail
                                     Reviser ◀─────────────┘
                                        │
                                        └──結果──▶ Evaluator（再檢查一次）
```

### 兩個關鍵設計

**1. Agent 也可以是工具。**Planner 的 `run_executor` 工具，執行起來就是「開一個新的 agent 去做」。對 Planner 來說，Executor 跟 `list_files` 沒有差別，都是呼叫之後拿回一段文字結果。這讓多 agent 系統**不需要新的機制**，第 5 章的 `run_agent()` 就夠了。

**2. 每個 agent 有自己乾淨的 messages。**Executor 讀了二十個檔案、試錯了十次，這些都留在 Executor 自己的 messages 裡。Planner 只收到一句結果摘要。這是**另一種 context 管理**：不是壓縮，而是隔離。

### 用工具呼叫表達「流程控制」

Evaluator 怎麼告訴程式「通過」或「不通過」？如果讓它用文字回答，又回到第 3 章的解析問題（「看起來大致沒問題，但有一個小地方……」算通過嗎？）。

解法是給它一個 `submit_verdict` 工具，參數是 `status: "pass" | "fail"` 加上 `reason`。**用 JSON Schema 的 `enum` 限定它在幾個選項中選一個。**程式從工具參數讀判決，不用猜。不過 `enum` 只是寫在說明書上，模型還是可能交出 `"looks good"`，所以程式收到後要再檢查一次，不合格就請它重交。

## 最小程式

[code/ch09_multi_agent.py](code/ch09_multi_agent.py) 約 120 行，四個角色全部重用第 5 章的 `run_agent()` 和第 6 章的 `guarded_execute()`：

```python
def run_executor(task, verification=""):
    result = run_agent([{"role": "system", "content": EXECUTOR_SYSTEM},
                        {"role": "user", "content": task}],          # ← 全新的 messages
                       WORK_TOOLS, guarded_execute)
    for round_no in range(1, MAX_REVISE + 2):
        verdict = evaluate(task, verification, result)
        if verdict["status"] == "pass" or round_no > MAX_REVISE:
            return f"結果：{result}\n檢查：{verdict['status']}（{verdict['reason']}）"
        result = run_agent([..., {"role": "user", "content": f"原始任務：{task}\n檢查沒通過，原因：{verdict['reason']}\n請修正。"}], ...)

def planner_execute(name, args):
    if name == "run_executor":
        return run_executor(args["task"], args.get("verification", ""))   # agent 當工具

answer = run_agent(messages, [RUN_EXECUTOR], planner_execute)           # Planner 只有這一個工具
```

Evaluator 的 `submit_verdict` 用一個閉包把判決抓出來：

```python
def evaluate(task, verification, result):
    verdict = {"status": "fail", "reason": "Evaluator 沒有提交結論"}   # 預設不通過
    def execute(name, args):
        if name == "submit_verdict":
            if args.get("status") not in ("pass", "fail"):   # enum 只是說明書，程式要自己檢查
                return "錯誤：status 只能是 pass 或 fail，請重新提交。"
            verdict.update(status=args["status"], reason=args.get("reason", ""))
            return "已收到，請結束。"
        ...
```

注意預設值是 `fail`：Evaluator 如果忘了交判決，**寧可當作不通過**。

試試看：

- 「寫一個 fizzbuzz.py，印出 1 到 15 的 FizzBuzz」
- 「建一個 notes 資料夾，裡面放三個檔案，檔名是今天的日期加上編號」

看終端機裡 `P`（Planner）、`E`（Executor）、`V`（Evaluator）、`R`（Reviser）開頭的 log，就能看到工作怎麼在角色之間流動。

## 故意弄壞

1. **不給 Evaluator 工具**：把 `READ_ONLY_TOOLS` 換成空陣列，只留 `submit_verdict`。它只能看 Executor 的自述來判斷，幾乎一定會說 pass。這就是「沒有證據的檢查」。
2. **讓 Evaluator 能寫檔**：拿掉 `evaluate()` 裡的唯讀檢查。有時候它會自己動手修，然後判自己 pass，又變回球員兼裁判。
3. **讓 Executor 共用 Planner 的 messages**：把 `run_executor` 改成 append 到 Planner 的 messages。幾輪之後 Planner 的 context 塞滿 Executor 的工具輸出。
4. **`MAX_REVISE = 100`**：給一個不可能完成的任務（「寫一個能預測樂透號碼的程式，Evaluator 要驗證它準確」），看它修到天荒地老。上限是必要的。

## 這樣做的代價

多 agent 不是免費的：

- **更貴**：一個任務至少三次 agent loop（Planner、Executor、Evaluator），每個 loop 又有好幾次 LLM 呼叫。
- **更慢**：同上。
- **資訊在傳遞中流失**：Planner 只看得到 Executor 的摘要，摘要沒寫到的細節就不見了。
- **簡單任務反而變差**：「1+1 等於多少」也要走一遍流程就太蠢了。所以 Planner 的 prompt 寫著「能直接回答就直接回答」。

## mid3 怎麼做

### 角色與工具

`mid3/src/agents/` 底下 `planner.ts`、`executor.ts`、`evaluator.ts`、`reviser.ts` 都繼承同一個 `Agent` 類別，`executor.ts` 和 `reviser.ts` 各只有 34 行，差別幾乎只有 system prompt。工具分配在 `tool-defs.ts`：

```ts
export function plannerTools(mode: ModeName): ToolSchema[] {
  if (mode === "agent") {
    return [runShellTool, runExecutorTool, runEvaluatorTool, memoryTool];
  }
  return [runShellTool, memoryTool];        // ask / plan 模式：不能交辦
}
export function executorTools()  { return [runShell, readFile, writeFile, patch, submitExecutionResult]; }
export function reviserTools()   { return executorToolSet; }
export function evaluatorTools() { return [runShellTool, submitVerdictTool]; }
```

跟本章的差別：mid3 的 Planner 也有 `run_shell`（唯讀，用來蒐集資訊再規劃），還可以直接叫 `run_evaluator` 檢查某個東西。

`run_executor` 的參數比本章多了 `subtasks`（非強制的步驟提示，顯示給使用者看）和 `verification`（給 Evaluator 的檢查重點）。

### 判決有三級

mid3 的 Evaluator 判決不是 pass / fail，而是三級：

| 判決 | 意思 | 處理 |
|---|---|---|
| `pass` | 通過 | 結束 |
| `minor_issue` | 小問題 | 交給 **Reviser** 修，最多 9 輪 |
| `major_issue` | 方向錯了 | 退回 **Planner 重新規劃**，最多 12 輪 |

`core/agent-workflow.ts` 的 `runExecutionWorkflow()`：

```ts
for (let replanRound = 0; replanRound <= MAX_REPLAN_ROUNDS; replanRound += 1) {
  attempt = await this.runExecutionAttempt(originalTask, currentContract, signal);
  if (attempt.evaluation.status === "pass") return this.formatWorkflowPass(...);
  if (attempt.evaluation.status === "minor_issue") return this.formatWorkflowUnresolved(...);
  // major_issue → 請 Planner 重新規劃
  const replanned = await this.requestPlannerReplan(...);
  currentContract = replanned.contract;
}
```

`runExecutionAttempt()` 內部再跑 Executor → Evaluator →（minor_issue 時）Reviser → Evaluator 的循環。這是**兩層迴圈**：內層修細節，外層改方向。本章範例只有內層。

小問題用 Reviser 修就好，不需要從頭來；方向錯了，修再多次也沒用，要回去重想。區分這兩種情況，可以省下很多不必要的重來。

### 不信任自述

Executor 透過 `submit_execution_result` 回報完成，但 `executor-runner.ts` 有一個規則：**同一輪裡如果有工具失敗，就忽略這次的完成回報**，先修錯誤。

```ts
// Explicit completion via submit_execution_result — but only if this round
// had no error to repair.
if (submitSummary !== undefined && !flowError && !toolError) {
  return this.complete(...);
}
```

Evaluator 的 prompt 也要求它實際檢查 artifact，不要只看描述。這兩者都是「球員兼裁判」問題的對策。

## 對話練習

- 「Orchestrator-worker、evaluator-optimizer 這些 agent 設計模式各是什麼？mid3 屬於哪一種？」
- 「多 agent 系統什麼時候比單一 agent 好？什麼時候反而更差？」
- 「如果兩個 Executor 可以平行執行，要注意什麼問題？（例如同時改同一個檔案）」
- 「LLM-as-a-judge 有哪些已知的偏差？要怎麼減少？」

## 小結

- 一個 agent = 迴圈 + prompt + 工具。換 prompt 和工具就是新角色。
- Agent 可以包裝成另一個 agent 的工具，多 agent 系統不需要新機制。
- 每個 agent 有獨立的 messages，這是用「隔離」來管理 context。
- 用工具參數（加上 `enum`）表達判決和流程控制，不要解析文字。
- 檢查者不能是執行者，而且要有工具去實際驗證。
- **限制**：到這裡，agent 的「大腦」已經完整了。但它還只是一支在終端機裡跑的 Python 腳本。要讓別人安裝、使用、關掉再打開還能接著做，還缺很多東西。
