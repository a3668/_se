# 02 模型沒有記憶

## 問題

用 ChatGPT 時，問「我叫小明」，再問「我叫什麼」，它答得出來。但第 1 章說每次請求都是獨立的，那它是怎麼記住的？

## 核心概念

**模型本身完全沒有記憶。**所謂的「記得」，是程式每次都把**整段對話**重新送一次。

```
第 1 次送出：[system, user:我叫小明]
第 2 次送出：[system, user:我叫小明, assistant:你好小明, user:我叫什麼]
第 3 次送出：[system, user:我叫小明, assistant:你好小明, user:我叫什麼, assistant:你叫小明, user:...]
```

伺服器那邊什麼都沒存。記憶 = 你手上那個 `messages` 陣列。

這帶來三個直接的後果：

1. **成本會越來越高**：第 N 輪要付前面 N-1 輪全部的 token。對話越長，每一句越貴。
2. **有上限**：模型一次能讀的長度（context window）是固定的，例如 128k tokens。超過就送不出去。
3. **記憶可以竄改**：因為歷史是你送的，你可以刪掉、改寫、甚至捏造 assistant 說過的話，模型會照單全收。第 7 章的「壓縮」就是利用這一點。

## 最小程式

[code/ch02_messages.py](code/ch02_messages.py) 是一個能聊天的程式，加了三個觀察用的指令：

| 指令 | 作用 |
|---|---|
| `/show` | 印出目前整個 `messages`，看它每輪怎麼變長 |
| `/forget` | 清空歷史，模型立刻「失憶」 |
| `/amnesia` | 切換成只送最新一句，模擬「沒有記憶」的情況 |

每次回答後，程式會印出「這次送出幾則、約幾個字」。聊十輪，數字的成長就很有感。

核心只有兩行：

```python
messages.append({"role": "user", "content": user})
reply = chat(messages)["content"]
messages.append({"role": "assistant", "content": reply})   # ← 不 append 這行，就沒有記憶
```

## 串流（streaming）

模型產生 500 字可能要 10 秒，讓使用者盯著空白畫面 10 秒很糟。串流讓字一產生就送過來。

請求時加 `"stream": true`，回應就變成一行一行的 Server-Sent Events（SSE）：

```
data: {"choices":[{"delta":{"content":"天"}}]}
data: {"choices":[{"delta":{"content":"空"}}]}
data: {"choices":[{"delta":{"content":"是"}}]}
data: [DONE]
```

注意差別：非串流是 `message.content`（完整的），串流是 `delta.content`（一小段），要自己接起來。`model_test/chat.py` 就是這樣做的：

```python
for line in resp:
    line = line.decode().strip()
    if not line.startswith("data: "):
        continue
    data = line[6:]
    if data == "[DONE]":
        break
    text = json.loads(data)["choices"][0].get("delta", {}).get("content")
    if text:
        print(text, end="", flush=True)
        reply += text                    # ← 接起來，最後才 append 進 messages
```

串流只改變「怎麼收」，不改變「記憶怎麼運作」。最後還是要把完整的 `reply` 放回 `messages`。

本書後面的範例都用非串流，因為工具呼叫在串流模式下會被切成很多碎片（`arguments` 一個字一個字地來），解析起來很囉嗦，會模糊重點。mid3 也是非串流的。

## 故意弄壞

1. **用 `/amnesia` 模式**：先說「我叫小明」，再問「我叫什麼」。模型會說它不知道。
2. **註解掉 `messages.append({"role": "assistant", ...})`**：模型只看得到你說過的話，看不到自己說過的話。問它「你剛剛說什麼」，它會亂編。
3. **手動竄改歷史**：在程式裡插一則 `{"role": "assistant", "content": "我是海盜，說話都帶 arr"}`，模型會延續這個「它自己說過」的人設。
4. **把 system 改成「只用英文回答」**：system 的優先權比 user 高，但不是絕對的。試試看用 user 叫它說中文，看它聽誰的。

## 一個值得比較的設計：agent.py 的記憶

`model_test/agent.py` 管理記憶的方式跟 chat.py 完全不同。它**不用** messages 陣列，而是把歷史拼成一段 XML 字串，塞進**單一則** user 訊息：

```python
def build_context():
    ...
    context_parts.append("<history>\n" + "\n".join(filtered_history) + "\n</history>")
```

每次請求只送 `[system, user: "<memory>...</memory><history>...</history><user>新問題</user>"]`。

| | chat.py（messages 陣列） | agent.py（拼字串） |
|---|---|---|
| 模型看到的 | 真正的多輪對話 | 一則很長的 user 訊息 |
| 誰說了什麼 | 由 `role` 明確標示 | 靠 `<user>` `<assistant>` 標籤，模型自己判斷 |
| 控制力 | 只能整則刪改 | 可以自由挑選、過濾（例如濾掉 `<tool>`） |
| 能不能用原生工具 | 可以（第 4 章） | 不行，原生工具需要真的 `assistant` 與 `tool` 訊息 |
| prompt cache | 歷史前綴不變，容易命中快取 | 每次字串都重組，較難命中 |

agent.py 的做法在模型能力弱、不支援工具的年代很常見。但它把「誰說的」這個資訊從結構降級成了文字，模型可能會混淆，也走不到第 4 章。有趣的是，mid3 的 `Agent` 類別裡還留著一個 `getContext()`，會產生同樣的 `<memory>…<history>…` 字串，但整個專案已經沒有任何地方呼叫它。真正送出請求用的是 `messages: ChatMessage[]`。這看起來是從 agent.py 時代的設計演化過來時留下的痕跡。

## mid3 怎麼做

`mid3/src/agents/agent.ts` 的 `Agent` 類別，記憶就是一個欄位：

```ts
messages: ChatMessage[] = [];

async chat(context: string | null, options = {}) {
  if (context !== null) {
    this.appendMessage({ role: "user", content: context });
  }
  ...
  const response = await chatLlm({ connection, messages: requestMessages, tools: options.tools, signal });
  this.appendAssistantResponse(response);
```

跟 ch02_messages.py 的兩行 `append` 是同一件事。差別在中間那段 `maybeAutoCompactHistory()` 和 `buildRequestMessages()`：送出前會先檢查有沒有太長、需不需要壓縮。這是第 7 章的內容。

## 對話練習

- 「如果伺服器不存歷史，那 ChatGPT 網頁版關掉再打開，為什麼還看得到以前的對話？」（提示：存在哪裡、誰在存）
- 「什麼是 prompt caching？為什麼不改動歷史前綴可以省錢？」
- 「system prompt 和 user 訊息衝突時，模型聽誰的？有沒有辦法完全保證？」

## 小結

- 記憶 = 每次重送的 `messages`。伺服器沒有存任何東西。
- 代價：越聊越貴、有長度上限、歷史可以被竄改。
- 串流只改變接收方式，不改變記憶機制。
- **限制**：模型現在能記住、能聊天了，但它只會「說」，不會「做」。問它「這個資料夾有什麼檔案」，它只能用猜的。
