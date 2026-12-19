import { data } from "react-router";

import { recordAttempt } from "./attempts.server";
import { answerKeys, isCorrect } from "./grading";
import { getQuiz } from "./quiz";
import type { Question } from "./types";

/**
 * 驗證並記錄一次作答。前端只送選了哪些選項(selected),對錯由伺服器重新判斷,避免偽造。
 * 題目頁與題組頁的 action 共用。
 */
export async function submitAttempt(db: D1Database, userId: string, question: Question, formData: FormData) {
	const quiz = getQuiz(question);
	if (!quiz) return data({ ok: false as const, error: "這題不能線上作答" }, { status: 400 });

	const selected = [...new Set(formData.getAll("selected").map(String))].sort();
	const validKeys = new Set(quiz.options.map((o) => o.key));
	const multiple = answerKeys(quiz.correct).size > 1;
	if (
		selected.length === 0 ||
		(!multiple && selected.length > 1) ||
		!selected.every((key) => validKeys.has(key))
	) {
		return data({ ok: false as const, error: "選項不正確" }, { status: 400 });
	}

	try {
		await recordAttempt(db, {
			userId,
			questionId: question.id,
			selected: selected.join(""),
			isCorrect: isCorrect(selected, quiz.correct),
		});
	} catch (error) {
		// 寫入失敗只影響紀錄,不要讓整頁變成錯誤畫面
		console.error("recordAttempt failed", error);
		return data({ ok: false as const, error: "伺服器暫時無法儲存" }, { status: 500 });
	}
	return data({ ok: true as const });
}
