import { Link, redirect, useLocation } from "react-router";

import { Pagination } from "../components/pagination";
import { TypeBadge } from "../components/type-badge";
import { formatAnswer } from "../lib/answer-format";
import { listAttempts } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import type { BackState } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { PAGE_SIZE, pageCount, parsePage } from "../lib/pagination";
import { correctRate } from "../lib/stats";
import type { Route } from "./+types/history";

export function meta({ data }: Route.MetaArgs) {
	return [{ title: data ? `作答紀錄 · ${data.course.name} | 考古題庫` : "考古題庫" }];
}

export async function loader(args: Route.LoaderArgs) {
	const { context, params, request } = args;
	const url = new URL(request.url);
	const userId = await getUserId(args);
	if (!userId) {
		throw redirect(`/sign-in?redirect_url=${encodeURIComponent(url.pathname + url.search)}`);
	}

	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const page = parsePage(url.searchParams.get("page"));
	const { attempts, stats } = await listAttempts(db, userId, course.id, {
		limit: PAGE_SIZE,
		offset: (page - 1) * PAGE_SIZE,
	});
	return { course, page, attempts, stats };
}

// 固定用台灣時區,伺服器端算繪和瀏覽器顯示的時間才會一致
const timeFormat = new Intl.DateTimeFormat("zh-TW", {
	timeZone: "Asia/Taipei",
	year: "numeric",
	month: "2-digit",
	day: "2-digit",
	hour: "2-digit",
	minute: "2-digit",
	hour12: false,
});

export default function History({ loaderData }: Route.ComponentProps) {
	const { course, page, attempts, stats } = loaderData;
	const base = `/${course.slug}`;
	const location = useLocation();
	// 題目頁的「返回列表」回到這一頁作答紀錄
	const backState: BackState = { backTo: `${location.pathname}${location.search}` };
	const rate = correctRate(stats);

	return (
		<div>
			<Link to={base} className="text-sm text-accent hover:underline">
				← {course.name}
			</Link>
			<h1 className="mt-2 text-2xl font-bold text-fg">作答紀錄</h1>
			<p className="mt-2 text-sm text-secondary" aria-live="polite">
				共作答 {stats.total} 次,答對 {stats.correct} 次
				{stats.total > 0 && `(正確率 ${rate}%)`}
			</p>

			{attempts.length > 0 ? (
				<ul className="mt-6 divide-y divide-line overflow-hidden rounded-xl border border-line bg-surface">
					{attempts.map((attempt) => (
						<li key={attempt.id} className="flex flex-wrap items-center gap-x-4 gap-y-2 px-5 py-4">
							<span
								className={`shrink-0 text-lg font-bold ${attempt.isCorrect ? "text-emerald-700 dark:text-emerald-400" : "text-rose-700 dark:text-rose-400"}`}
								aria-label={attempt.isCorrect ? "答對" : "答錯"}
							>
								{attempt.isCorrect ? "✓" : "✗"}
							</span>
							<div className="flex min-w-0 flex-1 flex-wrap items-center gap-2">
								<Link
									to={`${base}/questions/${attempt.questionId}`}
									state={backState}
									className="font-semibold text-fg hover:text-accent"
								>
									第 {attempt.number} 題
								</Link>
								<TypeBadge type={attempt.type} />
								<span className="text-xs text-faint">{attempt.chapterTitle}</span>
							</div>
							<div className="text-sm text-fg-soft">
								你的答案 <span className="font-medium">{formatAnswer(attempt.type, attempt.selected)}</span>
								{!attempt.isCorrect && (
									<>
										<span className="mx-2 text-faint">·</span>
										正解 <span className="font-medium">{formatAnswer(attempt.type, attempt.correct)}</span>
									</>
								)}
							</div>
							<time dateTime={attempt.createdAt} className="shrink-0 text-xs text-muted tabular-nums">
								{timeFormat.format(new Date(attempt.createdAt))}
							</time>
						</li>
					))}
				</ul>
			) : (
				<p className="mt-8 text-muted">
					{stats.total === 0 ? (
						<>
							還沒有作答紀錄。
							<Link to={`${base}/questions`} className="text-accent hover:underline">
								去題目列表開始練習 →
							</Link>
						</>
					) : (
						"這一頁沒有紀錄。"
					)}
				</p>
			)}

			<Pagination page={page} pages={pageCount(stats.total)} />
		</div>
	);
}
