import { Link } from "react-router";

import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { countFavorites } from "../lib/favorites.server";
import { listChapters } from "../lib/queries.server";
import { backLinkClass, buttonClass } from "../lib/ui";
import type { Route } from "./+types/course";

export function meta({ data }: Route.MetaArgs) {
	return [{ title: data ? `${data.course.name} | 考古題庫` : "考古題庫" }];
}

export async function loader(args: Route.LoaderArgs) {
	const { context, params } = args;
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const [chapters, userId] = await Promise.all([listChapters(db, course.id), getUserId(args)]);
	// 未登入或沒有收藏時為 0,不顯示收藏入口
	const favoriteCount = userId ? await countFavorites(db, userId, course.id) : 0;
	return { course, chapters, favoriteCount };
}

export default function Course({ loaderData }: Route.ComponentProps) {
	const { course, chapters, favoriteCount } = loaderData;
	const total = chapters.reduce((sum, c) => sum + c.total, 0);
	const base = `/${course.slug}`;

	return (
		<div className="max-w-4xl">
			<Link to="/" className={backLinkClass}>
				← 所有課程
			</Link>
			<h1 className="mt-3 font-serif text-3xl font-bold text-fg">{course.name}</h1>
			{course.description && <p className="mt-2 text-secondary">{course.description}</p>}

			<div className="mt-6 flex flex-wrap gap-3">
				<Link to={`${base}/questions`} className={buttonClass("primary")}>
					瀏覽全部 {total} 題
				</Link>
				<Link to={`${base}/random`} className={buttonClass("secondary")}>
					隨機抽一題
				</Link>
				{favoriteCount > 0 && (
					<>
						<Link to={`${base}/questions?status=favorite`} className={buttonClass("secondary")}>
							★ 查看收藏（{favoriteCount} 題）
						</Link>
						<Link to={`${base}/random?source=favorite`} className={buttonClass("secondary")}>
							從收藏抽一題
						</Link>
					</>
				)}
			</div>

			<h2 className="mt-14 font-serif text-2xl font-bold text-fg">章節</h2>
			{chapters.length === 0 ? (
				<p className="mt-4 text-muted">這門課還沒有題目。</p>
			) : (
				// 每章一張獨立卡片:章節資訊和右側動作框在同一個容器裡,掃視時容易對應
				<ol className="mt-6 space-y-3">
					{chapters.map((c) => (
						<li
							key={c.id}
							className="flex flex-wrap items-center gap-x-6 gap-y-4 rounded-sheet border border-line bg-surface p-5 sm:p-6"
						>
							<div className="min-w-0 flex-1">
								<Link
									to={`${base}/questions?chapter=${c.id}`}
									className="font-serif text-lg font-bold text-fg transition-colors duration-150 hover:text-accent motion-reduce:transition-none"
								>
									{c.title}
								</Link>
								<p className="mt-1 text-sm text-muted">
									{c.total} 題，可線上作答 {c.quizzable} 題，有詳解 {c.withAnswer} 題
								</p>
							</div>
							<div className="flex shrink-0 gap-2">
								{/* 列表中每列重複出現的動作用次要按鈕,頁首的主要按鈕才會突出 */}
								<Link to={`${base}/questions?chapter=${c.id}`} className={buttonClass("secondary", "sm")}>
									開始練習
								</Link>
								<Link to={`${base}/random?chapter=${c.id}`} className={buttonClass("secondary", "sm")}>
									隨機抽一題
								</Link>
							</div>
						</li>
					))}
				</ol>
			)}
		</div>
	);
}
