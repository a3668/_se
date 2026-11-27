#!/usr/bin/env python3
# agent0.py - AI Agent with memory and tool feedback
# Run: python agent1.py

import subprocess
import os
import asyncio
import re
import shlex

from openai import AsyncOpenAI

# ─── Configuration ───

MODEL = "nvidia/nemotron-3.5-lightning-30b-a3b"

NVIDIA_BASE_URL = "https://integrate.api.nvidia.com/v1"
NVIDIA_API_KEY = os.environ["NVIDIA_API_KEY"]

MAX_TURNS = 5
ALLOWED_COMMANDS = {
    "ls", "pwd", "cat", "echo", "mkdir", "touch", "cp", "mv", "rm",
    "find", "head", "tail", "wc", "grep", "rg", "sed", "python", "python3"
}
BLOCKED_SHELL_PATTERN = re.compile(r'[|&;<>`$()]')

# ─── Memory ───

conversation_history = []
key_info = []

CHAT_ONLY_HINT_KEYWORDS = (
    "你好", "哈囉", "hello", "hi", "嗨", "謝謝", "再見", "早安", "晚安",
    "你是誰", "你叫什麼", "剛剛", "所以", "為什麼", "怎麼", "解釋", "意思"
)
TOOL_INTENT_KEYWORDS = (
    "檔案", "資料夾", "目錄", "路徑", "系統", "新增", "建立", "刪除", "修改",
    "查詢", "搜尋", "列出", "執行", "目前目錄", "在哪層", "pwd", "ls", "cat"
)

# ─── Ollama API ───

async def call_ollama(prompt: str, system: str = "") -> str:
    """Call NVIDIA API (OpenAI-compatible)"""
    messages = []

    if system:
        messages.append({
            "role": "system",
            "content": system
        })

    messages.append({
        "role": "user",
        "content": prompt
    })

    async with AsyncOpenAI(
        base_url=NVIDIA_BASE_URL,
        api_key=NVIDIA_API_KEY,
        timeout=120.0
    ) as client:
        completion = await client.chat.completions.create(
            model=MODEL,
            messages=messages,
            max_tokens=4096
        )

    return (completion.choices[0].message.content or "").strip()

# ─── Memory Management ───

def build_context():
    context_parts = []
    if key_info:
        items_xml = "\n".join(f"  <item>{k}</item>" for k in key_info)
        context_parts.append(f"<memory>\n{items_xml}\n</memory>")
    if conversation_history:
        filtered_history = [
            entry for entry in conversation_history[-MAX_TURNS*3:]
            if not entry.strip().startswith("<tool>")
        ]
        if filtered_history:
            context_parts.append("<history>\n" + "\n".join(filtered_history[-MAX_TURNS*2:]) + "\n</history>")
    return "\n\n".join(context_parts)

def update_memory(user_input, assistant_response, tool_result=None):
    conversation_history.append(f"  <user>{user_input}</user>")
    conversation_history.append(f"  <assistant>{assistant_response}</assistant>")
    if tool_result:
        conversation_history.append(f"  <tool>{tool_result[:500]}</tool>")
    
    while len(conversation_history) > MAX_TURNS * 4:
        conversation_history.pop(0)

async def extract_key_info(user_input, assistant_response):
    extract_prompt = f"""根據這段對話，有沒有需要長期記憶的關鍵資訊？
如果有，用以下格式輸出（最多 2 項）。如果沒有，輸出 <memory></memory>。

<memory>
  <item>要記憶的資訊 1</item>
  <item>要記憶的資訊 2</item>
</memory>

對話：
<user>{user_input}</user>
<assistant>{assistant_response}</assistant>"""
    
    try:
        result = await call_ollama(extract_prompt, "")
        matches = re.findall(r'<item>(.*?)</item>', result, re.DOTALL)
        for item in matches:
            item = item.strip()
            if item and item not in key_info:
                key_info.append(item)
    except:
        pass

# ─── Agent ───

SYSTEM_PROMPT = """你是 Jarvis，一個有用的 AI 助理。

重要規則：
1. 預設直接用自然語言回答，不要為了寒暄、解釋、推論、總結、回顧上一輪結果而執行 shell
2. 只有在真的需要查看目前系統資訊、檔案內容、目錄狀態，或需要新增/修改/刪除檔案時，才使用 shell
3. 當你需要執行 shell 命令時，必須只輸出單一條 <shell>...</shell>
4. <shell> 標籤內只能放單一條簡單命令，不要使用 &&、|、>;、<、$()、反引號
5. 任務完成時，必須先輸出自然語言總結，再輸出 <end/>；不能只輸出 <end/> 或空白

流程：
- 能直接回答就直接回答，不要輸出 <shell>
- 只有需要工具時，才輸出 <shell>...</shell>
- 執行完後我會顯示結果
- 如果還需要更多命令，繼續輸出單一條 <shell>
- 如果不需要更多命令，輸出「自然語言總結」再接 <end/>"""

def user_input_suggests_chat_only(user_input):
    lowered = user_input.lower()
    if any(keyword in user_input for keyword in CHAT_ONLY_HINT_KEYWORDS):
        if not any(keyword in user_input for keyword in TOOL_INTENT_KEYWORDS):
            return True
    return False

def build_user_prompt(user_input, context):
    mode_hint = (
        "這一題如果可以直接回答，就只用自然語言回答，不要輸出 <shell>。"
        if user_input_suggests_chat_only(user_input)
        else "先判斷是否真的需要 shell；若不需要，就直接用自然語言回答。"
    )
    if context:
        return f"{context}\n\n<instruction>{mode_hint}</instruction>\n\n<user>{user_input}</user>"
    return f"<instruction>{mode_hint}</instruction>\n\n<user>{user_input}</user>"

def sanitize_final_response(text):
    cleaned = re.sub(r'</?end\s*/?>', '', text, flags=re.IGNORECASE).strip()
    return cleaned

def fallback_tool_summary(tool_result, command_failed):
    if command_failed:
        return "操作已中止：命令失敗或被拒絕。"
    if not tool_result:
        return "操作完成。"
    lines = [line.strip() for line in tool_result.splitlines() if line.strip()]
    for line in reversed(lines):
        if line.startswith("$ "):
            return f"操作完成：已執行 {line[2:]}。"
        if line not in {"（無輸出）", "後續命令已停止：前一條命令失敗或被拒絕"}:
            return f"操作完成：{line}"
    return "操作完成。"

def has_invalid_shell_structure(response_text):
    shell_count = len(re.findall(r'<shell>.*?</shell>', response_text, re.DOTALL))
    if shell_count > 1:
        return True
    return bool(re.search(r'<shell>(?!.*?</shell>)', response_text, re.DOTALL))

def should_extract_memory(user_input, response, command_failed=False, tool_result=None, used_fallback=False):
    if command_failed or used_fallback or tool_result:
        return False
    if not response.strip():
        return False
    if user_input_suggests_chat_only(user_input) and len(response.strip()) <= 2:
        return False
    return True

def is_within_root(path, root):
    path = os.path.abspath(path)
    root = os.path.abspath(root)
    return os.path.commonpath([path, root]) == root

def resolve_path(token, current_dir):
    if os.path.isabs(token):
        return os.path.abspath(token)
    return os.path.abspath(os.path.join(current_dir, token))

def is_explicit_path_token(token):
    return token in {".", "..", "~"} or "/" in token or token.startswith("~")

def extract_candidate_paths(command, args, root_dir):
    if command == "cd":
        target = args[1] if len(args) > 1 else root_dir
        return [(target, 1 if len(args) > 1 else None)]

    if command in {"pwd", "echo"}:
        return []

    candidates = []
    positional = []

    for idx, token in enumerate(args[1:], start=1):
        if token.startswith("-"):
            continue
        positional.append((token, idx))

    if command in {"ls", "cat", "head", "tail", "wc", "find", "touch", "mkdir", "rm", "cp", "mv"}:
        return positional

    if command in {"grep", "rg"}:
        return positional[1:] if len(positional) > 1 else []

    if command == "sed":
        return positional[1:] if len(positional) > 1 else []

    if command in {"python", "python3"}:
        return positional[:1]

    return []

def normalize_approval_root(path):
    normalized = os.path.abspath(path)
    if os.path.isdir(normalized):
        return normalized
    return os.path.dirname(normalized)

def prune_approved_roots(approved_external_roots):
    approved_external_roots[:] = [
        path for path in approved_external_roots if os.path.isdir(path)
    ]

def ensure_valid_current_dir(current_dir, root_dir):
    if os.path.isdir(current_dir):
        return current_dir, None
    return root_dir, f"目前目錄已不存在，已切回工作區：{root_dir}"

def is_path_approved(path, approved_external_roots):
    path = os.path.abspath(path)
    for approved_root in approved_external_roots:
        try:
            if os.path.commonpath([path, approved_root]) == approved_root:
                return True
        except ValueError:
            continue
    return False

def request_path_approval(cmd, target_path):
    prompt = (
        f"命令 `{cmd}` 要存取工作區外路徑 `{target_path}`，"
        "是否允許？ [y/N/a]（a = 允許整個目錄） "
    )
    try:
        answer = input(prompt).strip().lower()
    except (EOFError, KeyboardInterrupt):
        print()
        return "no"
    if answer == "y":
        return "yes"
    if answer == "a":
        return "all"
    return "no"

def validate_and_prepare_command(cmd, root_dir, current_dir, approved_external_roots):
    cmd = cmd.strip()
    if not cmd:
        raise ValueError("空命令")
    if "\n" in cmd or BLOCKED_SHELL_PATTERN.search(cmd):
        raise ValueError("只允許單一條簡單命令，不能使用 shell 串接或重導向語法")

    args = shlex.split(cmd)
    if not args:
        raise ValueError("空命令")

    command = args[0]
    if command == "cd":
        target = args[1] if len(args) > 1 else root_dir
        target_path = resolve_path(target, current_dir)
        if not os.path.isdir(target_path):
            raise ValueError(f"目錄不存在：{target_path}")
        approval_required = not is_within_root(target_path, root_dir)
        if approval_required and is_path_approved(target_path, approved_external_roots):
            approval_required = False
        return {
            "type": "cd",
            "target_dir": target_path,
            "approval_required": approval_required,
            "approval_paths": [target_path] if approval_required else []
        }

    if command not in ALLOWED_COMMANDS:
        raise ValueError(f"不允許的命令：{command}")

    approval_paths = []
    current_dir_outside_root = not is_within_root(current_dir, root_dir)

    for token, _ in extract_candidate_paths(command, args, root_dir):
        expanded_token = os.path.expanduser(token)
        candidate = resolve_path(expanded_token, current_dir)
        if is_within_root(candidate, root_dir):
            continue
        if is_path_approved(candidate, approved_external_roots):
            continue
        if current_dir_outside_root and not is_explicit_path_token(token):
            continue
        if candidate not in approval_paths:
            approval_paths.append(candidate)

    return {
        "type": "exec",
        "args": args,
        "approval_required": bool(approval_paths),
        "approval_paths": approval_paths
    }

def execute_shell_commands(shell_commands, root_dir, current_dir, approved_external_roots):
    all_outputs = []
    command_failed = False

    for cmd in shell_commands:
        cmd = cmd.strip()
        try:
            prune_approved_roots(approved_external_roots)
            current_dir, current_dir_notice = ensure_valid_current_dir(current_dir, root_dir)
            if current_dir_notice:
                print(f"\n[current_dir] {current_dir_notice}\n")
                all_outputs.append(f"[current_dir] {current_dir_notice}")

            prepared = validate_and_prepare_command(
                cmd, root_dir, current_dir, approved_external_roots
            )
            if prepared.get("approval_required"):
                approved = True
                for target_path in prepared.get("approval_paths", []):
                    approval_result = request_path_approval(cmd, target_path)
                    if approval_result == "all":
                        approval_root = normalize_approval_root(target_path)
                        if approval_root and approval_root not in approved_external_roots:
                            approved_external_roots.append(approval_root)
                    elif approval_result != "yes":
                        approved = False
                        output = f"使用者拒絕授權工作區外路徑：{target_path}"
                        print(f"\n=== 執行命令 ===\n{cmd}\n\n結果：{output}\n")
                        all_outputs.append(f"$ {cmd}\n{output}")
                        command_failed = True
                        break
                if not approved:
                    if command_failed:
                        all_outputs.append("後續命令已停止：前一條命令失敗或被拒絕")
                    break
            if prepared["type"] == "cd":
                current_dir = prepared["target_dir"]
                output = f"已切換目錄到：{current_dir}"
            else:
                result = subprocess.run(
                    prepared["args"],
                    shell=False,
                    capture_output=True,
                    text=True,
                    timeout=30,
                    cwd=current_dir
                )
                output = result.stdout + result.stderr
                if result.returncode != 0:
                    command_failed = True
            print(f"\n=== 執行命令 ===\n{cmd}\n\n結果：{output if output else '（無輸出）'}\n")
            all_outputs.append(f"$ {cmd}\n{output if output else '（無輸出）'}")
        except Exception as e:
            print(f"錯誤：{e}")
            all_outputs.append(f"$ {cmd}\n錯誤：{e}")
            command_failed = True

        if command_failed:
            all_outputs.append("後續命令已停止：前一條命令失敗或被拒絕")
            break

    return current_dir, all_outputs, command_failed

def main():
    root_dir = os.path.abspath(os.getcwd())
    current_dir = root_dir
    approved_external_roots = []
    
    print(f"Agent0 - {MODEL}（含記憶功能）")
    print(f"工作區：{root_dir}")
    print("指令：/quit、/memory（顯示關鍵資訊）\n")
    
    while True:
        try:
            user_input = input("你：").strip()
        except (EOFError, KeyboardInterrupt):
            print("\n再見！")
            break
        
        if not user_input:
            continue
        if user_input.lower() in ["/quit", "/exit", "/q"]:
            print("再見！")
            break
        if user_input.lower() == "/memory":
            print(f"關鍵資訊：{key_info}")
            continue

        direct_shell_matches = re.findall(r'<shell>(.+?)</shell>', user_input, re.DOTALL)
        if direct_shell_matches:
            current_dir, all_outputs, command_failed = execute_shell_commands(
                direct_shell_matches, root_dir, current_dir, approved_external_roots
            )
            tool_result = "\n".join(all_outputs)
            response = "操作已中止：命令失敗或被拒絕。" if command_failed else "操作完成。"
            print(f"\n🤖 {response}\n")
            update_memory(user_input, response, tool_result)
            if should_extract_memory(user_input, response, command_failed, tool_result):
                asyncio.run(extract_key_info(user_input, response))
            continue
        
        context = build_context()
        full_prompt = build_user_prompt(user_input, context)
        
        response = asyncio.run(call_ollama(full_prompt, SYSTEM_PROMPT))
        
        tool_result = None
        current_response = response
        command_failed = False
        used_fallback = False
        
        while True:
            if has_invalid_shell_structure(current_response):
                print("[debug] 模型輸出非法 shell 結構，改用自然語言錯誤回覆。")
                response = "我剛剛產生了不合法的命令格式，請你再描述一次需求。"
                break
            shell_matches = re.findall(r'<shell>(.+?)</shell>', current_response, re.DOTALL)
            if shell_matches:
                if len(shell_matches) > 1:
                    print("[debug] 模型一次輸出多條 shell，已拒絕執行。")
                    response = "我一次產生了多條命令，格式不符合限制，請你再描述一次需求。"
                    break
                current_dir, all_outputs, command_failed = execute_shell_commands(
                    shell_matches, root_dir, current_dir, approved_external_roots
                )
                tool_result = (tool_result or "") + "\n" + "\n".join(all_outputs)
                if command_failed:
                    response = "操作已中止：命令失敗或被拒絕。"
                    break
                
                follow_up_prompt = f"""<context>{context}</context>

<user>{user_input}</user>
<assistant>{current_response}</assistant>
<output>
{chr(10).join(all_outputs)}
</output>

如果上一條命令失敗或被拒絕，不要假設後續命令已執行。
如果還需要工具，才輸出新的單一條 <shell> 命令。
如果任務已完成，必須輸出自然語言總結，再接 <end/>。不要只輸出 <end/>："""
                current_response = asyncio.run(call_ollama(follow_up_prompt, SYSTEM_PROMPT))
                continue

            if "<end/>" in current_response:
                response = sanitize_final_response(current_response)
                break

            response = current_response.strip()
            break

        response = sanitize_final_response(response)
        if not response:
            print("[debug] 模型未提供有效自然語言回覆，使用 fallback。")
            response = fallback_tool_summary(tool_result, command_failed)
            used_fallback = True
        
        print(f"\n🤖 {response}\n")
        
        update_memory(user_input, response, tool_result)
        if should_extract_memory(user_input, response, command_failed, tool_result, used_fallback):
            asyncio.run(extract_key_info(user_input, response))

if __name__ == "__main__":
    main()