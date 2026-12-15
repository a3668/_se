# 08 接上多家模型

## 問題

第 1 章說過，NVIDIA、Ollama、Azure 都提供「OpenAI 相容」格式，換 `base_url` 就能用。但 Anthropic（Claude）、Google（Gemini）、AWS Bedrock 都有自己的格式。

如果 agent loop 裡到處寫著 `msg["tool_calls"][0]["function"]["arguments"]`，換一家廠商就要改遍整個程式。

## 核心概念

在 agent 和 API 之間加一層**轉接頭**：

```
           ┌──── to_openai()    ──▶ NVIDIA / Ollama / Azure ──▶ normalize_openai()    ────┐
agent ─────┼──── to_anthropic() ──▶ Claude                  ──▶ normalize_anthropic() ────┼───▶ agent
（內部格式）└──── to_gemini()    ──▶ Gemini                  ──▶ normalize_gemini()    ────┘  （內部格式）
```

- agent 只認得一種**內部統一格式**。
- 送出前：內部格式 → 各家格式。
- 收到後：各家格式 → 內部格式。這一步叫 **normalizer（正規化器）**。

新增一家廠商，只要多寫一對轉換函式，agent loop 完全不用動。這是**轉接頭模式（Adapter Pattern）**。

### 各家到底差在哪

同一段對話「使用者叫它列目錄 → 模型呼叫 list_files → 工具回傳結果」：

| | OpenAI 相容 | Anthropic Messages |
|---|---|---|
| 網址 | `/v1/chat/completions` | `/v1/messages` |
| system prompt | messages 裡的一則 `role: "system"` | **獨立的頂層欄位** `system` |
| 工具說明書 | `tools[].function.parameters` | `tools[].input_schema` |
| 模型呼叫工具 | `message.tool_calls[]` | `content[]` 裡 `type: "tool_use"` 的區塊 |
| 參數 | `arguments`：**JSON 字串** | `input`：**物件** |
| 工具結果 | `role: "tool"` + `tool_call_id` | **`role: "user"`**，content 裡放 `type: "tool_result"` 區塊 |
| `max_tokens` | 選填 | **必填** |
| 結束原因 | `finish_reason: "tool_calls"` | `stop_reason: "tool_use"` |

Anthropic 的 content 是**區塊陣列**：一則 assistant 訊息裡可以同時有文字區塊和多個 tool_use 區塊。OpenAI 則是把文字（`content`）和工具呼叫（`tool_calls`）放在兩個不同欄位。

Gemini 又是另一套：角色叫 `user` / `model`（不是 assistant），工具呼叫叫 `functionCall`，結果叫 `functionResponse`，API key 放在網址的 query string 裡。

## 最小程式

[code/ch08_providers.py](code/ch08_providers.py) **不連網**，只做格式轉換，所以沒有 API key 也能跑：

```bash
python ch08_providers.py
```

它會印出四段 JSON：

1. 同一段對話轉成 OpenAI 格式
2. 同一段對話轉成 Anthropic 格式
3. 一個 OpenAI 回應經過 normalizer 之後
4. 一個 Anthropic 回應經過 normalizer 之後

把 1 和 2 並排比較，再看 3 和 4 **長得一模一樣**。這就是重點：agent loop 只會看到 3、4 這種格式。

```python
def normalize_openai(resp):
    msg = resp["choices"][0]["message"]
    calls = [{"id": c["id"], "name": c["function"]["name"],
              "arguments": json.loads(c["function"]["arguments"])}    # 字串 → 物件
             for c in msg.get("tool_calls") or []]
    return {"content": msg.get("content"), "tool_calls": calls, ...}

def normalize_anthropic(resp):
    text = "".join(b["text"] for b in resp["content"] if b["type"] == "text") or None
    calls = [{"id": b["id"], "name": b["name"], "arguments": b["input"]}     # 已經是物件
             for b in resp["content"] if b["type"] == "tool_use"]
    return {"content": text, "tool_calls": calls, ...}
```

## 故意弄壞

1. **在 `to_anthropic()` 裡把 system 留在 messages 裡**：真的送給 Anthropic 會收到 400，它不接受 `role: "system"`。
2. **在 `normalize_openai()` 裡拿掉 `json.loads`**：`arguments` 變成字串，agent 呼叫工具時 `args["path"]` 會出錯。這就是為什麼要在**收到的那一刻**就轉好，不要讓字串流進 agent 裡。
3. **把 tool 結果在 Anthropic 格式裡用 `role: "tool"`**：Anthropic 沒有這個角色，會被拒絕。
4. **一次多個工具時，每個結果各包一則 user 訊息**：Anthropic 要求同一輪所有 `tool_result` 放在**緊接著的同一則** user 訊息裡。`to_anthropic()` 遇到連續的 tool 訊息會合併成一則。
5. **只統一工具呼叫，不統一結束原因**：OpenAI 正常結束是 `stop`、Anthropic 是 `end_turn`；被截斷時一個是 `length`、一個是 `max_tokens`。`FINISH_REASONS` 把它們對成同一組值，agent 才真的不用知道對面是誰。
4. **自己加一個 `to_gemini()`**：照著上面的對照表寫寫看，是理解「轉接頭」最好的練習。

## mid3 怎麼做

mid3 支援八種服務，`mid3/src/llm/` 是整個專案檔案最多的資料夾：

```
llm/
├── types.ts                          內部統一格式（ChatMessage、ToolCall、NormalizedResponse）
├── provider-descriptor.ts            描述每家服務的「設定檔」介面
├── provider-formats.ts               各種傳輸協定的實作（送請求、讀回應）
├── openai-chat-normalizer.ts         ┐
├── openai-responses-normalizer.ts    │
├── anthropic-messages-normalizer.ts  ├ 各協定的 normalizer
├── gemini-generate-content-normalizer.ts
├── bedrock-converse-normalizer.ts    │
├── ollama-chat-normalizer.ts         ┘
├── openai-compatible.ts  azure-foundry.ts  anthropic.ts  gemini.ts
└── bedrock.ts  ollama.ts  copilot.ts  codex-responses.ts      ← 每家一個 descriptor
```

### 兩個維度：協定 × 廠商

mid3 比本章多想了一層：**「說什麼語言」和「是哪一家」是兩件事。**

- **協定（wire format）**：OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Gemini、Bedrock Converse、Ollama。這決定 JSON 長什麼樣。
- **廠商（provider）**：NVIDIA、Azure Foundry、GitHub Copilot……這決定網址、認證方式、有哪些小怪癖。

很多廠商說同一種語言。NVIDIA、Azure Foundry、Copilot 都說 OpenAI Chat Completions，只是網址和標頭不同。所以 mid3 用 `ProviderDescriptor` 描述每家廠商：

```ts
export interface ProviderDescriptor {
  readonly provider: string;
  readonly apiMode: LlmProviderFormat;        // 說哪種協定
  readonly auth: "none" | "bearer";
  resolveBaseUrl(connection): string;
  resolveApiKey?(connection): string | undefined;
  buildHeaders?(connection): Record<string, string>;      // 例如 Copilot 要額外的標頭
  buildBodyExtras?(connection): Record<string, unknown>;  // 例如 reasoning、max_tokens
  onErrorBody?(context): void;                            // 例如辨識 Azure 的內容過濾錯誤
  listModels(connection, signal?): Promise<string[]>;
}
```

原始碼註解寫得很清楚：「新增一個 OpenAI 相容的服務，通常只需要一個新的 descriptor，不用寫傳輸程式碼。」

### normalizer 處理的雜事

`openai-chat-normalizer.ts` 不只是轉格式，還處理了很多本章沒碰到的狀況：

- **思考內容**：推理模型會把思考過程放在 `reasoning_content`、`reasoning` 或 `thinking` 欄位（各家名稱不同），有些甚至用 `<think>...</think>` 標籤夾在 `content` 裡。normalizer 把它們分離出來，只留下可見的回答。
- **回應結構不完整**：`choices` 不存在、`message` 不存在時，回傳一個空的合法結果，而不是讓程式崩潰。
- **內容過濾**：Azure 擋掉回應時，`finish_reason` 是 `content_filter`，normalizer 會換上一段說明文字。
- **token 用量**：各家的 `usage` 欄位名稱也不一樣，統一成 `promptTokens`、`completionTokens`。

`types.ts` 裡還有一個 `ContentFilterError` 類別，因為內容過濾被擋是**不該重試**的錯誤（重試只會被再擋一次，白白燒錢），要跟一般的網路錯誤區分開來。

## 對話練習

- 「OpenAI 的 Chat Completions API 和 Responses API 有什麼差別？為什麼 OpenAI 要推出新的？」
- 「LiteLLM、OpenRouter 這類工具在解決什麼問題？跟 mid3 自己寫 normalizer 比有什麼取捨？」
- 「推理模型（reasoning model）的思考內容，為什麼通常不建議放回下一輪的 messages？」
- 「Adapter Pattern 還常出現在哪些地方？」

## 小結

- 各家 API 的差異：system 放哪、工具結果用什麼角色、參數是字串還是物件、content 是字串還是區塊陣列。
- 解法是轉接頭：內部一種格式，送出前轉換、收到後正規化。
- mid3 把「協定」和「廠商」拆成兩個維度，新增相容廠商只要寫設定。
- **限制**：現在有一個安全、能管理記憶、能接任何模型的 agent 了。但讓**一個** agent 從頭做到尾，它常常寫完就說「完成了」，實際上檔案有錯、測試沒過。誰來檢查它？
