# 07 Context 與長期記憶

## 問題

第 2 章說過：記憶就是每次重送的 messages，越聊越貴，而且有上限。加上工具之後，這個問題放大了十倍。一次 `read_file` 可能就是幾千字，一個任務跑三十步，messages 裡塞滿了檔案內容和指令輸出。

接下來會依序發生：

1. **變貴**：每一步都要重付前面所有 token。
2. **變慢**：輸入越長，模型回應越慢。
3. **變笨**：重要的指示被埋在一堆輸出中間，模型開始忘記一開始的目標（俗稱 lost in the middle）。
4. **爆掉**：超過 context window，API 直接回 400。

另一方面，關掉程式再打開，所有東西都不見了。使用者說過「我偏好繁體中文」，下次又要再說一次。

## 核心概念

把記憶分成兩種，分開處理：

| | 短期記憶（context） | 長期記憶（memory） |
|---|---|---|
| 是什麼 | 這次對話的 messages | 跨對話都要記得的事實 |
| 存在哪 | 程式的變數裡 | 檔案、資料庫 |
| 問題 | 太長 | 不見了 |
| 解法 | **截斷**、**壓縮** | **存檔**，每次啟動時放進 system prompt |

### 短期記憶的三道防線

由輕到重：

1. **源頭截斷**：工具輸出在放進 messages **之前**就截斷。第 5 章的 `MAX_TOOL_OUTPUT` 就是這個，最便宜也最有效。
2. **滑動視窗**：送出時只送最近 N 則，或最近幾個 token 的量。舊的直接丟掉。簡單，但會真的失憶。
3. **壓縮（compaction）**：把舊的部分**請模型摘要**成一段，用摘要取代原文，保留最近幾輪的完整內容。代價是多一次 LLM 呼叫，但記得住重點。

### 壓縮的陷阱：不能切斷工具配對

第 4 章說過，`assistant(tool_calls)` 和後面的 `tool` 結果必須成對。如果壓縮時剛好切在中間：

```
[ 被摘要掉的部分                     ][ 保留的部分                ]
 user, assistant, ..., assistant(tool_calls: A)  |  tool(A 的結果), user, ...
                                                    ↑ 這則 tool 找不到它的 assistant → API 回 400
```

最簡單的解法：**切點一定要落在 user 訊息上**。user 訊息一定是一個工具鏈的開頭，不會切到中間。

### 長期記憶：讓模型自己決定要記什麼？

agent.py 的做法是每輪對話結束後，**額外問一次 LLM**「有沒有需要記住的資訊？」（`extract_key_info()`）。這樣很自動，但每輪多一次呼叫，而且模型常常記一些無關緊要的東西。

比較好的做法是給模型一個 `remember` 工具，並在說明裡寫清楚「只有在使用者明確要求記住時才呼叫」。記不記，由對話內容觸發，不需要每輪都多問一次。

## 最小程式

[code/ch07_context.py](code/ch07_context.py) 在第 6 章的安全 agent 上加了兩件事。

**壓縮**：

```python
def split_for_compact(messages):
    system, rest = messages[:1], messages[1:]
    user_indexes = [i for i, m in enumerate(rest) if m["role"] == "user"]
    if len(user_indexes) <= KEEP_LAST_USER_TURNS:
        return None
    cut = user_indexes[-KEEP_LAST_USER_TURNS]       # 切在 user 訊息上
    return system, rest[:cut], rest[cut:]

def compact(messages):
    system, head, tail = split_for_compact(messages)
    summary = chat([{"role": "user", "content": "把以下對話壓縮成精簡摘要…" + transcript}])
    messages[:] = system + [{"role": "assistant", "content": f"[較早對話摘要]\n{summary}"}] + tail
```

`TOKEN_BUDGET` 故意設得很小（6000），聊幾輪、讀幾個檔就會觸發自動壓縮。用 `/context` 看大小變化，用 `/compact` 手動壓縮。

**長期記憶**：`remember` 工具把事實寫進 `code/memory.md`；每次啟動時 `build_system()` 會把它塞進 system prompt 的 `<memory>` 區塊。試試：

```
你：記住我習慣用繁體中文，而且程式碼註解也要中文
（離開，重新執行）
你：/memory
```

## 故意弄壞

1. **切在錯的地方**：把 `cut = user_indexes[-KEEP_LAST_USER_TURNS]` 改成 `cut = len(rest) - 3`（固定保留最後三則）。讓 agent 用工具做事，觸發壓縮後，很可能會收到 400。
2. **把 `TOKEN_BUDGET` 設成 100**：每一輪都壓縮，摘要的摘要的摘要，細節快速流失。問它「我一開始問了什麼」，答案會越來越模糊。
3. **摘要時不提醒「僅供參考」**：拿掉摘要前面的 `[較早對話摘要，僅供參考]`。模型有時會把摘要裡「之前的任務」當成現在要做的事，又重做一次。
4. **讓模型自動記憶**：把 `remember` 的說明改成「把所有有用的資訊都記下來」。聊幾輪後看 `memory.md`，會塞滿「使用者問了天氣」這種沒用的東西。

## mid3 怎麼做

### 三道防線都有

| 防線 | 位置 | 數值 |
|---|---|---|
| 源頭截斷 | `executor-runner.ts` 的 `capToolOutput()` | `read_file` 24000 字、其他工具 8000 字，超過時保留頭尾、中間截掉 |
| 滑動視窗 | `agent.ts` 的 `trimMessagesToTokenBudget()` | context window 的 80% |
| 自動壓縮 | `agent.ts` 的 `maybeAutoCompactHistory()` | 估算超過預算的 90% 時觸發 |

還有一道更底層的：`MAX_SHELL_OUTPUT_CHARS = 2MB`。指令執行**期間**累積的輸出超過 2MB 就直接砍掉程序。`yes` 或 `cat` 一個巨大檔案，在截斷之前就可能把記憶體吃光。

### 送出前一定要整理

`agent.ts` 的 `buildRequestMessages()`：

```ts
const windowed = sanitizeToolMessages(this.messages);
const reserved = estimateTextTokens(system) + estimateToolsTokens(tools);   // 先扣掉 system 和工具說明書
const historyBudget = requestBudgetTokens(...) - reserved;
const trimmed = sanitizeToolMessages(trimMessagesToTokenBudget(windowed, historyBudget));
```

注意 `sanitizeToolMessages()` 被呼叫了**兩次**。滑動視窗從最舊的開始丟，可能丟掉 assistant 卻留下它的 tool 結果，所以裁完要再清一次。這個函式做的事情：

- 找不到對應 assistant 的 `tool` 訊息 → 丟掉
- `tool_calls` 沒有全部得到回覆的 `assistant` → 有文字就只留文字，沒文字就整則丟掉

這就是本章「故意弄壞」第 1 點的正式解法：與其小心不切錯，不如切完之後**修復成合法序列**。

另一個細節：工具說明書（`tools`）也佔 token。mid3 的工具定義加起來有好幾千字，`estimateToolsTokens()` 會先把它扣掉。

### 壓縮

`mid3/src/core/conversation-compressor.ts`：

```ts
export const COMPACT_KEEP_LAST_USER_EXCHANGES = 3;   // 保留最近 3 輪

const SUMMARY_PREFIX = [
  "[CONTEXT SUMMARY - REFERENCE ONLY]",
  "以下是較早對話摘要，只供歷史參考；目前任務以摘要後最新 user 訊息為準。",
  "不要主動延續摘要中的舊任務，除非最新 user 訊息明確要求。",
].join("\n");
```

`splitMessagesForCompact()` 也是從後往前數 user 訊息來決定切點，跟本章一樣。摘要的 prompt 要求保留「使用者目標、已做決策、重要檔案/命令/結果、目前狀態、未解問題」，並且**明確區分已完成和待處理**。`SUMMARY_PREFIX` 那三行就是「故意弄壞」第 3 點的解法。

還有 `redactSensitiveText()`：送去摘要之前，先用正規表示式把 `sk-...`、`ghp_...`、`api_key=...`、`Authorization: Bearer ...` 換成 `[REDACTED]`。摘要會長期留在 context 裡，不能讓 key 被一起保存下來。

### 長期記憶

`mid3/src/core/memory-store.ts` 管理單一檔案 `~/.mid3/memories/MEMORY.md`，每條記憶是一行 Markdown：

```
- [2026-06-17] 使用者偏好繁體中文回覆
```

模型透過 `memory` 工具操作它，有三種動作：`add`、`remove`（依關鍵字刪除）、`replace`（依關鍵字覆寫）。工具說明寫得很明確：

> Call this only when the user explicitly asks to remember, forget, or update a fact... Do not record trivial or conversational content.

記憶內容由 `Agent.systemMessage()` 加在 system prompt 後面（`Long-term memory:\n...`）。比本章多了「刪除」和「修改」：記憶會過期，使用者要能叫它忘掉。

### 另一種 context：檢索（RAG）

mid3 還有一個 `src/context/` 資料夾，做的是另一件事：把專案的程式碼切成小段（`chunker.ts`），存進 SQLite 的全文檢索索引（`sqlite-fts`），使用者提問時搜尋相關片段（`composeContext()`）塞進 prompt。

這是 **RAG（Retrieval-Augmented Generation）**的概念：不是把所有東西都放進 context，而是**需要時才查**。跟壓縮剛好相反，壓縮是把已經在裡面的變小，檢索是只放需要的進來。

## 對話練習

- 「什麼是 lost in the middle？context 越長模型表現越差的原因是什麼？」
- 「壓縮、滑動視窗、RAG 各適合什麼情境？」
- 「為什麼 mid3 估算 token 用『字元數 / 4』？對中文來說這個估計準嗎？要準確計算該怎麼做？」
- 「全文檢索（FTS）和向量檢索（embedding）有什麼差別？各有什麼優缺點？」

## 小結

- 短期記憶會滿：源頭截斷 → 滑動視窗 → 壓縮，由輕到重。
- 裁切 messages 時不能破壞 `assistant(tool_calls)` ↔ `tool` 的配對；最穩的做法是裁完再修復。
- 長期記憶存在檔案裡，啟動時放進 system prompt；用工具讓模型在被要求時才寫入。
- **限制**：到目前為止都假設對面是 OpenAI 相容格式。但如果想換成 Claude 或 Gemini，會發現它們的 API 長得不一樣。
