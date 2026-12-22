import { data, Link, redirect } from "react-router";

import { CourseCard } from "../components/course-card";
import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { favoriteCountsByCourse, isFavoritable, setFavorite } from "../lib/favorites.server";
import { parseItemRef } from "../lib/items";
import { listCourses } from "../lib/queries.server";
import { buttonClass } from "../lib/ui";
import type { Route } from "./+types/favorites";

export function meta() {
	return [{ title: "收藏 | 考古題庫" }];
}

/** 跨課程的收藏總覽 */
export async function loader(args: Route.LoaderArgs) {
	const { context, request } = args;
	const userId = await getUserId(args);
	if (!userId) {
		const url = new URL(request.url);
		throw redirect(`/sign-in?redirect_url=${encodeURIComponent(url.pathname)}`);
	}

	const db = getAppEnv(context).DB;
	const [courses, countMap] = await Promise.all([listCourses(db), favoriteCountsByCourse(db, userId)]);
	const rows = courses.map((c) => ({ ...c, favoriteCount: countMap.get(c.id) ?? 0 }));
	const total = rows.reduce((sum, r) => sum + r.favoriteCount, 0);
	return { rows, total };
}

/**
 * 收藏或取消收藏,收藏按鈕用 fetcher 送到這裡,不會導頁。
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

/** 斷線或伺服器錯誤時回傳失敗結果,讓收藏按鈕顯示訊息,不要讓整頁變成錯誤畫面 */
export async function clientAction({ serverAction }: Route.ClientActionArgs) {
	try {
		return await serverAction();
	} catch (error) {
		// 轉址要照常往外丟
		if (error instanceof Response) throw error;
		return data({ ok: false as const, error: "無法連線到伺服器" }, { status: 503 });
	}
}

export default function Favorites({ loaderData }: Route.ComponentProps) {
	const { rows, total } = loaderData;

	return (
		<div>
			<h1 className="font-serif text-3xl font-bold text-fg">收藏</h1>
			<p className="mt-3 text-lg text-fg-soft">
				{total > 0
					? `共收藏 ${total} 題，題組整組算一題。`
					: "還沒有收藏題目，在題目頁或列表點星星就能收藏。"}
			</p>

			<h2 className="mt-14 font-serif text-2xl font-bold text-fg">各課程</h2>
			{rows.length === 0 ? (
				<p className="mt-4 text-muted">目前還沒有課程。</p>
			) : (
				<ul className="mt-6 grid gap-6 md:grid-cols-2">
					{rows.map((r) => (
						<CourseCard
							key={r.id}
							// 在收藏總覽點課程,直接進該課程的收藏列表
							to={`/${r.slug}/questions?status=favorite`}
							name={r.name}
							footer={
								r.favoriteCount > 0 ? (
									<>
										<span className="text-secondary tabular-nums">收藏 {r.favoriteCount} 題</span>
										<Link to={`/${r.slug}/random?source=favorite`} className={buttonClass("secondary", "sm")}>
											從收藏抽一題
										</Link>
									</>
								) : (
									<>
										<span className="text-muted">還沒有收藏</span>
										<Link to={`/${r.slug}/questions`} className={buttonClass("secondary", "sm")}>
											瀏覽題目
										</Link>
									</>
								)
							}
						>
							<p className="mt-4 text-sm text-muted">
								{r.chapters} 個章節，{r.questions} 題
							</p>
						</CourseCard>
					))}
				</ul>
			)}
		</div>
	);
}
