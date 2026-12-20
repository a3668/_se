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

export type AttemptRow = {
	id: number;
	questionId: number;
	number: number;
	/** 題組內的小題順序;單獨的題目為 null */
	position: number | null;
	type: "choice" | "truefalse";
	chapterTitle: string;
	/** 題目內容,用來取得原題的選項標記 */
	content: string;
	selected: string;
	correct: string;
	isCorrect: boolean;
	createdAt: string;
};

import type { AttemptStats } from "./stats";

export type { AttemptStats };

/** 某位使用者在某門課的作答紀錄,由新到舊分頁 */
export async function listAttempts(
	db: D1Database,
	userId: string,
	courseId: number,
	{ limit, offset }: { limit: number; offset: number },
): Promise<{ attempts: AttemptRow[]; stats: AttemptStats }> {
	const where = `FROM attempts a
		JOIN questions q ON q.id = a.question_id
		JOIN chapters ch ON ch.id = q.chapter_id
		WHERE a.user_id = ? AND ch.course_id = ?`;

	const [rows, stats] = await Promise.all([
		db
			.prepare(
				`SELECT a.id, a.question_id AS questionId, q.number, q.position, q.type, ch.title AS chapterTitle,
				        q.content, a.selected, q.correct, a.is_correct AS isCorrect, a.created_at AS createdAt
				 ${where}
				 ORDER BY a.created_at DESC, a.id DESC
				 LIMIT ? OFFSET ?`,
			)
			.bind(userId, courseId, limit, offset)
			.all<Omit<AttemptRow, "isCorrect"> & { isCorrect: number }>(),
		db
			.prepare(`SELECT COUNT(*) AS total, COALESCE(SUM(a.is_correct), 0) AS correct ${where}`)
			.bind(userId, courseId)
			.first<AttemptStats>(),
	]);

	return {
		attempts: rows.results.map((row) => ({ ...row, isCorrect: row.isCorrect === 1 })),
		stats: stats ?? { total: 0, correct: 0 },
	};
}

/** 某位使用者在各門課的作答統計,key 是 course id;沒作答過的課程不會出現 */
export async function attemptStatsByCourse(
	db: D1Database,
	userId: string,
): Promise<Map<number, AttemptStats>> {
	const { results } = await db
		.prepare(
			`SELECT ch.course_id AS courseId, COUNT(*) AS total, COALESCE(SUM(a.is_correct), 0) AS correct
			 FROM attempts a
			 JOIN questions q ON q.id = a.question_id
			 JOIN chapters ch ON ch.id = q.chapter_id
			 WHERE a.user_id = ?
			 GROUP BY ch.course_id`,
		)
		.bind(userId)
		.all<AttemptStats & { courseId: number }>();
	return new Map(results.map(({ courseId, total, correct }) => [courseId, { total, correct }]));
}

/**
 * 指定題目各自「最近一次」作答是否答對,key 是 question id;沒作答過的題目不會出現。
 * 給題目列表顯示每題的作答狀態,一次只查一頁的題目。
 */
export async function latestResults(
	db: D1Database,
	userId: string,
	questionIds: number[],
): Promise<Map<number, boolean>> {
	if (questionIds.length === 0) return new Map();
	const placeholders = questionIds.map(() => "?").join(", ");
	const { results } = await db
		.prepare(
			`SELECT questionId, isCorrect FROM (
			   SELECT question_id AS questionId, is_correct AS isCorrect,
			          ROW_NUMBER() OVER (PARTITION BY question_id ORDER BY created_at DESC, id DESC) AS rn
			   FROM attempts
			   WHERE user_id = ? AND question_id IN (${placeholders})
			 )
			 WHERE rn = 1`,
		)
		.bind(userId, ...questionIds)
		.all<{ questionId: number; isCorrect: number }>();
	return new Map(results.map((r) => [r.questionId, r.isCorrect === 1]));
}
