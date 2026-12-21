import { Form, Link, redirect, useLocation } from "react-router";

import { FavoriteButton } from "../components/favorite-button";
import { Highlight } from "../components/highlight";
import { Markdown } from "../components/markdown";
import { Pagination } from "../components/pagination";
import { TypeBadge } from "../components/type-badge";
import type { BackState } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { latestResults } from "../lib/attempts.server";
import { favoriteRefs } from "../lib/favorites.server";
import { getUserId } from "../lib/auth.server";
import { requireCourse } from "../lib/course.server";
import { parseId } from "../lib/params";
import { pageCount, parsePage } from "../lib/pagination";
import { stripFigures } from "../lib/figure";
import { formatItemRef, itemUrl } from "../lib/items";
import { parseChoices } from "../lib/parse-choices";
import { listChapters, searchItems } from "../lib/queries.server";
import {
	isQuestionType,
	type ItemRef,
	type ListItem,
	type Question,
	QUESTION_TYPE_LABELS,
	QUESTION_TYPES,
} from "../lib/types";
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
		// ?status=wrong 只列曾經答錯過的題目(錯題本,答對後也保留);?status=favorite 只列收藏
		status: parseStatus(url.searchParams.get("status")),
		page: parsePage(url.searchParams.get("page")),
	};

	const userId = await getUserId(args);
	// 錯題本、收藏要知道是誰,未登入時先登入再回來
	if (filters.status && !userId) {
		throw redirect(`/sign-in?redirect_url=${encodeURIComponent(url.pathname + url.search)}`);
	}

	const [chapters, result] = await Promise.all([
		listChapters(db, course.id),
		searchItems(db, course.id, filters, {
			wrongBy: filters.status === "wrong" && userId ? userId : undefined,
			favoriteBy: filters.status === "favorite" && userId ? userId : undefined,
		}),
	]);

	// 登入時查這一頁每題最近一次作答的結果;未登入時為 null,列表就不顯示作答狀態。
	// 題組依子題的結果彙總
	const ids = result.items.flatMap((item) =>
		item.kind === "question" ? [item.question.id] : item.questions.map((q) => q.id),
	);
	const refs = result.items.map(itemRef);
	const [latest, favorites] = userId
		? await Promise.all([latestResults(db, userId, ids), favoriteRefs(db, userId, refs)])
		: [null, null];
	const items = result.items.map((item, i) => ({
		...item,
		status: latest ? itemStatus(itemQuestions(item), latest) : null,
		favorite: favorites?.has(formatItemRef(refs[i])) ?? false,
	}));

	return { course, chapters, filters, total: result.total, terms: result.terms, items, signedIn: Boolean(userId) };
}

export default function Questions({ loaderData }: Route.ComponentProps) {
	const { course, chapters, filters, items, total, terms, signedIn } = loaderData;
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
			<h1 className="mt-3 font-serif text-3xl font-bold text-fg">
				{filters.status ? STATUS_TITLES[filters.status] : (chapter?.title ?? "全部題目")}
			</h1>
			{filters.status && (
				<p className="mt-2 text-secondary">
					{STATUS_DESCRIPTIONS[filters.status]}
					{chapter && `範圍：${chapter.title}`}
				</p>
			)}

			{/* key 讓篩選條件改變(例如從頂部搜尋)時重設表單預設值 */}
			<Form
				key={`${filters.chapterId}|${filters.type}|${filters.status}|${filters.q}`}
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
				{/* 作答狀態要登入才有 */}
				{signedIn && (
					<select
						name="status"
						defaultValue={filters.status ?? ""}
						aria-label="作答狀態"
						className={fieldClass}
					>
						<option value="">全部狀態</option>
						<option value="wrong">曾答錯</option>
						<option value="favorite">已收藏</option>
					</select>
				)}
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

				{items.length > 0 ? (
					<ol className="divide-y divide-line">
						{items.map((item) => {
							const ref = itemRef(item);
							const head = item.kind === "question" ? item.question : item.group;
							const questions = itemQuestions(item);
							const types = [...new Set(questions.map((q) => q.type))];
							return (
								<li
									key={`${ref.kind}-${ref.id}`}
									className={`group relative grid gap-x-6 gap-y-2 px-4 py-5 sm:grid-cols-[5.5rem_1fr_auto] sm:px-5 ${rowHoverClass}`}
								>
									<Link
										to={itemUrl(course.slug, ref)}
										state={backState}
										className="font-serif text-lg font-bold text-fg after:absolute after:inset-0 group-hover:text-accent"
									>
										第 {head.number} 題
									</Link>
									<div className="min-w-0">
										<div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted">
											{item.kind === "group" && <span className="font-medium text-secondary">題組 · {questions.length} 小題</span>}
											{types.map((type) => (
												<TypeBadge key={type} type={type} />
											))}
											{item.kind === "question" && !item.question.correct && item.question.answer && <span>有參考答案</span>}
											{!filters.chapterId && <span>{head.chapterTitle}</span>}
										</div>
										<div className="mt-3 text-fg-soft">
											{terms.length > 0 ? (
												<Highlight text={stripFigures(searchText(item))} terms={terms} />
											) : (
												<Markdown>{stripFigures(previewText(item))}</Markdown>
											)}
										</div>
									</div>
									<div className="flex items-center gap-3 sm:flex-col sm:items-end sm:justify-between">
										<div className="flex items-center gap-2">
											{item.status && <AttemptStatus status={item.status} />}
											{/* 疊在整列連結上方,點星星不會進入題目 */}
											{signedIn && (
												<FavoriteButton item={ref} favorite={item.favorite} signedIn className="relative z-10" />
											)}
										</div>
										<span
											aria-hidden="true"
											className="ml-auto text-lg leading-none text-muted transition-transform duration-150 group-hover:translate-x-0.5 group-hover:text-fg motion-reduce:transition-none sm:ml-0"
										>
											→
										</span>
									</div>
								</li>
							);
						})}
					</ol>
				) : (
					<p className="px-4 py-10 text-center text-muted sm:px-5">
						{filters.status && !filters.chapterId && !filters.type && !filters.q
							? STATUS_EMPTY[filters.status]
							: "找不到符合條件的題目，換個章節、題型或關鍵字再試一次。"}
					</p>
				)}
			</section>

			<Pagination page={filters.page} pages={pageCount(total)} />
		</div>
	);
}

type ListStatus = "wrong" | "favorite";

function parseStatus(raw: string | null): ListStatus | undefined {
	return raw === "wrong" || raw === "favorite" ? raw : undefined;
}

const STATUS_TITLES: Record<ListStatus, string> = { wrong: "錯題本", favorite: "收藏" };
const STATUS_DESCRIPTIONS: Record<ListStatus, string> = {
	wrong: "曾經答錯過的題目，答對後也會保留在這裡。",
	favorite: "點星星收藏的題目，題組整組算一題。",
};
const STATUS_EMPTY: Record<ListStatus, string> = {
	wrong: "還沒有答錯過的題目。",
	favorite: "還沒有收藏題目，在題目頁或列表點星星就能收藏。",
};

function itemRef(item: ListItem): ItemRef {
	return item.kind === "question"
		? { kind: "question", id: item.question.id }
		: { kind: "group", id: item.group.id };
}

type AttemptStatusValue =
	| { kind: "correct" | "wrong" | "unattempted" }
	/** 題組只答了部分小題 */
	| { kind: "partial"; done: number; total: number };

function itemQuestions(item: ListItem): Question[] {
	return item.kind === "question" ? [item.question] : item.questions;
}

/** 列表預覽:選擇題只顯示題幹;題組顯示共用題幹 */
function previewText(item: ListItem) {
	if (item.kind === "group") return item.group.content;
	const { question } = item;
	return question.type === "choice" ? parseChoices(question.content).stem || question.content : question.content;
}

/** 搜尋摘要的來源:題幹、子題與詳解 */
function searchText(item: ListItem) {
	const parts = item.kind === "group" ? [item.group.content] : [];
	for (const q of itemQuestions(item)) parts.push(q.content, q.answer ?? "");
	return parts.join("\n");
}

/** 只有選擇題、是非題會記錄作答;問答題或沒有標準答案的題目不顯示狀態 */
function isRecordable(question: Question) {
	return question.type !== "essay" && question.correct !== null;
}

/**
 * 依最近一次作答決定狀態。題組:全部答過時,全對才算答對、有錯就算答錯;
 * 只答了部分小題時顯示進度。沒有可記錄的小題時回傳 null。
 */
function itemStatus(questions: Question[], latest: Map<number, boolean>): AttemptStatusValue | null {
	const recordable = questions.filter(isRecordable);
	if (recordable.length === 0) return null;
	const results = recordable.map((q) => latest.get(q.id));
	const done = results.filter((r) => r !== undefined).length;
	if (done === 0) return { kind: "unattempted" };
	if (done < recordable.length) return { kind: "partial", done, total: recordable.length };
	return { kind: results.every(Boolean) ? "correct" : "wrong" };
}

/** 依最近一次作答顯示狀態;對錯同時用符號和批改色區分 */
function AttemptStatus({ status }: { status: AttemptStatusValue }) {
	switch (status.kind) {
		case "unattempted":
			return <span className="shrink-0 text-xs text-muted">未作答</span>;
		case "partial":
			return (
				<span className="shrink-0 text-xs text-muted tabular-nums">
					已答 {status.done}/{status.total} 小題
				</span>
			);
		case "correct":
			return <span className="shrink-0 text-xs font-medium text-ok">✓ 已答對</span>;
		case "wrong":
			return <span className="shrink-0 text-xs font-medium text-pen">✕ 答錯</span>;
	}
}
