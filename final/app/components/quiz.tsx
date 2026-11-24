import { useState } from "react";

import { answerKeys, isCorrect } from "../lib/grading";
import type { ChoiceOption } from "../lib/parse-choices";
import { buttonClass } from "../lib/ui";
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

/**
 * 答案卡式作答:選項是可以塗滿的格子(單選為圓、複選為方)。
 * 送出後每個選項分成四種狀態,只靠格子樣式區分:答對(綠底)、漏選的正解(綠虛線)、
 * 選錯(紅框)、無關選項(淡化)。
 */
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
				<p className="mb-3 text-sm font-medium text-fg">複選題：選出所有正確的選項</p>
			)}

			<div role={multiple ? "group" : "radiogroup"} aria-label="選項" className="grid gap-1">
				{options.map((option) => {
					const checked = selected.has(option.key);
					const status = optionStatus(submitted, checked, correctKeys.has(option.key));

					return (
						<label
							key={option.key}
							className={`flex items-start gap-4 rounded-[4px] px-3 py-3 ${submitted ? "cursor-default" : "cursor-pointer hover:bg-subtle"}`}
						>
							<input
								type={multiple ? "checkbox" : "radio"}
								name="quiz-option"
								value={option.key}
								checked={checked}
								disabled={submitted}
								onChange={() => toggle(option.key)}
								className="peer sr-only"
							/>
							<span
								aria-hidden="true"
								className={`mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center border-[1.5px] font-sans text-sm font-semibold peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-accent ${
									multiple ? "rounded-[3px]" : "rounded-full"
								} ${status === "idle" ? (checked ? IDLE_CHECKED_BOX : IDLE_BOX) : STATUS_BOX[status]}`}
							>
								{option.label.replace(/[()]/g, "")}
							</span>
							<span className={`min-w-0 flex-1 pt-0.5 ${status === "neutral" ? "text-muted" : "text-body"}`}>
								<Markdown>{option.text}</Markdown>
							</span>
						</label>
					);
				})}
			</div>

			{!submitted ? (
				<button
					type="button"
					disabled={selected.size === 0}
					onClick={submit}
					className={`mt-5 ${buttonClass("primary")}`}
				>
					送出答案
				</button>
			) : (
				<div role="status" className={`mt-6 border-t-2 pt-5 ${right ? "border-ok" : "border-pen"}`}>
					<p className={`font-serif text-2xl font-bold ${right ? "text-ok" : "text-pen"}`}>
						{right ? "✓ 答對了" : "✕ 答錯了"}
					</p>
					<p className="mt-1 text-fg-soft">正確答案：{answerText}</p>
					{explanation && (
						<div className="mt-5 text-fg-soft">
							<h2 className="mb-2 font-serif text-lg font-bold text-fg">詳解</h2>
							<Markdown>{explanation}</Markdown>
						</div>
					)}
					{status && <div className="mt-4 text-sm">{status}</div>}
					<button type="button" onClick={reset} className={`mt-5 ${buttonClass("secondary", "sm")}`}>
						重新作答
					</button>
				</div>
			)}
		</div>
	);
}

/**
 * idle:尚未送出;hit:選了且是正解;missed:正解但沒選;
 * wrong:選了但不是正解;neutral:不是正解也沒選
 */
type OptionStatus = "idle" | "hit" | "missed" | "wrong" | "neutral";

function optionStatus(submitted: boolean, checked: boolean, isAnswer: boolean): OptionStatus {
	if (!submitted) return "idle";
	if (isAnswer) return checked ? "hit" : "missed";
	return checked ? "wrong" : "neutral";
}

const IDLE_BOX = "border-line-strong bg-surface text-secondary";
const IDLE_CHECKED_BOX = "border-graphite bg-graphite text-surface";

const STATUS_BOX: Record<Exclude<OptionStatus, "idle">, string> = {
	hit: "border-ok bg-ok text-surface",
	missed: "border-dashed border-ok bg-surface text-ok",
	wrong: "border-pen bg-surface text-pen",
	neutral: "border-line bg-surface text-faint",
};
