"""第 8 章：同一段對話，不同廠商的 API 格式。

這支程式不連網，只做「格式轉換」：
  內部統一格式 → OpenAI 格式 / Anthropic 格式（送出前）
  OpenAI 回應 / Anthropic 回應 → 內部統一格式（收到後，也就是 normalizer）
執行：python ch08_providers.py
"""

import json

# ─── 內部統一格式（仿 mid3 的 ChatMessage / NormalizedResponse） ───
# message: {role, content, tool_calls?: [{id, name, arguments(dict)}], tool_call_id?}

conversation = [
    {"role": "system", "content": "你是助理。"},
    {"role": "user", "content": "列出目前目錄"},
    {"role": "assistant", "content": None,
     "tool_calls": [{"id": "call_1", "name": "list_files", "arguments": {"path": "."}}]},
    {"role": "tool", "tool_call_id": "call_1", "content": "a.py\nb.py"},
]
tools = [{"name": "list_files", "description": "列出資料夾",
          "schema": {"type": "object", "properties": {"path": {"type": "string"}}, "required": ["path"]}}]


# ─── 送出前：內部 → 各家 ───

def to_openai(messages, tools):
    out = []
    for m in messages:
        msg = {"role": m["role"], "content": m["content"]}
        if m.get("tool_calls"):
            msg["tool_calls"] = [{
                "id": c["id"], "type": "function",
                "function": {"name": c["name"], "arguments": json.dumps(c["arguments"])},  # 字串！
            } for c in m["tool_calls"]]
        if m["role"] == "tool":
            msg["tool_call_id"] = m["tool_call_id"]
        out.append(msg)
    return {
        "messages": out,
        "tools": [{"type": "function", "function": {
            "name": t["name"], "description": t["description"], "parameters": t["schema"]}} for t in tools],
    }


def to_anthropic(messages, tools):
    system = "\n".join(m["content"] for m in messages if m["role"] == "system")  # system 不在 messages 裡
    out = []
    for m in messages:
        if m["role"] == "system":
            continue
        if m["role"] == "tool":
            # 沒有 role=tool：工具結果是「user 訊息裡的 tool_result 區塊」
            block = {"type": "tool_result", "tool_use_id": m["tool_call_id"], "content": m["content"]}
            prev = out[-1] if out else None
            if prev and prev["role"] == "user" and prev["content"][-1]["type"] == "tool_result":
                prev["content"].append(block)  # 一次多個工具：結果要放在同一則 user 訊息裡
            else:
                out.append({"role": "user", "content": [block]})
            continue
        blocks = []
        if m["content"]:
            blocks.append({"type": "text", "text": m["content"]})
        for c in m.get("tool_calls") or []:
            blocks.append({"type": "tool_use", "id": c["id"], "name": c["name"], "input": c["arguments"]})  # 物件
        out.append({"role": m["role"], "content": blocks})
    return {
        "system": system,
        "messages": out,
        "tools": [{"name": t["name"], "description": t["description"], "input_schema": t["schema"]} for t in tools],
        "max_tokens": 4096,  # Anthropic 必填
    }


# ─── 收到後：各家 → 內部（normalizer） ───

# 結束原因也要統一，不然 agent 還是得知道對面是哪一家
FINISH_REASONS = {
    "stop": "stop", "end_turn": "stop", "stop_sequence": "stop",  # 正常講完
    "length": "length", "max_tokens": "length",                   # 被長度上限截斷
}


def unify_finish(reason):
    return FINISH_REASONS.get(reason, reason)  # 不認得的（例如 content_filter）原樣保留

def normalize_openai(resp):
    msg = resp["choices"][0]["message"]
    calls = [{"id": c["id"], "name": c["function"]["name"],
              "arguments": json.loads(c["function"]["arguments"] or "{}")}
             for c in msg.get("tool_calls") or []]
    return {"content": msg.get("content"), "tool_calls": calls,
            "finish": "tool_calls" if calls else unify_finish(resp["choices"][0].get("finish_reason"))}


def normalize_anthropic(resp):
    text = "".join(b["text"] for b in resp["content"] if b["type"] == "text") or None
    calls = [{"id": b["id"], "name": b["name"], "arguments": b["input"]}
             for b in resp["content"] if b["type"] == "tool_use"]
    return {"content": text, "tool_calls": calls,
            "finish": "tool_calls" if calls else unify_finish(resp.get("stop_reason"))}


openai_response = {
    "choices": [{"finish_reason": "tool_calls", "message": {
        "role": "assistant", "content": None,
        "tool_calls": [{"id": "call_9", "type": "function",
                        "function": {"name": "read_file", "arguments": "{\"path\": \"a.py\"}"}}]}}],
}
anthropic_response = {
    "stop_reason": "tool_use",
    "content": [
        {"type": "text", "text": "我來讀讀看。"},
        {"type": "tool_use", "id": "toolu_9", "name": "read_file", "input": {"path": "a.py"}},
    ],
}


def show(title, obj):
    print(f"\n===== {title} =====")
    print(json.dumps(obj, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    show("送給 OpenAI 相容 API（NVIDIA、Ollama、Azure…）", to_openai(conversation, tools))
    show("送給 Anthropic Messages API", to_anthropic(conversation, tools))
    show("OpenAI 回應 → 內部格式", normalize_openai(openai_response))
    show("Anthropic 回應 → 內部格式", normalize_anthropic(anthropic_response))
    print("\n兩家回應經過 normalizer 後長得一樣 → agent loop 完全不用知道對面是誰。")
