import os
import json
import urllib.request
import urllib.error

URL = "https://integrate.api.nvidia.com/v1/chat/completions"
MODEL = "nvidia/nemotron-3.5-lightning-30b-a3b"
API_KEY = os.environ["NVIDIA_API_KEY"]
messages = []

print(f"模型：{MODEL}（輸入 exit 離開）")
while True:
    user = input("\n你：").strip()
    if user in ("exit", "quit"):
        break
    if not user:
        continue

    messages.append({"role": "user", "content": user})
    body = json.dumps({
        "model": MODEL,
        "messages": messages,
        "max_tokens": 4096,
        "stream": True,
    }).encode()

    req = urllib.request.Request(URL, data=body, headers={
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json",
        "Accept": "text/event-stream",
    })

    print("AI：", end="", flush=True)
    reply = ""
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            for line in resp:
                line = line.decode().strip()
                if not line.startswith("data: "):
                    continue
                data = line[6:]
                if data == "[DONE]":
                    break
                chunk = json.loads(data)
                if chunk.get("choices"):
                    text = chunk["choices"][0].get("delta", {}).get("content")
                    if text:
                        print(text, end="", flush=True)
                        reply += text
    except urllib.error.HTTPError as e:
        print(f"\n錯誤 {e.code}：{e.read().decode()}")
        messages.pop()
        continue
    except urllib.error.URLError as e:
        print(f"\n連線失敗：{e.reason}")
        messages.pop()
        continue
    except TimeoutError:
        print("\n逾時：伺服器 60 秒沒有回應，可能模型卡住了，換個模型或稍後再試")
        messages.pop()
        continue
    print()
    messages.append({"role": "assistant", "content": reply})
