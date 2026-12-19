import { type ChoiceOption, parseChoices } from "./parse-choices";
import type { Question } from "./types";

export const TRUE_FALSE_OPTIONS: ChoiceOption[] = [
	{ key: "T", label: "○", text: "對" },
	{ key: "F", label: "✕", text: "錯" },
];

export type QuizData = {
	stem: string;
	options: ChoiceOption[];
	correct: string;
	formatAnswer?: (keys: string[]) => string;
};

/** 決定這題能否線上作答;問答題或缺少標準答案時回傳 null */
export function getQuiz(question: Pick<Question, "type" | "content" | "correct">): QuizData | null {
	if (!question.correct) return null;

	if (question.type === "truefalse") {
		return {
			stem: question.content,
			options: TRUE_FALSE_OPTIONS,
			correct: question.correct,
			formatAnswer: (keys: string[]) => (keys[0] === "T" ? "○ 對" : "✕ 錯"),
		};
	}

	if (question.type === "choice") {
		const { stem, options } = parseChoices(question.content);
		if (options.length < 2) return null;
		return { stem, options, correct: question.correct };
	}

	return null;
}
