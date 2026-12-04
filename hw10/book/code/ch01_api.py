"""第 1 章：一次 API 呼叫就是一個 HTTP POST。

只問一個問題、不串流、不記憶，把整個 request 和 response 都印出來。
執行：python ch01_api.py "天空為什麼是藍的？"
"""

import json
import os
import sys
import urllib.request

URL = "https://integrate.api.nvidia.com/v1/chat/completions"
MODEL = "nvidia/nemotron-3.5-lightning-30b-a3b"
API_KEY = os.environ["NVIDIA_API_KEY"]

question = sys.argv[1] if len(sys.argv) > 1 else "用一句話解釋什麼是 LLM。"

# 1. 準備 body：model + messages 是唯二的必要欄位
body = {
    "model": MODEL,
    "messages": [{"role": "user", "content": question}],
    "max_tokens": 1024,
}
print("=== request body ===")
print(json.dumps(body, ensure_ascii=False, indent=2))

# 2. dict → JSON 字串 → bytes，HTTP 只能傳 bytes
data = json.dumps(body).encode()

# 3. 組 HTTP 請求：網址 + 標頭（帶 API key 證明身分）+ body
req = urllib.request.Request(URL, data=data, headers={
    "Authorization": f"Bearer {API_KEY}",
    "Content-Type": "application/json",
})

# 4. 送出、讀回 bytes、解碼、解析 JSON
with urllib.request.urlopen(req, timeout=60) as resp:
    result = json.loads(resp.read().decode())

print("\n=== 完整 response ===")
print(json.dumps(result, ensure_ascii=False, indent=2))

# 5. 真正的回答藏在 choices[0].message.content
print("\n=== 模型的回答 ===")
print(result["choices"][0]["message"]["content"])

# 6. usage 告訴你這次花了多少 token（= 多少錢）
print("\n=== token 用量 ===")
print(result.get("usage"))
