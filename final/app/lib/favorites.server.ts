import { formatItemRef } from "./items";
import type { ItemRef } from "./types";

/**
 * 篩選題目時用的條件:題目本身被收藏,或所屬題組被收藏。
 * 用在 FROM questions q 的查詢,需要綁兩次 userId。
 */
export const FAVORITE_CONDITION = `(
	q.id IN (SELECT question_id FROM favorites WHERE user_id = ? AND question_id IS NOT NULL)
	OR q.group_id IN (SELECT group_id FROM favorites WHERE user_id = ? AND group_id IS NOT NULL)
)`;

const column = (ref: ItemRef) => (ref.kind === "group" ? "group_id" : "question_id");

/** 收藏或取消收藏;重複設定同一個狀態不會出錯 */
export async function setFavorite(db: D1Database, userId: string, ref: ItemRef, favorite: boolean) {
	const col = column(ref);
	if (favorite) {
		await db
			.prepare(`INSERT OR IGNORE INTO favorites (user_id, ${col}) VALUES (?, ?)`)
			.bind(userId, ref.id)
			.run();
	} else {
		await db
			.prepare(`DELETE FROM favorites WHERE user_id = ? AND ${col} = ?`)
			.bind(userId, ref.id)
			.run();
	}
}

/** 項目是否存在且可以收藏:題組,或不屬於題組的題目(題組的子題要收藏整個題組) */
export async function isFavoritable(db: D1Database, ref: ItemRef) {
	const row = ref.kind === "group"
		? await db.prepare(`SELECT 1 AS ok FROM question_groups WHERE id = ?`).bind(ref.id).first()
		: await db.prepare(`SELECT 1 AS ok FROM questions WHERE id = ? AND group_id IS NULL`).bind(ref.id).first();
	return row !== null;
}

export async function isFavorite(db: D1Database, userId: string, ref: ItemRef) {
	const col = column(ref);
	const row = await db
		.prepare(`SELECT 1 AS ok FROM favorites WHERE user_id = ? AND ${col} = ?`)
		.bind(userId, ref.id)
		.first();
	return row !== null;
}

/** 指定項目中被收藏的那些,回傳 formatItemRef 的字串(q12、g3),給題目列表一次查一頁 */
export async function favoriteRefs(db: D1Database, userId: string, refs: ItemRef[]): Promise<Set<string>> {
	const questionIds = refs.filter((r) => r.kind === "question").map((r) => r.id);
	const groupIds = refs.filter((r) => r.kind === "group").map((r) => r.id);
	if (questionIds.length + groupIds.length === 0) return new Set();

	const placeholders = (ids: number[]) => (ids.length ? ids.map(() => "?").join(", ") : "NULL");
	const { results } = await db
		.prepare(
			`SELECT question_id AS questionId, group_id AS groupId FROM favorites
			 WHERE user_id = ? AND (question_id IN (${placeholders(questionIds)}) OR group_id IN (${placeholders(groupIds)}))`,
		)
		.bind(userId, ...questionIds, ...groupIds)
		.all<{ questionId: number | null; groupId: number | null }>();
	return new Set(
		results.map((r) =>
			formatItemRef(r.groupId !== null ? { kind: "group", id: r.groupId } : { kind: "question", id: r.questionId! }),
		),
	);
}

/** 這位使用者在這門課收藏了幾個項目(題組算一個) */
export async function countFavorites(db: D1Database, userId: string, courseId: number) {
	const row = await db
		.prepare(
			`SELECT COUNT(*) AS total
			 FROM favorites f
			 LEFT JOIN questions q ON q.id = f.question_id
			 LEFT JOIN question_groups g ON g.id = f.group_id
			 JOIN chapters ch ON ch.id = COALESCE(q.chapter_id, g.chapter_id)
			 WHERE f.user_id = ? AND ch.course_id = ?`,
		)
		.bind(userId, courseId)
		.first<{ total: number }>();
	return row?.total ?? 0;
}

/** 這位使用者在各課程收藏了幾個項目(題組算一個),key 是 course id;沒收藏的課程不會出現 */
export async function favoriteCountsByCourse(db: D1Database, userId: string): Promise<Map<number, number>> {
	const { results } = await db
		.prepare(
			`SELECT ch.course_id AS courseId, COUNT(*) AS total
			 FROM favorites f
			 LEFT JOIN questions q ON q.id = f.question_id
			 LEFT JOIN question_groups g ON g.id = f.group_id
			 JOIN chapters ch ON ch.id = COALESCE(q.chapter_id, g.chapter_id)
			 WHERE f.user_id = ?
			 GROUP BY ch.course_id`,
		)
		.bind(userId)
		.all<{ courseId: number; total: number }>();
	return new Map(results.map(({ courseId, total }) => [courseId, total]));
}
