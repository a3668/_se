# 04 原生 Tool Calling

## 問題

上一章的文字標籤要自己解析、會被模型寫錯、參數難以表達、工具結果還得偽裝成使用者的話。能不能讓 API 直接告訴我們「模型想呼叫哪個工具、參數是什麼」？

## 核心概念

現代的 LLM API 都內建 **tool calling**（也叫 function calling）。流程變成：

```
你  ──[messages + tools 說明書]──▶ 模型
你  ◀──[tool_calls: 名稱 + 參數]──── 模型       ← 結構化資料，不是文字
你  執行工具
你  ──[role:"tool", tool_call_id, 結果]──▶ 模型
你  ◀──[content: 最終回答]──────────── 模型
```

### 1. 工具說明書：`tools`

用 JSON Schema 描述有哪些工具、每個參數的型別：

```json
{
  "type": "function",
  "function": {
    "name": "list_files",
    "description": "列出指定資料夾裡的檔案與子資料夾名稱。",
    "parameters": {
      "type": "object",
      "properties": { "path": { "type": "string", "description": "資料夾路徑" } },
      "required": ["path"]
    }
  }
}
```

`description` 很重要。模型是靠讀這段文字來決定**什麼時候**該用這個工具。寫得含糊，它就會在不該用的時候用，或該用的時候不用。

### 2. 模型的回應：`tool_calls`

模型決定要用工具時，`content` 通常是 `null`，多了一個 `tool_calls` 陣列：

```json
{
  "role": "assistant",
  "content": null,
  "tool_calls": [{
    "id": "call_abc123",
    "type": "function",
    "function": { "name": "list_files", "arguments": "{\"path\": \".\"}" }
  }]
}
```

兩個容易踩的坑：

- **`arguments` 是 JSON 字串，不是物件**。要再 `json.loads()` 一次。而且模型可能產生不合法的 JSON，要接住例外。
- **`finish_reason` 會變成 `"tool_calls"`**，不是 `"stop"`。

### 3. 送回結果：`role: "tool"`

```json
{ "role": "tool", "tool_call_id": "call_abc123", "content": "a.py\nb.py" }
```

`tool_call_id` 把結果跟呼叫配對起來。模型一次可能要求好幾個工具，靠 id 才知道哪個結果是哪個呼叫的。

**而且 assistant 那則含有 `tool_calls` 的訊息也必須留在 messages 裡**，順序必須是：

```
assistant(tool_calls: [A, B]) → tool(A 的結果) → tool(B 的結果) → ...
```

少了 assistant 那則、或少了任何一個 tool 結果，大部分 API 會直接回 `400 Bad Request`。這條規則在第 7 章做壓縮時會變成大麻煩。

## 跟第 3 章比較

| | 文字標籤（第 3 章） | 原生 tool calling |
|---|---|---|
| 怎麼知道要用工具 | 正規表示式掃文字 | 檢查 `tool_calls` 欄位 |
| 參數 | 一整串文字，自己切 | JSON 物件，有型別 |
| 一次多個工具 | 要自己設計格式 | 原生支援，陣列 |
| 結果送回 | 偽裝成 `user` 訊息 | 專用的 `tool` 角色 |
| 格式錯誤 | 常見，自己補洞 | 少見（模型經過專門訓練），但 `arguments` 仍可能壞掉 |
| 模型支援 | 任何模型 | 要模型與 API 都支援 |

最後一列要注意：不是每個模型都支援 tool calling。如果範例跑起來模型一直不呼叫工具、或回傳錯誤，換一個標明支援 function calling 的模型試試。

## 最小程式

[code/ch04_tool_calling.py](code/ch04_tool_calling.py) 只跑一輪，但用 `verbose=True` 把**每一次 request 和 response 的完整 JSON** 都印出來。這是整本書最值得盯著輸出看的一支程式。

```bash
python ch04_tool_calling.py "這個資料夾裡有哪些 .py 檔？"
```

看輸出時找這幾件事：

1. 第 1 次 request 裡的 `tools` 長什麼樣子。
2. 第 1 次 response 的 `content` 是不是 `null`、`tool_calls` 裡的 `arguments` 是不是字串。
3. 第 2 次 request 的 `messages` 多了哪兩則（assistant + tool）。
4. 第 2 次 response 終於有 `content` 了。

## 故意弄壞

1. **不 append assistant 訊息**：註解掉 `messages.append(assistant_message(msg))`，只送 tool 結果。API 會回 400，錯誤訊息大概是「tool message must follow an assistant message with tool_calls」。
2. **`tool_call_id` 亂填**：改成 `"call_xxx"`，同樣 400。
3. **把 `description` 改成「沒什麼用的工具」**：模型很可能就不呼叫它了，直接用猜的回答。
4. **問一個不需要工具的問題**：「1+1 等於多少？」模型應該直接回答，`tool_calls` 不會出現。**用不用工具是模型決定的**，你只是提供選項。
5. **故意回傳錯誤**：讓 `list_files` 永遠回傳「錯誤：權限不足」。看模型怎麼跟使用者解釋，有些模型會嘗試換路徑重試。

## mid3 怎麼做

### 工具說明書

`mid3/src/agents/tool-defs.ts` 定義了所有工具，格式跟本章完全一樣：

```ts
const runShellTool: ToolSchema = {
  type: "function",
  function: {
    name: "run_shell",
    description: "Run a shell command. The caller's role decides whether the command is read-only or writable.",
    parameters: {
      type: "object",
      additionalProperties: false,
      properties: { command: { type: "string", description: "The exact shell command to run." } },
      required: ["command"],
    },
  },
};
```

`additionalProperties: false` 告訴模型不准多塞參數。

mid3 一共有這些工具：`run_shell`、`read_file`、`write_file`、`patch`、`memory`、`run_executor`、`run_evaluator`、`submit_execution_result`、`submit_verdict`。最後四個很特別，它們不是「操作電腦」，而是**用工具呼叫來表達流程控制**：交辦任務、回報完成、提交判決。第 9 章會細講。

### 內部統一格式

`mid3/src/llm/types.ts`：

```ts
export interface ToolCall {
  id: string;
  name: string;
  arguments: Record<string, unknown>;   // ← 已經是物件，不是字串
}

export interface ChatMessage {
  role: "system" | "user" | "assistant" | "tool";
  content: string | null;
  toolCalls?: ToolCall[];
  toolCallId?: string;
}
```

注意 `arguments` 在 mid3 內部已經是物件。字串轉物件這件事，在收到回應的那一刻就由 normalizer 做掉了（`openai-chat-normalizer.ts`），送出時再由 `toOpenAiMessage()` 轉回字串。mid3 其他所有程式碼都不用再管「它是字串」這件事。第 8 章會解釋為什麼要多這一層。

## 對話練習

- 「模型是怎麼被訓練成會輸出 tool_calls 的？它內部看到的格式長什麼樣子？」
- 「parallel tool calls 是什麼？什麼情況下一次呼叫多個工具會出問題？」
- 「tool 的 description 要怎麼寫，模型才會在對的時機用它？」
- 「`tool_choice` 參數可以做什麼？什麼時候會想強制模型一定要用某個工具？」

## 小結

- 原生 tool calling 把「想用什麼工具」從文字變成結構化資料。
- 三個要素：`tools`（說明書）、`tool_calls`（模型的要求）、`role: "tool"` + `tool_call_id`（你的回覆）。
- `arguments` 是字串；assistant 與 tool 訊息必須成對出現。
- **限制**：這支程式只跑一輪。但真實任務常常要好幾步，例如先列目錄、再讀檔、再改檔。程式要怎麼知道該繼續還是該停？
