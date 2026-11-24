import { Link, redirect } from "react-router";

import { attemptStatsByCourse } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { listCourses } from "../lib/queries.server";
import { correctRate } from "../lib/stats";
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
		<div>
			<h1 className="text-2xl font-bold text-fg">作答紀錄</h1>
			<p className="mt-1 text-secondary">各課程的作答統計，點進去可以看每一次作答。</p>

			<dl className="mt-6 grid max-w-xl grid-cols-3 gap-3">
				<Stat label="總作答" value={overall.total} />
				<Stat label="答對" value={overall.correct} />
				<Stat label="正確率" value={overall.total > 0 ? `${correctRate(overall)}%` : "—"} />
			</dl>

			<h2 className="mt-10 text-lg font-semibold text-fg">各課程</h2>
			{rows.length === 0 ? (
				<p className="mt-4 text-muted">目前還沒有課程。</p>
			) : (
				<ul className="mt-3 divide-y divide-line overflow-hidden rounded-xl border border-line bg-surface">
					{rows.map((r) => (
						<li key={r.id} className="flex flex-wrap items-center gap-x-4 gap-y-2 px-5 py-4">
							<div className="min-w-0 flex-1">
								<Link to={`/${r.slug}`} className="font-semibold text-fg hover:text-accent">
									{r.name}
								</Link>
								<p className="mt-0.5 text-sm text-muted">
									{r.stats.total > 0
										? `作答 ${r.stats.total} 次 · 答對 ${r.stats.correct} 次 · 正確率 ${correctRate(r.stats)}%`
										: "還沒有作答"}
								</p>
							</div>
							{r.stats.total > 0 ? (
								<Link
									to={`/${r.slug}/history`}
									className="shrink-0 rounded-lg border border-line-strong bg-surface px-3 py-1.5 text-sm font-medium text-fg-soft hover:bg-subtle"
								>
									查看紀錄
								</Link>
							) : (
								<Link
									to={`/${r.slug}/questions`}
									className="shrink-0 rounded-lg border border-line-strong bg-surface px-3 py-1.5 text-sm font-medium text-fg-soft hover:bg-subtle"
								>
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

function Stat({ label, value }: { label: string; value: number | string }) {
	return (
		<div className="rounded-xl border border-line bg-surface px-4 py-3">
			<dt className="text-xs text-muted">{label}</dt>
			<dd className="mt-1 text-xl font-bold text-fg tabular-nums">{value}</dd>
		</div>
	);
}
