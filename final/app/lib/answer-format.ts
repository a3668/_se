import { answerKeys } from "./grading";
import type { ChoiceOption } from "./parse-choices";
import { getQuiz } from "./quiz";
import type { Question } from "./types";

/** 用原題的選項標記顯示選項代號,保留題目原本的大小寫,例如 "(a) (c)" */
export function formatKeys(options: ChoiceOption[], keys: Iterable<string>): string {
	const labels = new Map(options.map((o) => [o.key, o.label]));
	return [...keys].map((k) => labels.get(k) ?? `(${k})`).join(" ");
}

/** 把存下來的選項代號(如 "AC"、"T")轉成顯示文字:是非題為「○ 對 / ✕ 錯」,選擇題為原題標記 */
export function formatAnswer(question: Pick<Question, "type" | "content" | "correct">, keys: string): string {
	const list = [...answerKeys(keys)];
	const quiz = getQuiz(question);
	if (quiz?.formatAnswer) return quiz.formatAnswer(list);
	return formatKeys(quiz?.options ?? [], list);
}
