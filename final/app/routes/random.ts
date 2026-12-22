import { data, redirect } from "react-router";

import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { parseItemSource } from "../lib/item-source";
import { itemUrl, parseItemRef } from "../lib/items";
import { parseId } from "../lib/params";
import { randomItem } from "../lib/queries.server";
import type { Route } from "./+types/random";

/**
 * 隨機挑一題後轉址,題組算一題(抽到就進題組頁)。
 * ?chapter= 限定章節;?exclude= 避免抽到目前這題,題目寫成 q12、題組寫成 g3。
 * ?source=wrong 只從登入者錯過的題目抽(作答紀錄頁的「從錯題抽一題」);
 * ?source=favorite 只從登入者收藏的項目抽(課程頁的「從收藏抽一題」)。
 */
export async function loader(args: Route.LoaderArgs) {
	const { context, params, request } = args;
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const url = new URL(request.url);
	const chapterId = parseId(url.searchParams.get("chapter"));

	const source = parseItemSource(url.searchParams.get("source"));
	let userId: string | null = null;
	if (source) {
		userId = await getUserId(args);
		if (!userId) {
			throw redirect(`/sign-in?redirect_url=${encodeURIComponent(url.pathname + url.search)}`);
		}
	}
	const scope = {
		chapterId,
		wrongBy: source === "wrong" ? userId ?? undefined : undefined,
		favoriteBy: source === "favorite" ? userId ?? undefined : undefined,
	};

	const item = await randomItem(db, course.id, {
		...scope,
		exclude: parseItemRef(url.searchParams.get("exclude")),
	}) ?? await randomItem(db, course.id, scope);

	if (!item) {
		// 範圍內沒有題目時回到入口頁,那裡在沒有錯題/收藏時不會顯示抽題按鈕
		if (source === "wrong") throw redirect(`/${course.slug}/history`);
		if (source === "favorite") throw redirect(`/${course.slug}`);
		throw data("這個範圍內沒有題目", { status: 404 });
	}

	const suffix = new URLSearchParams({ from: "random" });
	if (chapterId) suffix.set("chapter", String(chapterId));
	if (source) suffix.set("source", source);
	return redirect(`${itemUrl(course.slug, item)}?${suffix}`);
}
