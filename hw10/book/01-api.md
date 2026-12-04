# 01 LLM API 就是一個 HTTP 請求

## 問題

模型跑在 NVIDIA、OpenAI、Anthropic 的機房裡，參數有幾百 GB，不可能裝在自己電腦上。那程式要怎麼「跟它講話」？

## 核心概念

答案很樸素：**送一個 HTTP POST，收一個 JSON 回來。**跟呼叫天氣 API、登入 API 沒有本質差別。

一次請求有四個部分：

| 部分 | 內容 | 例子 |
|---|---|---|
| 網址 | 哪一家、哪個功能 | `https://integrate.api.nvidia.com/v1/chat/completions` |
| 標頭 | 你是誰、送什麼格式 | `Authorization: Bearer <key>`、`Content-Type: application/json` |
| body | 要問什麼 | `{"model": "...", "messages": [...]}` |
| 回應 | 模型的回答 | `{"choices": [{"message": {"content": "..."}}], "usage": {...}}` |

`messages` 是一個陣列，每則訊息都有 `role`：

- `system`：給模型的角色設定與規則
- `user`：使用者說的話
- `assistant`：模型說過的話

`usage` 記錄這次用了多少 token。**token 就是錢**，之後每一章做的事（加工具、加記憶）都會讓 token 變多，這是貫穿全書的成本壓力。

## 最小程式

[code/ch01_api.py](code/ch01_api.py) 只問一個問題，把 request 和 response 原封不動印出來。核心就五步：

```python
body = {"model": MODEL, "messages": [{"role": "user", "content": question}]}
data = json.dumps(body).encode()                       # dict → JSON → bytes
req = urllib.request.Request(URL, data=data, headers={
    "Authorization": f"Bearer {API_KEY}",
    "Content-Type": "application/json",
})
with urllib.request.urlopen(req) as resp:
    result = json.loads(resp.read().decode())          # bytes → JSON → dict
print(result["choices"][0]["message"]["content"])
```

跑一次，仔細看印出來的完整 response。除了 `content` 之外，還有 `finish_reason`（為什麼停下來）、`usage`（花了多少），有些模型還會多一個 `reasoning_content`（思考過程）。

## 三種發請求的寫法

同一個請求可以用三種方式送出，差別只在「誰幫你做了多少事」：

| 寫法 | 例子 | 自己要做的事 | 適合 |
|---|---|---|---|
| `urllib`（內建） | `model_test/chat.py` | 轉 JSON、編碼成 bytes、解析回應、處理錯誤 | 想看清楚每一步 |
| `requests`（要安裝） | `requests.post(url, headers=..., json=body)` | 只要組 body | 一般腳本 |
| `openai` SDK | `client.chat.completions.create(model=..., messages=...)` | 幾乎什麼都不用 | 正式專案 |

這本書刻意用 urllib，因為**看不見的東西就學不會**。用 SDK 時，你不會意識到 `arguments` 其實是字串、工具結果的 `role` 是 `tool`，這些細節第 4 章會一直遇到。

### 「OpenAI 相容」是什麼意思

NVIDIA 的 API 用跟 OpenAI 一模一樣的網址路徑（`/v1/chat/completions`）和 JSON 格式。所以 `openai` 套件只要把 `base_url` 換掉就能接 NVIDIA：

```python
client = AsyncOpenAI(base_url="https://integrate.api.nvidia.com/v1", api_key=NVIDIA_API_KEY)
```

`model_test/agent.py` 從 Azure 換到 NVIDIA，就只改了這兩個參數和模型名稱。很多服務（Ollama、vLLM、Groq、Azure）都提供相容格式，這是業界的事實標準。但 Anthropic、Gemini 有自己的格式，這是第 8 章的問題。

## 故意弄壞

1. **把 API key 改錯一個字**：會收到 `HTTP 401`，這是標頭的責任。
2. **把 `model` 改成不存在的名字**：會收到 `404` 或 `400`，錯誤訊息通常會告訴你有哪些可用的模型。
3. **把 `max_tokens` 設成 5**：回答會被截斷，`finish_reason` 變成 `"length"`，不是 `"stop"`。之後寫 agent 時，要靠這個欄位判斷模型是「說完了」還是「被切斷了」。
4. **刪掉 `.encode()`**：Python 會報錯，因為 HTTP body 必須是 bytes，不能是 str。

## mid3 怎麼做

mid3 用 TypeScript 寫，發請求用的是 JavaScript 內建的 `fetch`，地位跟 Python 的 urllib 一樣：內建、不用安裝，但 JSON 要自己轉。

`mid3/src/llm/provider-formats.ts` 的 `postChatCompletions()`：

```ts
const response = await fetch(`${options.base}/chat/completions`, {
  method: "POST",
  headers: chatCompletionsHeaders(options.apiKey, options.extraHeaders),
  body: JSON.stringify(options.body),
  signal: options.signal,
});
```

跟 ch01_api.py 是同一件事。值得注意的是 mid3 **先用 `.text()` 讀回應、再自己 parse JSON**，原始碼註解寫了原因：有些廠商的錯誤回應不是合法 JSON，直接 `.json()` 會丟出解析錯誤，把真正的 HTTP 狀態碼（例如 Azure 內容過濾的 400）蓋掉。這是踩過坑才會寫出來的細節。

mid3 沒有用任何官方 SDK（`package.json` 裡沒有 `openai` 或 `@anthropic-ai/sdk`），因為它要同時支援八種以上的服務，自己控制每個請求比較好統一。

## 對話練習

- 「HTTP 狀態碼 401、403、429、500 在 LLM API 裡通常代表什麼？遇到時程式該怎麼處理？」
- 「為什麼 API key 要放在標頭而不是網址裡？」
- 「token 是怎麼算的？中文和英文一個字各大約多少 token？」
- 「`finish_reason` 有哪些可能的值？各代表什麼？」

## 小結

- LLM API = HTTP POST + JSON，沒有魔法。
- 必要欄位只有 `model` 和 `messages`；回答在 `choices[0].message.content`。
- urllib、requests、SDK 做的是同一件事，只是幫你包了多少。
- **限制**：每次請求都是獨立的。問完一題再問下一題，模型完全不記得上一題，這是下一章的問題。
