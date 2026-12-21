import { data } from "react-router";

import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { isFavoritable, setFavorite } from "../lib/favorites.server";
import { parseItemRef } from "../lib/items";
import type { Route } from "./+types/favorites";

/**
 * 收藏或取消收藏(只有 action,沒有頁面)。
 * 表單欄位:item 為 q12 / g3,favorite 為 "1"(收藏)或 "0"(取消);送明確的目標狀態,重送也不會反轉。
 */
export async function action(args: Route.ActionArgs) {
	const userId = await getUserId(args);
	if (!userId) return data({ ok: false as const, error: "請先登入" }, { status: 401 });

	const formData = await args.request.formData();
	const ref = parseItemRef(String(formData.get("item") ?? ""));
	const favorite = formData.get("favorite");
	if (!ref || (favorite !== "1" && favorite !== "0")) {
		return data({ ok: false as const, error: "參數不正確" }, { status: 400 });
	}

	const db = getAppEnv(args.context).DB;
	if (!(await isFavoritable(db, ref))) {
		return data({ ok: false as const, error: "找不到題目" }, { status: 404 });
	}

	await setFavorite(db, userId, ref, favorite === "1");
	return data({ ok: true as const });
}
