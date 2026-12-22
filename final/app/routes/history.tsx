import { Form, Link, redirect, useLocation } from "react-router";

import { Pagination } from "../components/pagination";
import { TypeBadge } from "../components/type-badge";
import { formatAnswer } from "../lib/answer-format";
import { listAttempts } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import type { BackState } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { PAGE_SIZE, pageCount, parsePage } from "../lib/pagination";
import { parseId } from "../lib/params";
import { countWrongItems, listChapters } from "../lib/queries.server";
import { correctRate } from "../lib/stats";
import { backLinkClass, buttonClass, clearFilterClass, fieldClass, linkClass } from "../lib/ui";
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
	const filters = {
		chapterId: parseId(url.searchParams.get("chapter")),
		// ?result=wrong 只列答錯的作答
		wrongOnly: url.searchParams.get("result") === "wrong",
	};
	const page = parsePage(url.searchParams.get("page"));
	const [chapters, { attempts, stats, total }, wrongCount] = await Promise.all([
		listChapters(db, course.id),
		listAttempts(db, userId, course.id, {
			...filters,
			limit: PAGE_SIZE,
			offset: (page - 1) * PAGE_SIZE,
		}),
		countWrongItems(db, userId, course.id, filters.chapterId),
	]);
	// 在伺服器端把選項代號換成原題標記,題目內容不送到瀏覽器
	const rows = attempts.map(({ content, selected, correct, ...attempt }) => {
		const question = { type: attempt.type, content, correct };
		return {
			...attempt,
			selectedText: formatAnswer(question, selected),
			correctText: formatAnswer(question, correct),
		};
	});
	return { course, chapters, filters, page, attempts: rows, stats, total, wrongCount };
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
	const { course, chapters, filters, page, attempts, stats, total, wrongCount } = loaderData;
	const base = `/${course.slug}`;
	// 錯題相關連結沿用目前的章節範圍
	const chapterQuery = filters.chapterId ? `&chapter=${filters.chapterId}` : "";
	const location = useLocation();
	// 題目頁的「返回列表」回到這一頁作答紀錄
	const backState: BackState = { backTo: `${location.pathname}${location.search}` };
	const rate = correctRate(stats);

	return (
		<div>
			<Link to={base} className={backLinkClass}>
				← {course.name}
			</Link>
			<h1 className="mt-3 font-serif text-3xl font-bold text-fg">作答紀錄</h1>
			<div className="mt-2 flex flex-wrap items-center justify-between gap-3">
				{/* 統計只跟著章節變,不受「只看答錯」影響 */}
				<p className="text-secondary" aria-live="polite">
					共作答 {stats.total} 次，答對 {stats.correct} 次
					{stats.total > 0 && `，正確率 ${rate}%`}
				</p>
				{/* 曾經答錯過的題目都在範圍內,題組算一題 */}
				{wrongCount > 0 && (
					<div className="flex flex-wrap gap-2">
						<Link to={`${base}/questions?status=wrong${chapterQuery}`} className={buttonClass("secondary")}>
							查看錯題（{wrongCount} 題）
						</Link>
						<Link to={`${base}/random?source=wrong${chapterQuery}`} className={buttonClass("secondary")}>
							從錯題抽一題
						</Link>
					</div>
				)}
			</div>

			{/* key 讓篩選條件改變(例如按上一頁)時重設表單預設值 */}
			<Form
				key={`${filters.chapterId}|${filters.wrongOnly}`}
				className="mt-6 flex flex-wrap items-center gap-2"
			>
				<select
					name="chapter"
					defaultValue={filters.chapterId ?? ""}
					aria-label="章節"
					className={`max-w-full ${fieldClass}`}
				>
					<option value="">全部章節</option>
					{chapters.map((c) => (
						<option key={c.id} value={c.id}>{c.title}</option>
					))}
				</select>
				<select
					name="result"
					defaultValue={filters.wrongOnly ? "wrong" : ""}
					aria-label="作答結果"
					className={fieldClass}
				>
					<option value="">全部結果</option>
					<option value="wrong">只看答錯</option>
				</select>
				<button type="submit" className={buttonClass("primary")}>
					篩選
				</button>
				{(filters.chapterId || filters.wrongOnly) && (
					<Link to={`${base}/history`} className={clearFilterClass}>
						清除篩選
					</Link>
				)}
			</Form>

			{attempts.length > 0 ? (
				<ol className="mt-8 border-t border-line">
					{attempts.map((attempt) => (
						<li
							key={attempt.id}
							className="flex flex-wrap items-center gap-x-5 gap-y-2 border-b border-line py-4"
						>
							{/* 批改記號:對錯同時靠形狀與顏色區分 */}
							<span
								className={`w-7 shrink-0 text-center font-serif text-2xl leading-none font-bold ${attempt.isCorrect ? "text-ok" : "text-pen"}`}
								aria-label={attempt.isCorrect ? "答對" : "答錯"}
							>
								{attempt.isCorrect ? "✓" : "✕"}
							</span>
							<div className="flex min-w-0 grow basis-[calc(100%-4rem)] flex-wrap items-center gap-x-3 gap-y-1 sm:basis-0">
								<Link
									to={`${base}/questions/${attempt.questionId}`}
									state={backState}
									className="font-serif font-bold text-fg transition-colors duration-150 hover:text-accent motion-reduce:transition-none"
								>
									第 {attempt.number} 題{attempt.position !== null && ` 第 ${attempt.position} 小題`}
								</Link>
								<TypeBadge type={attempt.type} />
								<span className="text-xs text-muted">{attempt.chapterTitle}</span>
							</div>
							{/* 手機上換到下一列,和題號左緣對齊 */}
						<div className="pl-12 text-sm text-fg-soft sm:pl-0">
								你的答案 <span className="font-medium text-fg">{attempt.selectedText}</span>
								{!attempt.isCorrect && (
									<>
										，正解 <span className="font-medium text-ok">{attempt.correctText}</span>
									</>
								)}
							</div>
							<time dateTime={attempt.createdAt} className="shrink-0 text-xs text-muted tabular-nums">
								{timeFormat.format(new Date(attempt.createdAt))}
							</time>
						</li>
					))}
				</ol>
			) : (
				<p className="mt-8 text-muted">
					{stats.total === 0 && !filters.chapterId ? (
						<>
							還沒有作答紀錄。
							<Link to={`${base}/questions`} className={linkClass}>
								到題目列表開始練習
							</Link>
						</>
					) : total === 0 ? (
						"沒有符合條件的作答紀錄。"
					) : (
						"這一頁沒有紀錄。"
					)}
				</p>
			)}

			<Pagination page={page} pages={pageCount(total)} />
		</div>
	);
}
