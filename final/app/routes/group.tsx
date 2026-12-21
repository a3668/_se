import { useEffect, useRef, useState } from "react";
import { data, Link, useLocation, useSearchParams } from "react-router";

import { AnswerReveal } from "../components/answer-reveal";
import { FavoriteButton } from "../components/favorite-button";
import { useAttemptRecorder } from "../components/attempt-recorder";
import { ItemNav } from "../components/item-nav";
import { Markdown } from "../components/markdown";
import { Quiz } from "../components/quiz";
import { TypeBadge } from "../components/type-badge";
import { getUserId } from "../lib/auth.server";
import { readBackTo } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { isFavorite } from "../lib/favorites.server";
import { sourceBackTo, parseItemSource } from "../lib/item-source";
import { parseId } from "../lib/params";
import { getAdjacentItems, getGroup } from "../lib/queries.server";
import { getQuiz } from "../lib/quiz";
import { submitAttempt } from "../lib/submit-attempt.server";
import type { Question } from "../lib/types";
import { backLinkClass, sheetClass, tertiaryClass } from "../lib/ui";
import type { Route } from "./+types/group";

export function meta({ data }: Route.MetaArgs) {
	if (!data) return [{ title: "找不到題目 | 考古題庫" }];
	return [{ title: `第 ${data.group.number} 題（題組）· ${data.course.name} | 考古題庫` }];
}

export async function loader(args: Route.LoaderArgs) {
	const { context, params } = args;
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const id = parseId(params.id);
	const found = id ? await getGroup(db, course.id, id) : null;
	if (!found || found.questions.length === 0) throw data("找不到題目", { status: 404 });

	const { group, questions } = found;
	const firstId = Math.min(...questions.map((q) => q.id));
	const [adjacent, userId] = await Promise.all([
		getAdjacentItems(db, group.chapterId, { number: group.number, firstId }),
		getUserId(args),
	]);
	const favorite = userId ? await isFavorite(db, userId, { kind: "group", id: group.id }) : false;
	return { course, group, questions, ...adjacent, signedIn: userId !== null, favorite };
}

/** 記錄題組中某一個子題的作答;questionId 必須屬於這個題組 */
export async function action(args: Route.ActionArgs) {
	const { context, params, request } = args;
	const userId = await getUserId(args);
	if (!userId) return data({ ok: false as const, error: "請先登入" }, { status: 401 });

	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const id = parseId(params.id);
	const found = id ? await getGroup(db, course.id, id) : null;
	if (!found) throw data("找不到題目", { status: 404 });

	const formData = await request.formData();
	const questionId = parseId(String(formData.get("questionId") ?? ""));
	const question = found.questions.find((q) => q.id === questionId);
	if (!question) return data({ ok: false as const, error: "找不到這個小題" }, { status: 400 });

	return submitAttempt(db, userId, question, formData);
}

export default function Group({ loaderData }: Route.ComponentProps) {
	const { course, group, questions, prev, next, signedIn, favorite } = loaderData;
	const [searchParams] = useSearchParams();
	const base = `/${course.slug}`;
	const chapterUrl = `${base}/questions?chapter=${group.chapterId}`;
	const location = useLocation();
	// 同題目頁:原本的列表 → 抽題範圍的入口 → 本章列表
	const backTo = readBackTo(location.state)
		?? sourceBackTo(course.slug, parseItemSource(searchParams.get("source")))
		?? chapterUrl;

	return (
		<article>
			<div className="flex flex-wrap items-center gap-x-5 gap-y-2 text-sm">
				<Link to={backTo} className={backLinkClass}>
					← 返回列表
				</Link>
				<nav aria-label="麵包屑" className="flex flex-wrap gap-1.5 text-muted">
					<Link to={base} className={tertiaryClass}>{course.name}</Link>
					<span aria-hidden="true">/</span>
					<Link to={chapterUrl} className={tertiaryClass}>{group.chapterTitle}</Link>
				</nav>
			</div>

			<div className="mt-4 flex flex-wrap items-center gap-3">
				<h1 className="font-serif text-3xl font-bold text-fg">第 {group.number} 題</h1>
				<span className="inline-flex shrink-0 items-center rounded-sheet border border-line-strong px-1.5 font-sans text-xs text-secondary">
					題組 · {questions.length} 小題
				</span>
				{/* 題組整組算一個收藏 */}
				<FavoriteButton item={{ kind: "group", id: group.id }} favorite={favorite} signedIn={signedIn} />
			</div>

			{/* 電腦版左右兩欄:左邊共用題幹(捲動時固定),右邊依序作答的小題 */}
			<div className="mt-8 grid gap-8 lg:grid-cols-2 lg:items-start lg:gap-12">
				<section className={`${sheetClass} text-body lg:sticky lg:top-6 lg:max-h-[calc(100vh-3rem)] lg:overflow-y-auto`}>
					<Markdown>{group.content}</Markdown>
				</section>

				{/* key 讓切換題組時重設解鎖進度 */}
				<SubQuestions key={group.id} questions={questions} signedIn={signedIn} />
			</div>

			<ItemNav
				courseSlug={course.slug}
				current={{ kind: "group", id: group.id }}
				prev={prev}
				next={next}
				backTo={backTo}
				searchParams={searchParams}
			/>
		</article>
	);
}

/**
 * 逐題解鎖:一開始只顯示第 1 小題,送出答案(問答題為展開參考答案)後才出現下一小題,
 * 避免前一小題的詳解提前透露後面的答案。
 */
function SubQuestions({ questions, signedIn }: { questions: Question[]; signedIn: boolean }) {
	const [unlocked, setUnlocked] = useState(1);
	const headings = useRef<(HTMLHeadingElement | null)[]>([]);
	const advanced = useRef(false);

	// 新解鎖的小題把焦點移到標題,鍵盤與螢幕閱讀器使用者知道下一題出現了
	useEffect(() => {
		if (!advanced.current) return;
		headings.current[unlocked - 1]?.focus();
	}, [unlocked]);

	function complete(index: number) {
		if (index + 1 < unlocked) return;
		advanced.current = true;
		setUnlocked((n) => Math.min(questions.length, Math.max(n, index + 2)));
	}

	const remaining = questions.length - unlocked;
	return (
		<div className="space-y-10">
			{questions.slice(0, unlocked).map((question, index) => (
				<section key={question.id} aria-labelledby={`sub-${question.id}`}>
					<div className="flex items-center gap-3 border-b border-line pb-2">
						<h2
							id={`sub-${question.id}`}
							ref={(el) => {
								headings.current[index] = el;
							}}
							tabIndex={-1}
							className="font-serif text-xl font-bold text-fg focus:outline-none"
						>
							第 {index + 1} 小題
						</h2>
						<TypeBadge type={question.type} />
					</div>
					<SubQuestion question={question} signedIn={signedIn} onComplete={() => complete(index)} />
				</section>
			))}

			{remaining > 0 ? (
				<p className="rounded-sheet border border-dashed border-line-strong px-4 py-3 text-sm text-muted">
					還有 {remaining} 小題，完成第 {unlocked} 小題後顯示下一題。
				</p>
			) : (
				questions.length > 1 && <p className="text-sm text-muted">這個題組的 {questions.length} 小題都已顯示。</p>
			)}
		</div>
	);
}

function SubQuestion({
	question,
	signedIn,
	onComplete,
}: {
	question: Question;
	signedIn: boolean;
	onComplete: () => void;
}) {
	const quiz = getQuiz(question);
	const recorder = useAttemptRecorder(signedIn, question.id);
	const stem = quiz ? quiz.stem : question.content;

	return (
		<div className="mt-4 space-y-5">
			{stem && (
				<div className="text-body">
					<Markdown>{stem}</Markdown>
				</div>
			)}
			{quiz ? (
				<Quiz
					options={quiz.options}
					correct={quiz.correct}
					explanation={question.answer}
					formatAnswer={quiz.formatAnswer}
					onSubmit={(selected) => {
						recorder.record(selected);
						onComplete();
					}}
					status={recorder.status}
				/>
			) : (
				<AnswerReveal answer={question.answer} onReveal={onComplete} />
			)}
		</div>
	);
}
