# 05 Agent Loop

## 問題

「找出這個資料夾裡最長的 .py 檔，告訴我它在做什麼」。這需要：列目錄 → 數行數 → 讀那個檔 → 回答。上一章的程式只跑一輪工具，不夠。要跑幾輪？誰決定？

## 核心概念

**讓模型決定。**程式只要一直問，直到模型不再要求工具為止：

```
while True:
    回應 = 問模型(messages, tools)
    把回應加進 messages
    if 回應沒有 tool_calls:
        return 回應.content          ← 模型覺得夠了，這就是答案
    for 每個 tool_call:
        結果 = 執行工具
        把結果加進 messages          ← 下一輪模型就看得到
```

就這樣。**Agent 和聊天機器人的差別，就是這個迴圈。**聊天機器人是「你問、它答」；agent 是「你給目標、它自己決定要做幾步」。

### 三個必要的保險

一個只有 `while True` 的 agent 會出事：

| 風險 | 保險 | 本書範例 |
|---|---|---|
| 模型一直呼叫工具停不下來 | 最大步數 | `max_steps=10` |
| 工具出錯，整個程式崩潰 | 錯誤也當成結果回報給模型 | `except Exception as e: return f"錯誤：{e}"` |
| 工具輸出太長（讀到一個 10MB 的檔案） | 截斷 | `MAX_TOOL_OUTPUT = 4000` |

第二點特別重要：**錯誤不是例外，是資訊。**檔案不存在、指令打錯，把錯誤訊息交給模型，它通常會自己修正（換個路徑、改個參數）。如果你直接讓程式崩潰，就剝奪了它自我修正的機會。

## 最小程式

[code/ch05_agent_loop.py](code/ch05_agent_loop.py) 的 `run_agent()` 只有約 20 行，是整本書最重要的函式。第 6、7、9 章全都重用它：

```python
def run_agent(messages, tools, execute_tool, max_steps=10, log=print):
    for step in range(1, max_steps + 1):
        msg = chat(messages, tools=tools)
        messages.append(assistant_message(msg))

        calls = msg.get("tool_calls") or []
        if not calls:                        # 停止條件
            return msg.get("content") or ""

        for call in calls:
            name = call["function"]["name"]
            try:
                args = json.loads(call["function"]["arguments"] or "{}")
            except json.JSONDecodeError as e:
                result = f"錯誤：參數不是合法 JSON（{e}），請重新呼叫。"
            else:
                if isinstance(args, dict):           # null、[] 也是合法 JSON，但不能當參數
                    result = execute_tool(name, args)
                else:
                    result = "錯誤：參數必須是 JSON 物件（{...}），請重新呼叫。"
            if len(result) > MAX_TOOL_OUTPUT:
                result = result[:MAX_TOOL_OUTPUT] + "…（已截斷）"
            messages.append({"role": "tool", "tool_call_id": call["id"], "content": result})

    return f"（已達最大步數 {max_steps}，強制停止）"
```

注意 `execute_tool` 是當參數傳進來的。**「迴圈」和「工具怎麼執行」被刻意分開**，這樣第 6 章可以換一個有安全檢查的 `execute_tool`，迴圈一行都不用改。

這支程式提供三個工具：`list_files`、`read_file`、`run_shell`（每次都會問你 y/N）。試試看：

- 「這個資料夾裡哪個 .py 檔最長？它在做什麼？」
- 「llm.py 有幾個函式？分別做什麼？」
- 「建立一個 hello.txt，內容寫今天的日期」

看 `[1] list_files {...}`、`[2] read_file {...}` 這些 log，就能看到模型自己規劃的步驟。

## 故意弄壞

1. **`max_steps=1`**：多步驟的任務會做到一半就被強制停止。
2. **拿掉 try/except**：讓模型讀一個不存在的檔案。有 try/except 時，模型看到錯誤會改用 `list_files` 找正確檔名；沒有時，程式直接崩潰。
3. **拿掉截斷**：叫它讀一個很大的檔案（例如 `node_modules` 裡的某個 .js）。context 瞬間暴增，下一輪可能就超過上限而回 400，或是變得很慢、很貴。
4. **停止條件改成「只要有 content 就停」**：有些模型會在呼叫工具的同時附一句「讓我查一下」。如果看到 content 就停，任務會在第一步就結束。這就是為什麼**停止條件是「沒有 tool_calls」，而不是「有 content」**。

## 跟 agent.py 比較

`model_test/agent.py` 也有迴圈（第 435 行起的 `while True`），但它的停止條件是靠解析文字：

```python
shell_matches = re.findall(r'<shell>(.+?)</shell>', current_response, re.DOTALL)
if shell_matches:
    ... 執行，然後 continue
if "<end/>" in current_response:
    break
```

| | agent.py | ch05_agent_loop.py |
|---|---|---|
| 判斷要不要繼續 | 有沒有 `<shell>` 文字 | 有沒有 `tool_calls` 欄位 |
| 判斷結束 | 有沒有 `<end/>` 文字（還要處理只有 `<end/>` 的情況） | 沒有 `tool_calls` 就結束 |
| 指令失敗時 | 整個中止（`command_failed` → `break`） | 把錯誤交給模型，讓它自己修 |
| 每輪的 prompt | 重組一個新的 `follow_up_prompt` 字串 | 只 append 一則 tool 訊息 |

最後一列的差別很大：agent.py 每輪都重新組一段很長的提示，裡面再塞一次 context。ch05 只是在 messages 後面加東西，前面的部分完全不變，模型看到的是一段連續的對話。

## mid3 怎麼做

mid3 的迴圈在 `mid3/src/core/executor-runner.ts` 的 `run()`。骨架跟 `run_agent()` 一樣，但每一個保險都做得更細：

```ts
let response = await executor.chat(this.initialPrompt(...), { tools, signal });
while (true) {
  const roundStatus = budget.startRound();                 // 保險：回合數、總時間
  if (!roundStatus.ok) return this.abort(...);

  const commands = this.commandsFromToolCalls(response.toolCalls);
  if (commands.length === 0) {                             // 停止條件
    if (!hasVisibleContent(response.content)) return this.abort(...);
    return this.complete(taskRecord, cleanFinalSummary(response.content));
  }
  for (const item of commands) {
    ...
    output = await this.executeTrackedAction(...);
    const cappedOutput = capToolOutput(command, output, ...);   // 保險：截斷
    executor.appendToolResult(item.toolCall, cappedOutput);
  }
  ...
  response = await executor.chat(this.followUpPrompt(task), { tools, signal });
}
```

mid3 比本章多出來的東西：

| 機制 | 位置 | 解決什麼 |
|---|---|---|
| 明確的完成工具 | `submit_execution_result` | 「沒有 tool_calls」有時是模型偷懶或卡住，不一定是真的做完。讓模型主動呼叫「我做完了」更可靠 |
| 預算管理 | `core/budget-manager.ts` | 不只限制回合數（120），還限制總工具次數（200）、總時間（30 分鐘）、**同一個動作重複次數**（4 次）、**連續沒進展的回合**（15 回合） |
| 同一個動作重複 | `maxRepeatedAction` | 模型常會卡在「執行同一條指令 → 失敗 → 再執行同一條」的迴圈。超過次數會暫停並問使用者 |
| 修復提示 | `repairPrompt()` | 工具失敗時不是只回傳錯誤，還會額外提醒模型「上一個動作失敗了，先修這個」 |
| patch 失敗三次就改寫整檔 | `forceRewrite = failures >= 3` | 局部修改一直對不上時，改叫它重寫整個檔案 |
| 只有思考、沒有可見輸出 | `hasVisibleContent()` | 推理模型有時只產生思考內容就停了，不能算完成 |
| 取消 | `signal` / `throwIfAborted()` | 使用者按 Esc 時，迴圈要能乾淨地中斷 |

這些全部都是「迴圈會出什麼事」的答案，每一條背後大概都對應一次真實的失敗經驗。

## 對話練習

- 「ReAct 迴圈和這裡的 agent loop 有什麼不同？」
- 「agent 常見的失敗模式有哪些？（例如重複同一個動作、過早宣布完成）各要怎麼偵測？」
- 「為什麼要讓模型主動呼叫 submit 工具來宣告完成，而不是看它有沒有繼續呼叫工具？」

## 小結

- Agent = LLM + 工具 + 迴圈。迴圈的停止條件是「模型不再呼叫工具」。
- 三個基本保險：最大步數、錯誤當結果、輸出截斷。
- 迴圈與工具執行分開，之後才能換掉執行層而不動迴圈。
- **限制**：現在模型可以自己決定執行任何指令，唯一的防線是使用者每次按 y/N。按到第二十次，你就會開始不看直接按 y。
