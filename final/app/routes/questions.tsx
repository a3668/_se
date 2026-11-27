import { Form, Link, useLocation } from "react-router";

import { Highlight } from "../components/highlight";
import { Markdown } from "../components/markdown";
import { Pagination } from "../components/pagination";
import { TypeBadge } from "../components/type-badge";
import type { BackState } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { latestResults } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import { requireCourse } from "../lib/course.server";
import { parseId } from "../lib/params";
import { pageCount, parsePage } from "../lib/pagination";
import { parseChoices } from "../lib/parse-choices";
import { listChapters, searchQuestions } from "../lib/queries.server";
import { isQuestionType, type Question, QUESTION_TYPE_LABELS, QUESTION_TYPES } from "../lib/types";
import { backLinkClass, buttonClass, fieldClass, rowHoverClass } from "../lib/ui";
import type { Route } from "./+types/questions";

export function meta({ data }: Route.MetaArgs) {
	return [{ title: data ? `題目列表 · ${data.course.name} | 考古題庫` : "考古題庫" }];
}

export async function loader(args: Route.LoaderArgs) {
	const { context, params, request } = args;
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const url = new URL(request.url);

	const rawType = url.searchParams.get("type");
	const filters = {
		chapterId: parseId(url.searchParams.get("chapter")),
		type: isQuestionType(rawType) ? rawType : undefined,
		q: url.searchParams.get("q")?.trim() || undefined,
		page: parsePage(url.searchParams.get("page")),
	};

	const [chapters, result, userId] = await Promise.all([
		listChapters(db, course.id),
		searchQuestions(db, course.id, filters),
		getUserId(args),
	]);

	// 登入時查這一頁每題最近一次作答的結果;未登入時為 null,列表就不顯示作答狀態
	const latest = userId ? await latestResults(db, userId, result.questions.map((q) => q.id)) : null;
	const questions = result.questions.map((q) => ({
		...q,
		status: latest && isRecordable(q) ? toStatus(latest.get(q.id)) : null,
	}));

	return { course, chapters, filters, ...result, questions };
}

export default function Questions({ loaderData }: Route.ComponentProps) {
	const { course, chapters, filters, questions, total, terms } = loaderData;
	const chapter = chapters.find((c) => c.id === filters.chapterId);
	const base = `/${course.slug}`;
	const location = useLocation();
	// 題目頁的「返回列表」回到目前這一頁(保留篩選與頁數)
	const backState: BackState = { backTo: `${location.pathname}${location.search}` };

	return (
		<div className="max-w-4xl">
			<Link to={base} className={backLinkClass}>
				← {course.name}
			</Link>
			<h1 className="mt-3 font-serif text-3xl font-bold text-fg">{chapter?.title ?? "全部題目"}</h1>

			{/* key 讓篩選條件改變(例如從頂部搜尋)時重設表單預設值 */}
			<Form
				key={`${filters.chapterId}|${filters.type}|${filters.q}`}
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
				<select name="type" defaultValue={filters.type ?? ""} aria-label="題型" className={fieldClass}>
					<option value="">全部題型</option>
					{QUESTION_TYPES.map((t) => (
						<option key={t} value={t}>{QUESTION_TYPE_LABELS[t]}</option>
					))}
				</select>
				<input
					type="search"
					name="q"
					defaultValue={filters.q ?? ""}
					placeholder="搜尋題目與詳解，多個關鍵字用空白分隔"
					aria-label="關鍵字"
					className={`min-w-48 flex-1 ${fieldClass}`}
				/>
				<button type="submit" className={buttonClass("primary")}>
					篩選
				</button>
			</Form>

			{/* 整份題目清單包在一個卷面容器裡:頂部資訊列,每題用細線分隔,整列可點 */}
			<section aria-labelledby="question-count" className="mt-8 overflow-hidden rounded-sheet border border-line bg-surface">
				<div className="flex items-center justify-between gap-4 border-b border-line bg-subtle px-4 py-2.5 text-sm sm:px-5">
					<p id="question-count" className="font-medium text-fg-soft tabular-nums" aria-live="polite">
						共 {total} 題
					</p>
					{total > 0 && <span className="text-xs text-muted">點選題目開始作答</span>}
				</div>

				{questions.length > 0 ? (
					<ol className="divide-y divide-line">
						{questions.map((question) => (
							<li
								key={question.id}
								className={`group relative grid gap-x-6 gap-y-2 px-4 py-5 sm:grid-cols-[5.5rem_1fr_auto] sm:px-5 ${rowHoverClass}`}
							>
								<Link
									to={`${base}/questions/${question.id}`}
									state={backState}
									className="font-serif text-lg font-bold text-fg after:absolute after:inset-0 group-hover:text-accent"
								>
									第 {question.number} 題
								</Link>
								<div className="min-w-0">
									<div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted">
										<TypeBadge type={question.type} />
										{!question.correct && question.answer && <span>有參考答案</span>}
										{!filters.chapterId && <span>{question.chapterTitle}</span>}
									</div>
									<div className="mt-3 text-fg-soft">
										{terms.length > 0 ? (
											<Highlight text={`${question.content}\n${question.answer ?? ""}`} terms={terms} />
										) : (
											<Markdown>
												{question.type === "choice"
													? parseChoices(question.content).stem || question.content
													: question.content}
											</Markdown>
										)}
									</div>
								</div>
								<div className="flex items-center gap-3 sm:flex-col sm:items-end sm:justify-between">
									{question.status && <AttemptStatus status={question.status} />}
									<span
										aria-hidden="true"
										className="ml-auto text-lg leading-none text-muted transition-transform duration-150 group-hover:translate-x-0.5 group-hover:text-fg motion-reduce:transition-none sm:ml-0"
									>
										→
									</span>
								</div>
							</li>
						))}
					</ol>
				) : (
					<p className="px-4 py-10 text-center text-muted sm:px-5">
						找不到符合條件的題目，換個章節、題型或關鍵字再試一次。
					</p>
				)}
			</section>

			<Pagination page={filters.page} pages={pageCount(total)} />
		</div>
	);
}

type AttemptStatusValue = "correct" | "wrong" | "unattempted";

/** 只有選擇題、是非題會記錄作答;問答題或沒有標準答案的題目不顯示狀態 */
function isRecordable(question: Question) {
	return question.type !== "essay" && question.correct !== null;
}

function toStatus(latestCorrect: boolean | undefined): AttemptStatusValue {
	if (latestCorrect === undefined) return "unattempted";
	return latestCorrect ? "correct" : "wrong";
}

/** 依最近一次作答顯示狀態;對錯同時用符號和批改色區分 */
function AttemptStatus({ status }: { status: AttemptStatusValue }) {
	if (status === "unattempted") {
		return <span className="shrink-0 text-xs text-muted">未作答</span>;
	}
	return status === "correct" ? (
		<span className="shrink-0 text-xs font-medium text-ok">✓ 已答對</span>
	) : (
		<span className="shrink-0 text-xs font-medium text-pen">✕ 曾答錯</span>
	);
}
