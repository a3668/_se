import { QUESTION_TYPE_LABELS, type QuestionType } from "../lib/types";

const STYLES: Record<QuestionType, string> = {
	choice: "bg-indigo-50 text-indigo-700 ring-indigo-200 dark:bg-indigo-950/60 dark:text-indigo-300 dark:ring-indigo-800",
	truefalse: "bg-emerald-50 text-emerald-700 ring-emerald-200 dark:bg-emerald-950/60 dark:text-emerald-300 dark:ring-emerald-800",
	essay: "bg-amber-50 text-amber-800 ring-amber-200 dark:bg-amber-950/60 dark:text-amber-300 dark:ring-amber-800",
};

export function TypeBadge({ type }: { type: QuestionType }) {
	return (
		<span
			className={`inline-flex shrink-0 items-center rounded-full px-2.5 py-0.5 text-xs font-medium ring-1 ring-inset ${STYLES[type]}`}
		>
			{QUESTION_TYPE_LABELS[type]}
		</span>
	);
}
