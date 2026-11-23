import { useState } from "react";

import { answerKeys, isCorrect } from "../lib/grading";
import type { ChoiceOption } from "../lib/parse-choices";
import { Markdown } from "./markdown";

type QuizProps = {
	options: ChoiceOption[];
	/** 標準答案,例如 "B"、"ACD"、"T" */
	correct: string;
	explanation: string | null;
	/** 自訂正確答案的顯示方式;預設顯示選項標記,例如 "(A) (C)" */
	formatAnswer?: (keys: string[]) => string;
	/** 按下「送出答案」時呼叫,傳入選取的選項代號(用來記錄作答) */
	onSubmit?: (selected: string[]) => void;
	/** 顯示在結果區的額外訊息,例如作答紀錄是否已儲存 */
	status?: React.ReactNode;
};

export const TRUE_FALSE_OPTIONS: ChoiceOption[] = [
	{ key: "T", label: "○", text: "對" },
	{ key: "F", label: "✕", text: "錯" },
];

export function Quiz({ options, correct, explanation, formatAnswer, onSubmit, status }: QuizProps) {
	const correctKeys = answerKeys(correct);
	const multiple = correctKeys.size > 1;

	const [selected, setSelected] = useState<Set<string>>(new Set());
	const [submitted, setSubmitted] = useState(false);
	const right = submitted && isCorrect(selected, correct);

	function toggle(key: string) {
		if (submitted) return;
		setSelected((prev) => {
			if (!multiple) return new Set([key]);
			const next = new Set(prev);
			if (next.has(key)) next.delete(key);
			else next.add(key);
			return next;
		});
	}

	function submit() {
		setSubmitted(true);
		onSubmit?.([...selected]);
	}

	function reset() {
		setSelected(new Set());
		setSubmitted(false);
	}

	const answerText = formatAnswer
		? formatAnswer([...correctKeys])
		: options
				.filter((o) => correctKeys.has(o.key))
				.map((o) => o.label)
				.join(" ");

	return (
		<div>
			{multiple && (
				<p className="mb-2 text-sm font-medium text-amber-700 dark:text-amber-400">
					複選題:請選出所有正確的選項
				</p>
			)}

			<div role={multiple ? "group" : "radiogroup"} aria-label="選項" className="grid gap-2">
				{options.map((option) => {
					const checked = selected.has(option.key);
					const isAnswer = correctKeys.has(option.key);

					let style = "border-line bg-surface hover:border-accent-border";
					if (submitted && isAnswer) style = "border-emerald-400 bg-emerald-50 dark:border-emerald-600 dark:bg-emerald-950/40";
					else if (submitted && checked) style = "border-rose-400 bg-rose-50 dark:border-rose-600 dark:bg-rose-950/40";
					else if (checked) style = "border-primary bg-accent-soft ring-2 ring-accent-ring";

					return (
						<label
							key={option.key}
							className={`flex items-start gap-3 rounded-xl border p-4 transition ${style} ${submitted ? "cursor-default" : "cursor-pointer"}`}
						>
							<input
								type={multiple ? "checkbox" : "radio"}
								name="quiz-option"
								value={option.key}
								checked={checked}
								disabled={submitted}
								onChange={() => toggle(option.key)}
								className="mt-1 h-4 w-4 shrink-0 accent-primary"
							/>
							<span className="shrink-0 font-semibold text-fg-soft">{option.label}</span>
							<span className="min-w-0 flex-1 text-body">
								<Markdown>{option.text}</Markdown>
							</span>
							{submitted && isAnswer && (
								<span className="shrink-0 text-sm font-medium text-emerald-700 dark:text-emerald-400">正解</span>
							)}
						</label>
					);
				})}
			</div>

			{!submitted ? (
				<button
					type="button"
					disabled={selected.size === 0}
					onClick={submit}
					className="mt-4 rounded-lg bg-inverse px-5 py-2 text-sm font-medium text-on-inverse hover:bg-inverse-hover disabled:cursor-not-allowed disabled:bg-line-strong dark:disabled:text-muted"
				>
					送出答案
				</button>
			) : (
				<div
					role="status"
					className={`mt-4 rounded-xl border p-5 ${right ? "border-emerald-300 bg-emerald-50 dark:border-emerald-800 dark:bg-emerald-950/40" : "border-rose-300 bg-rose-50 dark:border-rose-800 dark:bg-rose-950/40"}`}
				>
					<p className={`text-lg font-bold ${right ? "text-emerald-800 dark:text-emerald-300" : "text-rose-800 dark:text-rose-300"}`}>
						{right ? "✓ 答對了!" : "✗ 答錯了"}
					</p>
					<p className="mt-1 text-fg-soft">正確答案:{answerText}</p>
					{explanation && (
						<div className="mt-3 border-t border-black/10 dark:border-white/10 pt-3 text-fg-soft">
							<Markdown>{explanation}</Markdown>
						</div>
					)}
					{status && <div className="mt-3 text-sm">{status}</div>}
					<button
						type="button"
						onClick={reset}
						className="mt-4 rounded-lg border border-line-strong bg-surface px-4 py-1.5 text-sm font-medium text-fg-soft hover:bg-subtle"
					>
						再作答一次
					</button>
				</div>
			)}
		</div>
	);
}
