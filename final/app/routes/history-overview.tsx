import { Link, redirect } from "react-router";

import { CourseCard } from "../components/course-card";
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
		<div>
			<h1 className="font-serif text-3xl font-bold text-fg">作答紀錄</h1>
			<div aria-live="polite">
				{overall.total > 0 ? (
					<StatList stats={overall} className="mt-6 max-w-xl" boxed />
				) : (
					<p className="mt-3 text-lg text-fg-soft">
						還沒有作答紀錄。選擇題和是非題送出答案後會記錄在這裡。
					</p>
				)}
			</div>

			<h2 className="mt-14 font-serif text-2xl font-bold text-fg">各課程</h2>
			{rows.length === 0 ? (
				<p className="mt-4 text-muted">目前還沒有課程。</p>
			) : (
				<ul className="mt-6 grid gap-6 md:grid-cols-2">
					{rows.map((r) => (
						<CourseCard
							key={r.id}
							to={`/${r.slug}`}
							name={r.name}
							footer={
								<>
									<span className="text-secondary tabular-nums">
										{r.chapters} 個章節，{r.questions} 題
									</span>
									{r.stats.total > 0 ? (
										<Link to={`/${r.slug}/history`} className={buttonClass("secondary", "sm")}>
											查看紀錄
										</Link>
									) : (
										<Link to={`/${r.slug}/questions`} className={buttonClass("secondary", "sm")}>
											開始練習
										</Link>
									)}
								</>
							}
						>
							{r.stats.total > 0 ? (
								<StatList stats={r.stats} className="mt-5" />
							) : (
								<p className="mt-4 text-sm text-muted">還沒有作答</p>
							)}
						</CourseCard>
					))}
				</ul>
			)}
		</div>
	);
}

/**
 * 作答次數、答對次數、正確率三格數字,格子之間只用直線分隔。
 * boxed:放在 page 上時包成卷面容器(規範 6.3-B);放在卡片裡時不加外框。
 */
function StatList({
	stats,
	className = "",
	boxed = false,
}: {
	stats: { total: number; correct: number };
	className?: string;
	boxed?: boolean;
}) {
	const items = [
		{ label: "作答", value: stats.total, unit: "次" },
		{ label: "答對", value: stats.correct, unit: "次" },
		{ label: "正確率", value: correctRate(stats), unit: "%" },
	];
	const container = boxed ? "rounded-sheet border border-line bg-surface" : "";
	const cell = boxed ? "px-5 py-4" : "px-4 py-1 first:pl-0";
	return (
		<dl className={`grid grid-cols-3 divide-x divide-line ${container} ${className}`}>
			{items.map((item) => (
				<div key={item.label} className={cell}>
					<dt className="text-xs text-muted">{item.label}</dt>
					<dd className={`mt-1 font-serif font-bold text-fg tabular-nums ${boxed ? "text-3xl" : "text-2xl"}`}>
						{item.value}
						<span className="ml-0.5 font-sans text-sm font-normal text-secondary">{item.unit}</span>
					</dd>
				</div>
			))}
		</dl>
	);
}
