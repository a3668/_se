import { FAVORITE_CONDITION } from "./favorites.server";
import { PAGE_SIZE } from "./pagination";
import { parseSearch } from "./search";
import type {
	ChapterSummary,
	Course,
	CourseSummary,
	ItemLink,
	ItemRef,
	ListItem,
	Question,
	QuestionFilters,
	QuestionGroup,
} from "./types";

const QUESTION_COLUMNS = `
	q.id,
	q.chapter_id AS chapterId,
	ch.title     AS chapterTitle,
	q.number,
	q.type,
	q.content,
	q.answer,
	q.correct,
	q.group_id   AS groupId,
	q.position`;

/** 題目在章節內的順序;章節之間依 chapters.sort_order。題組內依 position */
const QUESTION_ORDER = `ch.sort_order, ch.id, q.number, q.position, q.id`;

/**
 * 列表與隨機抽題的單位:單獨的題目或整個題組。
 * kind 為 'q' / 'g',itemId 為題目 id 或題組 id,用來 GROUP BY。
 */
const ITEM_KIND = `CASE WHEN q.group_id IS NULL THEN 'q' ELSE 'g' END`;
const ITEM_ID = `COALESCE(q.group_id, q.id)`;

type ItemRow = { kind: "q" | "g"; itemId: number };

function toItemRef(row: ItemRow): ItemRef {
	return { kind: row.kind === "g" ? "group" : "question", id: row.itemId };
}

export async function listCourses(db: D1Database) {
	const result = await db
		.prepare(
			`SELECT c.id, c.slug, c.name, c.description,
			        COUNT(DISTINCT ch.id) AS chapters,
			        COUNT(q.id)           AS questions
			 FROM courses c
			 LEFT JOIN chapters ch ON ch.course_id = c.id
			 LEFT JOIN questions q ON q.chapter_id = ch.id
			 GROUP BY c.id
			 ORDER BY c.sort_order, c.id`,
		)
		.all<CourseSummary>();
	return result.results;
}

export async function getCourse(db: D1Database, slug: string) {
	return db
		.prepare(`SELECT id, slug, name, description FROM courses WHERE slug = ?`)
		.bind(slug)
		.first<Course>();
}

export async function listChapters(db: D1Database, courseId: number) {
	const result = await db
		.prepare(
			`SELECT ch.id, ch.title,
			        COUNT(q.id)        AS total,
			        COUNT(q.correct)   AS quizzable,
			        COUNT(q.answer)    AS withAnswer
			 FROM chapters ch
			 LEFT JOIN questions q ON q.chapter_id = ch.id
			 WHERE ch.course_id = ?
			 GROUP BY ch.id
			 ORDER BY ch.sort_order, ch.id`,
		)
		.bind(courseId)
		.all<ChapterSummary>();
	return result.results;
}

/**
 * 依章節、題型、關鍵字篩選並分頁。題組算一個項目:任一子題符合條件、或題幹命中關鍵字,
 * 就列出整個題組(含全部子題)。回傳該頁項目與符合條件的項目總數。
 * wrongBy 給 userId 時只列這位使用者錯過的題目(錯題本),題組有任一小題錯過就算;
 * favoriteBy 給 userId 時只列這位使用者收藏的項目。
 */
export async function searchItems(
	db: D1Database,
	courseId: number,
	filters: QuestionFilters,
	{ wrongBy, favoriteBy }: { wrongBy?: string; favoriteBy?: string } = {},
) {
	const where = ["ch.course_id = ?"];
	const params: (string | number)[] = [courseId];

	if (filters.chapterId) {
		where.push("q.chapter_id = ?");
		params.push(filters.chapterId);
	}
	if (filters.type) {
		where.push("q.type = ?");
		params.push(filters.type);
	}
	if (wrongBy) {
		where.push(`q.id IN (${WRONG_QUESTION_IDS})`);
		params.push(wrongBy);
	}
	if (favoriteBy) {
		where.push(FAVORITE_CONDITION);
		params.push(favoriteBy, favoriteBy);
	}

	const search = parseSearch(filters.q ?? "");
	if (search.match) {
		where.push(`(q.id IN (SELECT rowid FROM questions_fts WHERE questions_fts MATCH ?)
		             OR q.group_id IN (SELECT rowid FROM question_groups_fts WHERE question_groups_fts MATCH ?))`);
		params.push(search.match, search.match);
	}
	for (const like of search.likes) {
		where.push(`(q.content LIKE ? ESCAPE '\\' OR q.answer LIKE ? ESCAPE '\\' OR g.content LIKE ? ESCAPE '\\')`);
		params.push(like, like, like);
	}

	const from = `FROM questions q
	              JOIN chapters ch ON ch.id = q.chapter_id
	              LEFT JOIN question_groups g ON g.id = q.group_id
	              WHERE ${where.join(" AND ")}`;
	const offset = (filters.page - 1) * PAGE_SIZE;

	const [count, rows] = await db.batch([
		db.prepare(`SELECT COUNT(DISTINCT ${ITEM_KIND} || ${ITEM_ID}) AS total ${from}`).bind(...params),
		db
			.prepare(
				`SELECT ${ITEM_KIND} AS kind, ${ITEM_ID} AS itemId ${from}
				 GROUP BY kind, itemId
				 ORDER BY MIN(ch.sort_order), MIN(ch.id), MIN(q.number), MIN(q.id)
				 LIMIT ? OFFSET ?`,
			)
			.bind(...params, PAGE_SIZE, offset),
	]);

	const refs = (rows.results as ItemRow[]).map(toItemRef);
	return {
		total: (count.results[0] as { total: number }).total,
		items: await loadItems(db, refs),
		terms: search.terms,
	};
}

/** 依序載入項目內容;題組會帶出全部子題 */
async function loadItems(db: D1Database, refs: ItemRef[]): Promise<ListItem[]> {
	const questionIds = refs.filter((r) => r.kind === "question").map((r) => r.id);
	const groupIds = refs.filter((r) => r.kind === "group").map((r) => r.id);
	const placeholders = (ids: number[]) => ids.map(() => "?").join(", ");

	const [questions, groups, subQuestions] = await Promise.all([
		questionIds.length
			? db
					.prepare(
						`SELECT ${QUESTION_COLUMNS} FROM questions q JOIN chapters ch ON ch.id = q.chapter_id
						 WHERE q.id IN (${placeholders(questionIds)})`,
					)
					.bind(...questionIds)
					.all<Question>()
			: null,
		groupIds.length
			? db
					.prepare(
						`SELECT ${GROUP_COLUMNS} FROM question_groups g JOIN chapters ch ON ch.id = g.chapter_id
						 WHERE g.id IN (${placeholders(groupIds)})`,
					)
					.bind(...groupIds)
					.all<QuestionGroup>()
			: null,
		groupIds.length
			? db
					.prepare(
						`SELECT ${QUESTION_COLUMNS} FROM questions q JOIN chapters ch ON ch.id = q.chapter_id
						 WHERE q.group_id IN (${placeholders(groupIds)})
						 ORDER BY q.position, q.id`,
					)
					.bind(...groupIds)
					.all<Question>()
			: null,
	]);

	const questionById = new Map(questions?.results.map((q) => [q.id, q]));
	const groupById = new Map(groups?.results.map((g) => [g.id, g]));

	return refs.flatMap((ref): ListItem[] => {
		if (ref.kind === "question") {
			const question = questionById.get(ref.id);
			return question ? [{ kind: "question", question }] : [];
		}
		const group = groupById.get(ref.id);
		if (!group) return [];
		const items = subQuestions?.results.filter((q) => q.groupId === ref.id) ?? [];
		return [{ kind: "group", group, questions: items }];
	});
}

const GROUP_COLUMNS = `
	g.id,
	g.chapter_id AS chapterId,
	ch.title     AS chapterTitle,
	g.number,
	g.content`;

export async function getQuestion(db: D1Database, courseId: number, id: number) {
	return db
		.prepare(
			`SELECT ${QUESTION_COLUMNS}
			 FROM questions q JOIN chapters ch ON ch.id = q.chapter_id
			 WHERE q.id = ? AND ch.course_id = ?`,
		)
		.bind(id, courseId)
		.first<Question>();
}

/** 題組與它的子題(依 position 排序);找不到或不屬於這門課時回傳 null */
export async function getGroup(db: D1Database, courseId: number, id: number) {
	const [group, questions] = await db.batch([
		db
			.prepare(
				`SELECT ${GROUP_COLUMNS}
				 FROM question_groups g JOIN chapters ch ON ch.id = g.chapter_id
				 WHERE g.id = ? AND ch.course_id = ?`,
			)
			.bind(id, courseId),
		db
			.prepare(
				`SELECT ${QUESTION_COLUMNS}
				 FROM questions q JOIN chapters ch ON ch.id = q.chapter_id
				 WHERE q.group_id = ? AND ch.course_id = ?
				 ORDER BY q.position, q.id`,
			)
			.bind(id, courseId),
	]);
	const row = group.results[0] as QuestionGroup | undefined;
	if (!row) return null;
	return { group: row, questions: questions.results as Question[] };
}

/**
 * 同章節的上一個、下一個項目(題組算一個)。
 * 項目依題號排序,同題號再依第一個題目的 id;position 為目前項目的 (題號, 第一個題目 id)。
 */
export async function getAdjacentItems(
	db: D1Database,
	chapterId: number,
	position: { number: number; firstId: number },
) {
	const items = `WITH items AS (
		SELECT ${ITEM_KIND} AS kind, ${ITEM_ID} AS itemId, q.number, MIN(q.id) AS firstId
		FROM questions q WHERE q.chapter_id = ?
		GROUP BY kind, itemId
	)`;
	const [prev, next] = await db.batch<ItemRow & { number: number }>([
		db
			.prepare(
				`${items} SELECT kind, itemId, number FROM items
				 WHERE (number, firstId) < (?, ?)
				 ORDER BY number DESC, firstId DESC LIMIT 1`,
			)
			.bind(chapterId, position.number, position.firstId),
		db
			.prepare(
				`${items} SELECT kind, itemId, number FROM items
				 WHERE (number, firstId) > (?, ?)
				 ORDER BY number ASC, firstId ASC LIMIT 1`,
			)
			.bind(chapterId, position.number, position.firstId),
	]);

	const toLink = (row: (ItemRow & { number: number }) | undefined): ItemLink | null =>
		row ? { ...toItemRef(row), number: row.number } : null;
	return { prev: toLink(prev.results[0]), next: toLink(next.results[0]) };
}

/** 這位使用者曾經答錯過的題目 id;答對後也不移出 */
const WRONG_QUESTION_IDS = `SELECT question_id FROM attempts WHERE user_id = ? AND is_correct = 0`;

/**
 * 隨機挑一個項目(題組算一個);可限定章節,並可排除目前這個項目。
 * wrongBy 給 userId 時只從這位使用者錯過的題目抽,題組有任一小題錯過就算;
 * favoriteBy 給 userId 時只從這位使用者收藏的項目抽。
 */
export async function randomItem(
	db: D1Database,
	courseId: number,
	options: { chapterId?: number; exclude?: ItemRef; wrongBy?: string; favoriteBy?: string } = {},
): Promise<ItemRef | null> {
	const where = ["ch.course_id = ?"];
	const params: (string | number)[] = [courseId];
	if (options.chapterId) {
		where.push("q.chapter_id = ?");
		params.push(options.chapterId);
	}
	if (options.wrongBy) {
		where.push(`q.id IN (${WRONG_QUESTION_IDS})`);
		params.push(options.wrongBy);
	}
	if (options.favoriteBy) {
		where.push(FAVORITE_CONDITION);
		params.push(options.favoriteBy, options.favoriteBy);
	}

	let having = "";
	if (options.exclude) {
		having = "HAVING NOT (kind = ? AND itemId = ?)";
		params.push(options.exclude.kind === "group" ? "g" : "q", options.exclude.id);
	}

	const row = await db
		.prepare(
			`SELECT ${ITEM_KIND} AS kind, ${ITEM_ID} AS itemId
			 FROM questions q JOIN chapters ch ON ch.id = q.chapter_id
			 WHERE ${where.join(" AND ")}
			 GROUP BY kind, itemId
			 ${having}
			 ORDER BY RANDOM() LIMIT 1`,
		)
		.bind(...params)
		.first<ItemRow>();
	return row ? toItemRef(row) : null;
}

/** 這位使用者在這門課(可限定章節)錯過幾個項目(題組算一個),也就是從錯題抽題的範圍大小 */
export async function countWrongItems(db: D1Database, userId: string, courseId: number, chapterId?: number) {
	const row = await db
		.prepare(
			`SELECT COUNT(DISTINCT ${ITEM_KIND} || ${ITEM_ID}) AS total
			 FROM questions q JOIN chapters ch ON ch.id = q.chapter_id
			 WHERE ch.course_id = ? AND q.id IN (${WRONG_QUESTION_IDS})
			   AND (? IS NULL OR q.chapter_id = ?)`,
		)
		.bind(courseId, userId, chapterId ?? null, chapterId ?? null)
		.first<{ total: number }>();
	return row?.total ?? 0;
}
