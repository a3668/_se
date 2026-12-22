import { data, Link, redirect, useLocation, useSearchParams } from "react-router";

import { AnswerReveal } from "../components/answer-reveal";
import { FavoriteButton } from "../components/favorite-button";
import { useAttemptRecorder } from "../components/attempt-recorder";
import { ItemNav } from "../components/item-nav";
import { Markdown } from "../components/markdown";
import { Quiz } from "../components/quiz";
import { TypeBadge } from "../components/type-badge";
import { loadAdjacent } from "../lib/adjacent.server";
import { getUserId } from "../lib/auth.server";
import { readBackTo } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { isFavorite } from "../lib/favorites.server";
import { sourceBackTo, parseItemSource } from "../lib/item-source";
import { itemUrl } from "../lib/items";
import { listUrl } from "../lib/list-scope";
import { parseId } from "../lib/params";
import { getQuestion } from "../lib/queries.server";
import { getQuiz } from "../lib/quiz";
import { submitAttempt } from "../lib/submit-attempt.server";
import { backLinkClass, sheetClass, tertiaryClass } from "../lib/ui";
import type { Route } from "./+types/question";

export function meta({ data }: Route.MetaArgs) {
	if (!data) return [{ title: "找不到題目 | 考古題庫" }];
	return [{ title: `第 ${data.question.number} 題 · ${data.course.name} | 考古題庫` }];
}

export async function loader(args: Route.LoaderArgs) {
	const { context, params, request } = args;
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const id = parseId(params.id);
	const question = id ? await getQuestion(db, course.id, id) : null;
	if (!question) throw data("找不到題目", { status: 404 });

	// 題組的子題不單獨作答,轉到題組頁(保留 from=random 等參數)
	const url = new URL(request.url);
	if (question.groupId) {
		throw redirect(`${itemUrl(course.slug, { kind: "group", id: question.groupId })}${url.search}`);
	}

	const userId = await getUserId(args);
	const ref = { kind: "question" as const, id: question.id };
	const [adjacent, favorite] = await Promise.all([
		loadAdjacent(db, course.id, userId, url.searchParams, {
			ref,
			chapterId: question.chapterId,
			number: question.number,
			firstId: question.id,
		}),
		userId ? isFavorite(db, userId, ref) : false,
	]);
	return { course, question, ...adjacent, signedIn: userId !== null, favorite };
}

/** 記錄一次作答。前端只送選了哪些選項,對錯由伺服器重新判斷,避免偽造 */
export async function action(args: Route.ActionArgs) {
	const { context, params, request } = args;
	const userId = await getUserId(args);
	if (!userId) return data({ ok: false as const, error: "請先登入" }, { status: 401 });

	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const id = parseId(params.id);
	const question = id ? await getQuestion(db, course.id, id) : null;
	if (!question) throw data("找不到題目", { status: 404 });

	return submitAttempt(db, userId, question, await request.formData());
}

export default function Question({ loaderData }: Route.ComponentProps) {
	const { course, question, prev, next, list, signedIn, favorite } = loaderData;
	const [searchParams] = useSearchParams();
	const base = `/${course.slug}`;
	const chapterUrl = `${base}/questions?chapter=${question.chapterId}`;
	const quiz = getQuiz(question);

	// 從列表點進來時回到原本的列表;從錯題或收藏抽題時回到那個範圍的入口;
	// 直接開啟帶有清單範圍的網址時回到那份清單;其餘回到本章列表
	const location = useLocation();
	const backTo = readBackTo(location.state)
		?? sourceBackTo(course.slug, parseItemSource(searchParams.get("source")))
		?? (list ? listUrl(course.slug, list) : chapterUrl);
	const recorder = useAttemptRecorder(signedIn);

	return (
		<article>
			<div className="flex flex-wrap items-center gap-x-5 gap-y-2 text-sm">
				<Link to={backTo} className={backLinkClass}>
					← 返回列表
				</Link>
				<nav aria-label="麵包屑" className="flex flex-wrap gap-1.5 text-muted">
					<Link to={base} className={tertiaryClass}>{course.name}</Link>
					<span aria-hidden="true">/</span>
					<Link to={chapterUrl} className={tertiaryClass}>{question.chapterTitle}</Link>
				</nav>
			</div>

			<div className="mt-4 flex flex-wrap items-center gap-3">
				<h1 className="font-serif text-3xl font-bold text-fg">第 {question.number} 題</h1>
				<TypeBadge type={question.type} />
				<FavoriteButton item={{ kind: "question", id: question.id }} favorite={favorite} signedIn={signedIn} />
			</div>

			{/* 電腦版左右兩欄:左邊卷面(捲動時固定),右邊作答區 */}
			<div className="mt-8 grid gap-8 lg:grid-cols-2 lg:items-start lg:gap-12">
				<section className={`${sheetClass} text-body lg:sticky lg:top-6`}>
					<Markdown>{quiz ? quiz.stem : question.content}</Markdown>
				</section>

				{quiz ? (
					// key 讓切換題目時重設作答狀態
					<Quiz
						key={question.id}
						options={quiz.options}
						correct={quiz.correct}
						explanation={question.answer}
						formatAnswer={quiz.formatAnswer}
						onSubmit={recorder.record}
						status={recorder.status}
					/>
				) : (
					<AnswerReveal key={question.id} answer={question.answer} />
				)}
			</div>

			<ItemNav
				courseSlug={course.slug}
				current={{ kind: "question", id: question.id }}
				prev={prev}
				next={next}
				list={list}
				backTo={backTo}
				searchParams={searchParams}
			/>
		</article>
	);
}
