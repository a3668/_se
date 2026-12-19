import { data, redirect } from "react-router";

import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { itemUrl, parseItemRef } from "../lib/items";
import { parseId } from "../lib/params";
import { randomItem } from "../lib/queries.server";
import type { Route } from "./+types/random";

/**
 * 隨機挑一題後轉址,題組算一題(抽到就進題組頁)。
 * ?chapter= 限定章節;?exclude= 避免抽到目前這題,題目寫成 q12、題組寫成 g3。
 */
export async function loader({ context, params, request }: Route.LoaderArgs) {
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const url = new URL(request.url);
	const chapterId = parseId(url.searchParams.get("chapter"));

	const item = await randomItem(db, course.id, {
		chapterId,
		exclude: parseItemRef(url.searchParams.get("exclude")),
	}) ?? await randomItem(db, course.id, { chapterId });

	if (!item) throw data("這個範圍內沒有題目", { status: 404 });

	const suffix = chapterId ? `?from=random&chapter=${chapterId}` : "?from=random";
	return redirect(`${itemUrl(course.slug, item)}${suffix}`);
}
