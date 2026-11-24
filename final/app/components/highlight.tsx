import { excerpt } from "../lib/excerpt";

/** 搜尋結果的純文字摘要,命中的關鍵字以 <mark> 標示 */
export function Highlight({ text, terms }: { text: string; terms: string[] }) {
	return (
		<p className="max-w-[40em] font-serif leading-[1.85] text-fg-soft">
			{excerpt(text, terms).map((segment, i) =>
				segment.hit ? (
					<mark key={i} className="bg-yellow-200/80 px-0.5 text-fg dark:bg-yellow-300/25">
						{segment.text}
					</mark>
				) : (
					<span key={i}>{segment.text}</span>
				),
			)}
		</p>
	);
}
