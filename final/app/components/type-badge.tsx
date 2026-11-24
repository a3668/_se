import { QUESTION_TYPE_LABELS, type QuestionType } from "../lib/types";

/** 題型標記:像試卷上的大題標示,靠文字區分而不是顏色 */
export function TypeBadge({ type }: { type: QuestionType }) {
	return (
		<span className="inline-flex shrink-0 items-center rounded-[2px] border border-line-strong px-1.5 font-sans text-xs text-secondary">
			{QUESTION_TYPE_LABELS[type]}
		</span>
	);
}
