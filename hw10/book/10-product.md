# 10 從玩具到產品：mid3 全貌

## 問題

到第 9 章為止，`book/code/` 裡大約 850 行 Python（含註解），已經有了 agent 的完整「大腦」：API、記憶、工具、迴圈、安全、context 管理、多家模型、多 agent。

mid3 的 `src/` 有 92 個 TypeScript 檔案。多出來的那些在做什麼？

答案是：**讓別人能用。**一支自己跑的腳本，跟一個別人可以安裝、設定、關掉再打開還能接著做的產品，中間還隔著很多東西。

## 前九章在 mid3 裡的位置

先把學過的東西對應回去：

| 章 | 概念 | mid3 位置 |
|---|---|---|
| 1 | HTTP 請求 | `llm/provider-formats.ts`（`fetch`） |
| 2 | messages 記憶 | `agents/agent.ts`（`Agent.messages`） |
| 4 | Tool calling | `agents/tool-defs.ts`、`llm/types.ts` |
| 5 | Agent loop | `core/executor-runner.ts`、`core/budget-manager.ts` |
| 6 | 安全 | `tools/security-guard.ts`、`tools/path-security.ts`、`core/approval-manager.ts`、`core/modes.ts` |
| 7 | Context | `core/conversation-compressor.ts`、`core/memory-store.ts`、`context/`（檢索） |
| 8 | 多家模型 | `llm/`（descriptor + normalizer） |
| 9 | 多 agent | `agents/planner|executor|evaluator|reviser.ts`、`core/agent-workflow.ts` |

第 3 章（文字標籤）沒有出現在 mid3 裡，它是被取代掉的做法。

剩下的檔案，可以分成以下幾類。

## 1. 介面：誰在跟 agent 說話

本書的範例全都用 `input()` 和 `print()`。mid3 有兩種介面：

- **TUI**（`src/tui/`）：用 OpenTUI 做的終端機介面，有對話區、任務進度、工具輸出、檔案變更的 diff。
- **Web UI**（`web/`，Vite 建置）+ **API server**（`src/server/index.ts`，Express）：瀏覽器介面，提供 `/api/chat`、`/api/stop`、`/api/events/stream`、`/api/models/switch` 等端點。

兩種介面要共用同一個 agent，所以 agent 不能直接 `print()`，也不能直接 `input()`。

### 事件匯流排（EventBus）

解法是 `core/events.ts` 的 `EventBus`。agent 不直接輸出，而是**發事件**：

```ts
export interface EventMap {
  chat_user, chat_assistant,
  task_created, task_progress, task_completed, task_failed, task_aborted,
  tool_started, tool_finished,
  process_started, process_output, process_exited,
  approval_requested, approval_resolved,
  workflow_phase_changed, turn_file_changes, context_status, ...
}
```

TUI 和 Web 各自訂閱這些事件，用自己的方式畫出來。第 6 章的 `ApprovalManager` 就是建立在這上面：發出 `approval_requested`，等介面回覆。

這是**把「做事」和「顯示」分開**。本書範例的 `run_agent(..., log=print)` 把 `log` 當參數傳進去，就是這個想法的雛形。

### 串流指令輸出

`process_output` 事件會把 shell 指令的 stdout/stderr **一邊執行一邊送出**。跑一個要兩分鐘的測試時，使用者看得到進度，而不是盯著空白畫面。這跟第 2 章的串流回答是同一個體驗問題。

## 2. 持久化：關掉再打開

本書範例關掉就什麼都沒了（除了第 7 章的 `memory.md`）。mid3 會保存：

| 什麼 | 位置 | 用途 |
|---|---|---|
| 設定 | `~/.mid3/config.yaml` | 用哪家模型、API key、各種上限 |
| 長期記憶 | `~/.mid3/memories/MEMORY.md` | 第 7 章 |
| 對話 session | `~/.mid3/workspaces/<id>/`（SQLite） | 每個專案目錄各自的對話紀錄，可以恢復 |
| 日誌 | pino logger | 除錯用 |

`core/session-store.ts` 會記錄每個 session 底下有哪些 agent（planner、executor、evaluator、reviser）和它們各自的 messages。`core/title-generator.ts` 會請模型幫每段對話取一個 3 到 7 個字的標題，跟 ChatGPT 側邊欄一樣。

`runtime/workspace-storage.ts` 裡甚至有資料遷移（migration）和遷移鎖。產品改版時，舊版本存的資料格式要能升級，這是腳本永遠不用考慮的問題。

## 3. 可觀察性：發生了什麼事

agent 出錯時，要能回頭查「它當時看到什麼、決定了什麼」。

- **日誌**：`agent.ts` 每次呼叫 LLM 前後都記錄 provider、model、訊息數、工具名稱、耗時、token 用量、回應預覽。
- **用量追蹤**：`core/usage-tracker.ts` 記錄每個 agent 每次呼叫花了多少 token。
- **失控預算**：`runawayBudgetTokens` 限制一個 session 的總 token 量。第 5 章的預算管的是一個 Executor，這個管的是整段對話。
- **檔案變更追蹤**：`runtime/turn-file-change-tracker.ts` 記下每一輪對話改了哪些檔案、改之前和改之後的內容，產生 unified diff 給使用者看。使用者最想知道的就是「它到底改了什麼」。

## 4. 控制：中途停下來

使用者發現 agent 走錯方向，要能立刻停止。`core/cancellation.ts` 和遍布各處的 `signal: AbortSignal` 就是在做這件事：

- 正在等 LLM 回應 → 取消 HTTP 請求
- 正在執行 shell → 砍掉程序樹（`killProcessTree()`）
- 正在等核准 → `approvalManager.cancelAll()`，全部視為拒絕

第 5 章的迴圈裡到處都有 `throwIfAborted(signal)`，就是為了在每一步之間檢查「使用者是不是按了停止」。

## 5. 設定與安裝

- **首次設定**：`mid3 setup`（`src/tui/setup/`）用互動式流程選擇 provider、輸入 API key、選模型。
- **切換模型**：執行中可以換模型（`/api/models/switch`），`llm/` 的 descriptor 會列出每家有哪些模型可選。
- **編譯成執行檔**：`scripts/build-release.sh` 用 `bun build --compile` 把整個 TypeScript 專案連同 runtime 編譯成**單一執行檔**，分成 `darwin-arm64`、`linux-arm64`、`linux-x64` 三個版本，再和 Web UI 的靜態檔一起打包成 `.tar.gz`。使用者不需要安裝 Bun 或 Node。
- **發佈**：`mid3-releases` 是獨立的公開 repo，只放安裝腳本和說明。使用者執行一行 `curl ... | bash`，腳本會下載對應平台的壓縮檔、安裝到 `~/.local/share/mid3`、建立 `~/.local/bin/mid3` 指令，然後啟動 `mid3 setup`。

把原始碼和發佈分成兩個 repo，原始碼可以保持私有，使用者只拿得到編譯好的執行檔。

## 6. 測試

`tests/` 有 34 個測試檔，涵蓋 agents、core、llm、providers、tools、server 等。agent 的行為取決於 LLM 回應，每次都不一樣，要怎麼測？

常見的做法是**假的 LLM**：寫死模型會回什麼（例如「第一次回 `tool_calls: run_shell("ls")`，第二次回文字」），然後測 agent loop 有沒有正確執行工具、正確停下來。這測的是**程式的邏輯**，不是模型的能力。mid3 的 `tests/helpers/mock-llm.ts` 就是這樣的假模型：可以為 planner、executor、evaluator 等角色分別寫好「要吐出哪些工具呼叫」，再斷言 agent 送出的 messages 裡有沒有該有的內容。

安全規則（`security-guard.ts`）特別適合測試：給一條指令，斷言它應該被禁止、需核准，還是放行。這部分完全不涉及 LLM，結果是確定的。

## 7. 意外的角落：情緒偵測

`src/sentiment/classifier.ts` 是一個 TF-IDF（字元 n-gram）+ 邏輯迴歸的分類器。模型是在 Python 的 scikit-learn 訓練好、匯出成 JSON（`models/sentiment-model.json`），再用 TypeScript 重新實作推論，所以不需要跑 Python。

它分析使用者輸入的情緒。連續出現負面訊息時，會發出 `sentiment_notice` 事件，顯示「看起來你最近的訊息有點負面情緒，需要的話可以先休息一下，我會在這裡。」

這跟 agent 的核心能力無關，但說明了一件事：**不是所有東西都要用 LLM 做。**一個幾 KB 的傳統機器學習模型，在本機瞬間跑完、不花 token，就足以完成這個任務。

## 從腳本到產品，多了什麼

| 腳本（book/code） | 產品（mid3） |
|---|---|
| `print()` | 事件匯流排，多種介面訂閱 |
| `input("y/N")` | 非同步核准，用 id 配對 |
| 關掉就沒了 | session 保存在 SQLite，可以恢復 |
| 出錯就看終端機 | 結構化日誌、用量追蹤、檔案 diff |
| Ctrl+C 中斷整個程式 | 取消目前這一輪，程式繼續 |
| 改程式裡的常數 | `config.yaml` + 互動式設定 |
| `python xxx.py` | 單一執行檔 + 一行安裝 |
| 沒有測試 | 34 個測試檔，假 LLM + 確定性的規則測試 |

**大腦大概只佔整個產品的三分之一。**剩下的三分之二，都在處理「人怎麼跟它互動」和「出事時怎麼辦」。

## 回顧整條路

```
01 HTTP 請求          一次問答
02 messages           記得上下文           ← 限制：只會說
03 文字標籤           會做事了             ← 限制：格式不穩
04 原生 tool calling  結構化的工具呼叫     ← 限制：只跑一輪
05 agent loop         自己決定做幾步       ← 限制：什麼都敢做
06 安全               有守門員             ← 限制：context 會爆
07 context 管理       能長時間工作         ← 限制：只能接一家
08 多家模型           換模型不用改程式     ← 限制：自己檢查自己
09 多 agent           分工與互相檢查       ← 限制：只有自己能用
10 產品               別人也能用
```

每一步都是被上一步的限制逼出來的。回頭看 mid3，每一個檔案都可以問：**「它在解決哪一個限制？」**能回答這個問題，就代表真的懂了，而不只是跑得動。

## 對話練習

- 「Claude Code、Cursor、Aider 這些 coding agent，架構上跟 mid3 有什麼共通點和差異？」
- 「要怎麼測試一個行為取決於 LLM 的系統？除了假 LLM，還有哪些方法（例如 eval）？」
- 「MCP（Model Context Protocol）是什麼？如果 mid3 要支援 MCP，要改哪些地方？」
- 「如果要讓 mid3 在雲端給很多人同時用，現在的架構要改什麼？」

## 小結

- 前九章是 agent 的大腦，mid3 多出來的大部分是讓人能用的部分。
- 事件匯流排讓 agent 和介面解耦，同一個 agent 可以接 TUI 和 Web。
- 產品要處理：持久化、可觀察性、中途取消、設定、安裝發佈、測試。
- 理解一個系統的方法：對每一個元件問「它在解決哪一個限制」。
