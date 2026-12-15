# 從 LLM API 到 Agent：一步一步自己蓋出來

這本書記錄怎麼從「對 LLM 發一個 HTTP 請求」開始，一層一層加功能，最後走到一個完整的 coding agent（mid3）。

每一章只多加**一個**新概念，並附上一支能跑的最小程式。前一章的限制，就是下一章要解決的問題。

## 目錄

| 章 | 主題 | 這章解決什麼 | 程式 |
|---|---|---|---|
| [00](00-preface.md) | 前言：怎麼用這本書 | 學習方法：對話 → 寫程式 → 寫書 | — |
| [01](01-api.md) | LLM API 就是一個 HTTP 請求 | 怎麼跟遠端的模型講話 | [ch01_api.py](code/ch01_api.py) |
| [02](02-messages.md) | 模型沒有記憶 | 為什麼它記得上一句 | [ch02_messages.py](code/ch02_messages.py) |
| [03](03-text-tools.md) | 讓模型動手：文字標籤 | 只會吐文字的模型怎麼執行指令 | [ch03_text_tools.py](code/ch03_text_tools.py) |
| [04](04-tool-calling.md) | 原生 Tool Calling | 讓「呼叫工具」變成結構化資料 | [ch04_tool_calling.py](code/ch04_tool_calling.py) |
| [05](05-agent-loop.md) | Agent Loop | 一次工具不夠，要循環到什麼時候 | [ch05_agent_loop.py](code/ch05_agent_loop.py) |
| [06](06-safety.md) | 安全與核准 | 模型想 `rm -rf` 怎麼辦 | [ch06_safety.py](code/ch06_safety.py) |
| [07](07-context.md) | Context 與長期記憶 | 對話太長、塞不下怎麼辦 | [ch07_context.py](code/ch07_context.py) |
| [08](08-providers.md) | 接上多家模型 | 各家 API 格式不同怎麼統一 | [ch08_providers.py](code/ch08_providers.py) |
| [09](09-multi-agent.md) | 多 Agent 分工 | 一個 agent 做到底品質不穩怎麼辦 | [ch09_multi_agent.py](code/ch09_multi_agent.py) |
| [10](10-product.md) | 從玩具到產品：mid3 全貌 | 要給別人用還缺什麼 | — |

## 怎麼跑範例

```bash
cd hw10/book/code
export NVIDIA_API_KEY=你的key
python ch01_api.py
```

第 4 章起共用 [llm.py](code/llm.py)。要換成其他 OpenAI 相容的服務，設定 `LLM_BASE_URL`、`LLM_MODEL`、`LLM_API_KEY` 即可。第 8 章不連網，沒有 key 也能跑。

## 三個參照點

整本書會反覆拿三份程式來比較：

- `hw10/model_test/chat.py`：最陽春的聊天程式（第 1、2 章）
- `hw10/model_test/agent.py`：用 `<shell>` 標籤的早期 agent（第 3、5、6、7 章）
- **mid3**：自己寫的完整 coding agent，TypeScript + Bun（第 4 章以後）
