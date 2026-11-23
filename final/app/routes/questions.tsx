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

	return (
		<div>
			<Link to={base} className="text-sm text-accent hover:underline">
				← {course.name}
			</Link>
			<h1 className="mt-2 text-2xl font-bold text-fg">{chapter?.title ?? "全部題目"}</h1>

			{/* key 讓篩選條件改變(例如從頂部搜尋)時重設表單預設值 */}
			<Form
				key={`${filters.chapterId}|${filters.type}|${filters.q}`}
				className="mt-4 flex flex-wrap items-center gap-2"
			>
				<select
					name="chapter"
					defaultValue={filters.chapterId ?? ""}
					aria-label="章節"
					className="max-w-full rounded-lg border border-line-strong bg-surface px-3 py-1.5 text-sm"
				>
					<option value="">全部章節</option>
					{chapters.map((c) => (
						<option key={c.id} value={c.id}>{c.title}</option>
					))}
				</select>
				<select
					name="type"
					defaultValue={filters.type ?? ""}
					aria-label="題型"
					className="rounded-lg border border-line-strong bg-surface px-3 py-1.5 text-sm"
				>
					<option value="">全部題型</option>
					{QUESTION_TYPES.map((t) => (
						<option key={t} value={t}>{QUESTION_TYPE_LABELS[t]}</option>
					))}
				</select>
				<input
					type="search"
					name="q"
					defaultValue={filters.q ?? ""}
					placeholder="關鍵字(空白分隔多個)"
					aria-label="關鍵字"
					className="min-w-0 flex-1 rounded-lg border border-line-strong bg-surface px-3 py-1.5 text-sm"
				/>
				<button
					type="submit"
					className="rounded-lg bg-inverse px-4 py-1.5 text-sm font-medium text-on-inverse hover:bg-inverse-hover"
				>
					篩選
				</button>
			</Form>

			<p className="mt-4 text-sm text-muted" aria-live="polite">共 {total} 題</p>

			<ul className="mt-3 grid gap-4 lg:grid-cols-2">
				{questions.map((question) => (
					<li key={question.id} className="flex flex-col rounded-xl border border-line bg-surface p-5">
						<div className="flex flex-wrap items-center gap-2">
							<Link
								to={`${base}/questions/${question.id}`}
								state={backState}
								className="font-semibold text-fg hover:text-accent"
							>
								第 {question.number} 題
							</Link>
							<TypeBadge type={question.type} />
							{!question.correct && question.answer && (
								<span className="text-xs text-muted">有參考答案</span>
							)}
							{!filters.chapterId && (
								<span className="ml-auto text-xs text-faint">{question.chapterTitle}</span>
							)}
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
						<Link
							to={`${base}/questions/${question.id}`}
								state={backState}
							className="mt-auto self-start pt-3 text-sm font-medium text-accent hover:underline"
						>
							{question.correct ? "開始作答 →" : "查看題目 →"}
						</Link>
					</li>
				))}
			</ul>

			{questions.length === 0 && (
				<p className="mt-8 text-muted">找不到符合條件的題目。</p>
			)}

			<Pagination page={filters.page} pages={pageCount(total)} />
		</div>
	);
}
