import { Link, redirect } from "react-router";

import { attemptStatsByCourse } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { listCourses } from "../lib/queries.server";
import { correctRate } from "../lib/stats";
import { buttonClass } from "../lib/ui";
import type { Route } from "./+types/history-overview";

export function meta() {
	return [{ title: "作答紀錄 | 考古題庫" }];
}

export async function loader(args: Route.LoaderArgs) {
	const { context, request } = args;
	const userId = await getUserId(args);
	if (!userId) {
		const url = new URL(request.url);
		throw redirect(`/sign-in?redirect_url=${encodeURIComponent(url.pathname)}`);
	}

	const db = getAppEnv(context).DB;
	const [courses, statsMap] = await Promise.all([listCourses(db), attemptStatsByCourse(db, userId)]);
	const rows = courses.map((c) => ({ ...c, stats: statsMap.get(c.id) ?? { total: 0, correct: 0 } }));
	const total = rows.reduce((sum, r) => sum + r.stats.total, 0);
	const correct = rows.reduce((sum, r) => sum + r.stats.correct, 0);
	return { rows, overall: { total, correct } };
}

export default function HistoryOverview({ loaderData }: Route.ComponentProps) {
	const { rows, overall } = loaderData;

	return (
		<div className="max-w-4xl">
			<h1 className="font-serif text-3xl font-bold text-fg">作答紀錄</h1>
			<p className="mt-3 text-lg text-fg-soft" aria-live="polite">
				{overall.total > 0
					? `共作答 ${overall.total} 次，答對 ${overall.correct} 次，正確率 ${correctRate(overall)}%。`
					: "還沒有作答紀錄。選擇題和是非題送出答案後會記錄在這裡。"}
			</p>

			<h2 className="mt-12 font-serif text-2xl font-bold text-fg">各課程</h2>
			{rows.length === 0 ? (
				<p className="mt-4 text-muted">目前還沒有課程。</p>
			) : (
				<ul className="mt-4 border-t border-line">
					{rows.map((r) => (
						<li key={r.id} className="flex flex-wrap items-center gap-x-6 gap-y-3 border-b border-line py-5">
							<div className="min-w-0 flex-1">
								<Link to={`/${r.slug}`} className="font-serif text-lg font-bold text-fg hover:text-accent">
									{r.name}
								</Link>
								<p className="mt-1 text-sm text-muted">
									{r.stats.total > 0
										? `作答 ${r.stats.total} 次，答對 ${r.stats.correct} 次，正確率 ${correctRate(r.stats)}%`
										: "還沒有作答"}
								</p>
							</div>
							{r.stats.total > 0 ? (
								<Link to={`/${r.slug}/history`} className={buttonClass("secondary", "sm")}>
									查看紀錄
								</Link>
							) : (
								<Link to={`/${r.slug}/questions`} className={buttonClass("secondary", "sm")}>
									開始練習
								</Link>
							)}
						</li>
					))}
				</ul>
			)}
		</div>
	);
}
