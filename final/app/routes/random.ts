import { data, redirect } from "react-router";

import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { itemUrl, parseItemRef } from "../lib/items";
import { parseId } from "../lib/params";
import { randomItem } from "../lib/queries.server";
import type { Route } from "./+types/random";

/**
 * 隨機挑一題後轉址,題組算一題(抽到就進題組頁)。
 * ?chapter= 限定章節;?exclude= 避免抽到目前這題,題目寫成 q12、題組寫成 g3。
 * ?source=wrong 只從登入者錯過的題目抽(作答紀錄頁的「從錯題抽一題」)。
 */
export async function loader(args: Route.LoaderArgs) {
	const { context, params, request } = args;
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const url = new URL(request.url);
	const chapterId = parseId(url.searchParams.get("chapter"));

	let wrongBy: string | undefined;
	if (url.searchParams.get("source") === "wrong") {
		const userId = await getUserId(args);
		if (!userId) {
			throw redirect(`/sign-in?redirect_url=${encodeURIComponent(url.pathname + url.search)}`);
		}
		wrongBy = userId;
	}

	const item = await randomItem(db, course.id, {
		chapterId,
		wrongBy,
		exclude: parseItemRef(url.searchParams.get("exclude")),
	}) ?? await randomItem(db, course.id, { chapterId, wrongBy });

	if (!item) {
		// 沒錯過任何題目時回作答紀錄頁,那裡不會顯示抽錯題的按鈕
		if (wrongBy) throw redirect(`/${course.slug}/history`);
		throw data("這個範圍內沒有題目", { status: 404 });
	}

	const suffix = new URLSearchParams({ from: "random" });
	if (chapterId) suffix.set("chapter", String(chapterId));
	if (wrongBy) suffix.set("source", "wrong");
	return redirect(`${itemUrl(course.slug, item)}?${suffix}`);
}
