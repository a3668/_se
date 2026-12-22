import { useEffect, useId, useRef, useState } from "react";

import { formatKeys } from "../lib/answer-format";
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

/**
 * 答案卡式作答:選項是可以塗滿的格子(單選為圓、複選為方)。
 * 送出後每個選項分成四種狀態,除了紅綠之外還靠線型區分(規範 8.2):
 * 答對(綠色實心)、漏選的正解(綠色虛線)、選錯(紅色空心實線)、無關選項(淡化)。
 */
export function Quiz({ options, correct, explanation, formatAnswer, onSubmit, status }: QuizProps) {
	const correctKeys = answerKeys(correct);
	const multiple = correctKeys.size > 1;

	const [selected, setSelected] = useState<Set<string>>(new Set());
	const [submitted, setSubmitted] = useState(false);
	// 題組頁同時有多個 Quiz,各自一組 name,方向鍵才不會跨到別的小題
	const name = useId();
	const optionsRef = useRef<HTMLDivElement>(null);
	const resultRef = useRef<HTMLParagraphElement>(null);
	const interacted = useRef(false);
	const right = submitted && isCorrect(selected, correct);

	// 送出、重新作答的按鈕按下後會消失,把焦點接到批改結果或第一個選項,鍵盤操作才不會中斷
	useEffect(() => {
		if (!interacted.current) return;
		if (submitted) resultRef.current?.focus();
		else optionsRef.current?.querySelector("input")?.focus();
	}, [submitted]);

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
		interacted.current = true;
		setSubmitted(true);
		onSubmit?.([...selected]);
	}

	function reset() {
		setSelected(new Set());
		setSubmitted(false);
	}

	const answerText = formatAnswer ? formatAnswer([...correctKeys]) : formatKeys(options, correctKeys);

	return (
		<div>
			{multiple && (
				<p className="mb-3 text-sm font-medium text-fg">複選題：選出所有正確的選項</p>
			)}

			<div ref={optionsRef} role={multiple ? "group" : "radiogroup"} aria-label="選項" className="grid gap-1">
				{options.map((option) => {
					const checked = selected.has(option.key);
					const status = optionStatus(submitted, checked, correctKeys.has(option.key));

					return (
						<label
							key={option.key}
							className={`flex items-start gap-4 rounded-control px-3 py-3 transition-colors duration-150 motion-reduce:transition-none ${submitted ? "cursor-default" : "cursor-pointer hover:bg-subtle"}`}
						>
							<input
								type={multiple ? "checkbox" : "radio"}
								name={name}
								value={option.key}
								checked={checked}
								disabled={submitted}
								onChange={() => toggle(option.key)}
								className="peer sr-only"
							/>
							<span
								aria-hidden="true"
								className={`mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center border-[1.5px] font-sans text-sm font-semibold peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-accent ${
									multiple ? BOX_SHAPE.multiple : BOX_SHAPE.single
								} ${status === "idle" ? (checked ? IDLE_CHECKED_BOX : IDLE_BOX) : STATUS_BOX[status]}`}
							>
								{option.label.replace(/[()]/g, "")}
							</span>
							<span className={`min-w-0 flex-1 pt-0.5 ${status === "neutral" ? "text-muted" : "text-body"}`}>
								<Markdown>{option.text}</Markdown>
								{/* 格子是 aria-hidden,批改結果另外用文字告訴螢幕閱讀器 */}
								{status !== "idle" && <span className="sr-only">{STATUS_LABEL[status]}</span>}
							</span>
						</label>
					);
				})}
			</div>

			{submitted && !right && <StatusLegend multiple={multiple} />}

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
				<div className={`mt-6 border-t-2 pt-5 ${right ? "border-ok" : "border-pen"}`}>
					<p ref={resultRef} tabIndex={-1} className={`font-serif text-2xl font-bold ${right ? "text-ok" : "text-pen"}`}>
						{right ? "✓ 答對了" : "✕ 答錯了"}
					</p>
					<p className="mt-1 text-fg-soft">正確答案：{answerText}</p>
					{explanation && (
						<div className="mt-5 text-fg-soft">
							<h2 className="mb-2 font-serif text-lg font-bold text-fg">詳解</h2>
							<Markdown>{explanation}</Markdown>
						</div>
					)}
					<div role="status" className="mt-4 text-sm">{status}</div>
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

/** 單選是圓格、複選是方格 */
const BOX_SHAPE = { single: "rounded-full", multiple: "rounded-inner" } as const;

const IDLE_BOX = "border-control bg-surface text-secondary";
const IDLE_CHECKED_BOX = "border-graphite bg-graphite text-surface";

const STATUS_BOX: Record<Exclude<OptionStatus, "idle">, string> = {
	hit: "border-ok bg-ok text-surface",
	missed: "border-dashed border-ok bg-surface text-ok",
	wrong: "border-pen bg-surface text-pen",
	neutral: "border-line bg-surface text-faint",
};

const STATUS_LABEL: Record<Exclude<OptionStatus, "idle">, string> = {
	hit: "（正解，已選）",
	missed: "（正解，漏選）",
	wrong: "（錯誤選項，已選）",
	neutral: "（錯誤選項，未選）",
};

/** 答錯時說明三種線型代表什麼;只是視覺圖例,螢幕閱讀器已有每個選項的文字 */
function StatusLegend({ multiple }: { multiple: boolean }) {
	const shape = multiple ? BOX_SHAPE.multiple : BOX_SHAPE.single;
	const items = [
		{ box: STATUS_BOX.hit, text: "實心：答對" },
		{ box: STATUS_BOX.missed, text: "虛線：漏選的正解" },
		{ box: STATUS_BOX.wrong, text: "空心：選錯" },
	];
	return (
		<ul aria-hidden="true" className="mt-3 flex flex-wrap gap-x-5 gap-y-2 px-3 text-xs text-secondary">
			{items.map((item) => (
				<li key={item.text} className="flex items-center gap-1.5">
					<span className={`inline-block h-3.5 w-3.5 border-[1.5px] ${shape} ${item.box}`} />
					{item.text}
				</li>
			))}
		</ul>
	);
}
