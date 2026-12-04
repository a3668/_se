"""第 4 章以後共用的最小 LLM client。

刻意用 urllib 手寫，不用 openai 套件，好讓每一個 JSON 欄位都看得見。
預設接 NVIDIA（OpenAI 相容格式），可用環境變數換成其他相容服務：

    export NVIDIA_API_KEY=...                     # 或 LLM_API_KEY
    export LLM_BASE_URL=https://integrate.api.nvidia.com/v1
    export LLM_MODEL=nvidia/nemotron-3.5-lightning-30b-a3b
"""

import json
import os
import urllib.error
import urllib.request

BASE_URL = os.environ.get("LLM_BASE_URL", "https://integrate.api.nvidia.com/v1")
MODEL = os.environ.get("LLM_MODEL", "nvidia/nemotron-3.5-lightning-30b-a3b")
API_KEY = os.environ.get("LLM_API_KEY") or os.environ["NVIDIA_API_KEY"]


def chat(messages, tools=None, max_tokens=4096, verbose=False):
    """送出一次 chat completions 請求，回傳 choices[0].message（dict）。"""
    body = {"model": MODEL, "messages": messages, "max_tokens": max_tokens}
    if tools:
        body["tools"] = tools

    if verbose:
        print("──── 送出的 request body ────")
        print(json.dumps(body, ensure_ascii=False, indent=2))

    req = urllib.request.Request(
        f"{BASE_URL}/chat/completions",
        data=json.dumps(body).encode(),
        headers={
            "Authorization": f"Bearer {API_KEY}",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=120) as resp:
            data = json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"HTTP {e.code}：{e.read().decode()}") from None

    if verbose:
        print("──── 收到的 response ────")
        print(json.dumps(data, ensure_ascii=False, indent=2))

    return data["choices"][0]["message"]


def assistant_message(msg):
    """把 API 回來的 message 整理成可以再送回去的 assistant 訊息。

    API 回傳的 message 可能夾帶 reasoning_content 等額外欄位，
    有些服務不接受你把這些欄位原封不動送回去，所以只留標準欄位。
    """
    cleaned = {"role": "assistant", "content": msg.get("content")}
    if msg.get("tool_calls"):
        cleaned["tool_calls"] = msg["tool_calls"]
    return cleaned
