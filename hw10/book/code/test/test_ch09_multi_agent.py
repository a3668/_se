"""第 9 章：Planner → Executor → Evaluator →（Reviser）的分工流程。

假模型依照 system prompt 判斷自己現在扮演哪個角色，照各角色的劇本回覆。
"""

import unittest
from unittest import mock

import helpers  # noqa: F401  先設定 sys.path 與假 API key，才能 import 範例
import ch09_multi_agent as ch09
from helpers import calls, fake_llm, run_main, temp_workdir, text


def role_of(messages):
    system = messages[0]["content"]
    for role in ("Planner", "Executor", "Evaluator"):
        if system.startswith(f"你是 {role}"):
            return role
    raise AssertionError(f"認不出角色：{system[:20]}")


class Director:
    """每個角色各有一份劇本，依序消耗；也記下每次呼叫是哪個角色、帶了哪些工具。"""

    def __init__(self, **scripts):
        self.scripts = {role: list(replies) for role, replies in scripts.items()}
        self.log = []

    def __call__(self, messages, tools):
        role = role_of(messages)
        self.log.append((role, [t["function"]["name"] for t in tools or []]))
        if not self.scripts.get(role):
            raise AssertionError(f"{role} 的劇本用完了")
        return self.scripts[role].pop(0)


def verdict(status, reason):
    return calls(("submit_verdict", {"status": status, "reason": reason}))


class EvaluateTest(unittest.TestCase):
    def test_提交的結論會被採用(self):
        director = Director(Evaluator=[verdict("pass", "檔案存在"), text("檢查完畢")])
        with fake_llm(director), mock.patch("builtins.print"):
            result = ch09.evaluate("建 a.txt", "a.txt 存在", "建好了")
        self.assertEqual(result, {"status": "pass", "reason": "檔案存在"})

    def test_沒提交結論就算不通過(self):
        director = Director(Evaluator=[text("看起來不錯")])
        with fake_llm(director), mock.patch("builtins.print"):
            self.assertEqual(ch09.evaluate("t", "", "r")["status"], "fail")

    def test_不認得的_status_算不通過(self):
        director = Director(Evaluator=[verdict("looks good", "?"), text("完")])
        with fake_llm(director), mock.patch("builtins.print"):
            self.assertEqual(ch09.evaluate("t", "", "r")["status"], "fail")

    def test_Evaluator_不能執行會改東西的指令(self):
        director = Director(Evaluator=[calls(("run_shell", {"command": "touch hacked"})),
                                       verdict("pass", "ok"), text("完")])
        with temp_workdir(), fake_llm(director) as fake, mock.patch("builtins.print"), \
                mock.patch.object(ch09, "guarded_execute") as guard:
            ch09.evaluate("t", "", "r")
        guard.assert_not_called()
        self.assertIn("只能執行唯讀", fake.calls[1]["messages"][-1]["content"])

    def test_Evaluator_拿到的工具有_submit_verdict(self):
        director = Director(Evaluator=[verdict("pass", "ok"), text("完")])
        with fake_llm(director), mock.patch("builtins.print"):
            ch09.evaluate("t", "", "r")
        self.assertIn("submit_verdict", director.log[0][1])

    def test_參數壞掉也不會崩潰(self):
        director = Director(Evaluator=[calls(("submit_verdict", "null")), verdict("pass", "ok"), text("完")])
        with fake_llm(director), mock.patch("builtins.print"):
            self.assertEqual(ch09.evaluate("t", "", "r")["status"], "pass")


class RunExecutorTest(unittest.TestCase):
    def test_一次通過就不修正(self):
        director = Director(Executor=[text("建好了")], Evaluator=[verdict("pass", "ok"), text("完")])
        with fake_llm(director), mock.patch("builtins.print"):
            result = ch09.run_executor("建 a.txt", "a.txt 存在")
        self.assertIn("檢查：pass", result)
        self.assertEqual([r for r, _ in director.log], ["Executor", "Evaluator", "Evaluator"])

    def test_不通過就交給_Reviser_並附上原因(self):
        director = Director(
            Executor=[text("建好了"), text("修好了")],
            Evaluator=[verdict("fail", "檔名打錯"), text("完"), verdict("pass", "ok"), text("完")],
        )
        with fake_llm(director) as fake, mock.patch("builtins.print"):
            result = ch09.run_executor("建 a.txt")
        self.assertIn("結果：修好了", result)
        reviser_prompt = next(c["messages"][1]["content"] for c in fake.calls
                              if role_of(c["messages"]) == "Executor" and "檢查沒通過" in c["messages"][1]["content"])
        self.assertIn("檔名打錯", reviser_prompt)

    def test_一直不通過最多修正_MAX_REVISE_次(self):
        executor = [text("做了")] * (ch09.MAX_REVISE + 1)
        evaluator = [verdict("fail", "還是錯"), text("完")] * (ch09.MAX_REVISE + 1)
        director = Director(Executor=executor, Evaluator=evaluator)
        with fake_llm(director), mock.patch("builtins.print"):
            result = ch09.run_executor("t")
        self.assertIn("檢查：fail", result)
        self.assertEqual(sum(1 for r, _ in director.log if r == "Executor"), ch09.MAX_REVISE + 1)


class Ch09MainTest(unittest.TestCase):
    def test_Planner_只拿到_run_executor_而且看不到下層對話(self):
        director = Director(
            Planner=[calls(("run_executor", {"task": "建 a.txt", "verification": "a.txt 存在"})), text("完成了")],
            Executor=[text("建好了")],
            Evaluator=[verdict("pass", "ok"), text("完")],
        )
        with temp_workdir(), fake_llm(director) as fake:
            out, _ = run_main("ch09_multi_agent.py", ["建一個 a.txt", "exit"])

        self.assertIn("/exit", out.splitlines()[0])
        self.assertEqual(director.log[0], ("Planner", ["run_executor"]))
        planner_last = [c for c in fake.calls if role_of(c["messages"]) == "Planner"][-1]["messages"]
        self.assertEqual([m["role"] for m in planner_last], ["system", "user", "assistant", "tool"])
        self.assertIn("檢查：pass", planner_last[-1]["content"])
        self.assertIn("Planner：完成了", out)

    def test_Planner_呼叫不存在的工具(self):
        self.assertIn("沒有 run_shell", ch09.planner_execute("run_shell", {}))

    def test_按_Ctrl_D_正常離開不噴錯(self):
        with temp_workdir(), fake_llm([]):
            run_main("ch09_multi_agent.py", [])


if __name__ == "__main__":
    unittest.main()
