import { Form, Link, useLocation } from "react-router";

import { Highlight } from "../components/highlight";
import { Markdown } from "../components/markdown";
import { Pagination } from "../components/pagination";
import { TypeBadge } from "../components/type-badge";
import type { BackState } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { parseId } from "../lib/params";
import { pageCount, parsePage } from "../lib/pagination";
import { parseChoices } from "../lib/parse-choices";
import { listChapters, searchQuestions } from "../lib/queries.server";
import { isQuestionType, QUESTION_TYPE_LABELS, QUESTION_TYPES } from "../lib/types";
import { backLinkClass, buttonClass } from "../lib/ui";
import type { Route } from "./+types/questions";

export function meta({ data }: Route.MetaArgs) {
	return [{ title: data ? `題目列表 · ${data.course.name} | 考古題庫` : "考古題庫" }];
}

export async function loader({ context, params, request }: Route.LoaderArgs) {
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

	const [chapters, result] = await Promise.all([
		listChapters(db, course.id),
		searchQuestions(db, course.id, filters),
	]);

	return { course, chapters, filters, ...result };
}

export default function Questions({ loaderData }: Route.ComponentProps) {
	const { course, chapters, filters, questions, total, terms } = loaderData;
	const chapter = chapters.find((c) => c.id === filters.chapterId);
	const base = `/${course.slug}`;
	const location = useLocation();
	// 題目頁的「返回列表」回到目前這一頁(保留篩選與頁數)
	const backState: BackState = { backTo: `${location.pathname}${location.search}` };

	const fieldClass = "rounded-[4px] border border-line-strong bg-surface px-3 py-2 text-sm text-fg";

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

			<p className="mt-8 text-sm text-muted" aria-live="polite">共 {total} 題</p>

			{/* 像試卷一樣一題一列:左邊題號,右邊題目;整列可點 */}
			<ol className="mt-3 border-t border-line">
				{questions.map((question) => (
					<li
						key={question.id}
						className="relative grid gap-x-6 gap-y-2 border-b border-line py-6 hover:bg-surface sm:grid-cols-[6rem_1fr] sm:px-3"
					>
						<Link
							to={`${base}/questions/${question.id}`}
							state={backState}
							className="font-serif text-lg font-bold text-fg after:absolute after:inset-0 hover:text-accent"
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
					</li>
				))}
			</ol>

			{questions.length === 0 && (
				<p className="mt-8 text-muted">找不到符合條件的題目，換個章節、題型或關鍵字再試一次。</p>
			)}

			<Pagination page={filters.page} pages={pageCount(total)} />
		</div>
	);
}
