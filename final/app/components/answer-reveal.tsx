import { buttonClass } from "../lib/ui";
import { Markdown } from "./markdown";

/**
 * 問答題:展開後顯示參考答案,用正解的綠色標示。
 * onReveal 在第一次展開時呼叫(題組用來解鎖下一小題)。
 */
export function AnswerReveal({ answer, onReveal }: { answer: string | null; onReveal?: () => void }) {
	return (
		<details
			className="group"
			onToggle={(event) => {
				if (event.currentTarget.open) onReveal?.();
			}}
		>
			<summary className={`cursor-pointer select-none list-none [&::-webkit-details-marker]:hidden ${buttonClass("secondary")}`}>
				<span className="group-open:hidden">查看參考答案</span>
				<span className="hidden group-open:inline">收起參考答案</span>
			</summary>
			<div className="mt-5 border-t-2 border-ok pt-5 text-fg-soft">
				<h2 className="mb-2 font-serif text-lg font-bold text-fg">參考答案</h2>
				{answer ? <Markdown>{answer}</Markdown> : <p className="text-muted">答案尚未提供。</p>}
			</div>
		</details>
	);
}
