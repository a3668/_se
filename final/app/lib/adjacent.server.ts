import { readListScope } from "./list-scope";
import { getAdjacentItems } from "./queries.server";

/**
 * 題目頁、題組頁的上一題、下一題:從列表進入時沿著同一份清單,其餘以本章為範圍。
 * list 為實際採用的清單範圍,null 表示以本章為範圍。
 */
export async function loadAdjacent(
	db: D1Database,
	courseId: number,
	userId: string | null,
	searchParams: URLSearchParams,
	current: Parameters<typeof getAdjacentItems>[4],
) {
	const list = readListScope(searchParams, userId !== null);
	const owner = {
		wrongBy: list?.status === "wrong" && userId ? userId : undefined,
		favoriteBy: list?.status === "favorite" && userId ? userId : undefined,
	};
	const adjacent = await getAdjacentItems(db, courseId, list ?? { chapterId: current.chapterId }, owner, current);
	return { ...adjacent, list };
}
