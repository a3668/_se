type NewAttempt = {
	userId: string;
	questionId: number;
	/** 排序後的選項代號,例如 "AC" */
	selected: string;
	isCorrect: boolean;
};

export async function recordAttempt(db: D1Database, attempt: NewAttempt) {
	await db
		.prepare(
			`INSERT INTO attempts (user_id, question_id, selected, is_correct)
			 VALUES (?, ?, ?, ?)`,
		)
		.bind(attempt.userId, attempt.questionId, attempt.selected, attempt.isCorrect ? 1 : 0)
		.run();
}
