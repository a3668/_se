import { data, Link, useFetcher, useLocation, useSearchParams } from "react-router";

import { Markdown } from "../components/markdown";
import { Quiz, TRUE_FALSE_OPTIONS } from "../components/quiz";
import { TypeBadge } from "../components/type-badge";
import { recordAttempt } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import { readBackTo, type BackState } from "../lib/back-link";
import { getAppEnv } from "../lib/cloudflare-context";
import { requireCourse } from "../lib/course.server";
import { answerKeys, isCorrect } from "../lib/grading";
import { parseId } from "../lib/params";
import { parseChoices } from "../lib/parse-choices";
import { getAdjacentQuestions, getQuestion } from "../lib/queries.server";
import type { Question as QuestionData } from "../lib/types";
import { backLinkClass, buttonClass, linkClass } from "../lib/ui";
import type { Route } from "./+types/question";

export function meta({ data }: Route.MetaArgs) {
	if (!data) return [{ title: "找不到題目 | 考古題庫" }];
	return [{ title: `第 ${data.question.number} 題 · ${data.course.name} | 考古題庫` }];
}

export async function loader(args: Route.LoaderArgs) {
	const { context, params } = args;
	const db = getAppEnv(context).DB;
	const course = await requireCourse(db, params.course);
	const id = parseId(params.id);
	const question = id ? await getQuestion(db, course.id, id) : null;
	if (!question) throw data("找不到題目", { status: 404 });

	const [adjacent, userId] = await Promise.all([getAdjacentQuestions(db, question), getUserId(args)]);
	return { course, question, ...adjacent, signedIn: userId !== null };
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

	const quiz = getQuiz(question);
	if (!quiz) return data({ ok: false as const, error: "這題不能線上作答" }, { status: 400 });

	const formData = await request.formData();
	const selected = [...new Set(formData.getAll("selected").map(String))].sort();
	const validKeys = new Set(quiz.options.map((o) => o.key));
	const multiple = answerKeys(quiz.correct).size > 1;
	if (
		selected.length === 0 ||
		(!multiple && selected.length > 1) ||
		!selected.every((key) => validKeys.has(key))
	) {
		return data({ ok: false as const, error: "選項不正確" }, { status: 400 });
	}

	try {
		await recordAttempt(db, {
			userId,
			questionId: question.id,
			selected: selected.join(""),
			isCorrect: isCorrect(selected, quiz.correct),
		});
	} catch (error) {
		// 寫入失敗只影響紀錄,不要讓整頁變成錯誤畫面
		console.error("recordAttempt failed", error);
		return data({ ok: false as const, error: "伺服器暫時無法儲存" }, { status: 500 });
	}
	return { ok: true as const };
}

export default function Question({ loaderData }: Route.ComponentProps) {
	const { course, question, prev, next, signedIn } = loaderData;
	const [searchParams] = useSearchParams();
	const base = `/${course.slug}`;
	const chapterUrl = `${base}/questions?chapter=${question.chapterId}`;
	const quiz = getQuiz(question);

	// 從列表點進來時回到原本的列表;直接開啟或隨機抽題時回到本章列表
	const location = useLocation();
	const backTo = readBackTo(location.state) ?? chapterUrl;
	// 上一題、下一題沿用同一個返回目標
	const backState: BackState = { backTo };

	// 從「隨機一題」進來時,主要按鈕改成再抽一題(沿用原本的章節範圍)
	const fromRandom = searchParams.get("from") === "random";
	const randomChapter = parseId(searchParams.get("chapter"));
	const randomUrl = `${base}/random?exclude=${question.id}${randomChapter ? `&chapter=${randomChapter}` : ""}`;

	// 登入時在背景把作答送給 action 記錄;對錯仍由 Quiz 立即顯示,不等伺服器
	const fetcher = useFetcher<typeof action>();
	function recordAnswer(selected: string[]) {
		if (!signedIn) return;
		const formData = new FormData();
		for (const key of selected) formData.append("selected", key);
		fetcher.submit(formData, { method: "post" });
	}
	const signInUrl = `/sign-in?redirect_url=${encodeURIComponent(location.pathname + location.search)}`;
	const recordStatus = !signedIn ? (
		<Link to={signInUrl} className={linkClass}>
			登入後可保存作答紀錄
		</Link>
	) : fetcher.state !== "idle" ? (
		<span className="text-muted">記錄中…</span>
	) : fetcher.data?.ok ? (
		<span className="text-muted">已記錄到作答紀錄</span>
	) : fetcher.data ? (
		<span className="font-medium text-fg">記錄失敗：{fetcher.data.error}</span>
	) : null;

	return (
		<article>
			<div className="flex flex-wrap items-center gap-x-5 gap-y-2 text-sm">
				<Link to={backTo} className={backLinkClass}>
					← 返回列表
				</Link>
				<nav aria-label="麵包屑" className="flex flex-wrap gap-1.5 text-muted">
					<Link to={base} className="hover:text-fg">{course.name}</Link>
					<span aria-hidden="true">/</span>
					<Link to={chapterUrl} className="hover:text-fg">{question.chapterTitle}</Link>
				</nav>
			</div>

			<div className="mt-4 flex items-center gap-3">
				<h1 className="font-serif text-3xl font-bold text-fg">第 {question.number} 題</h1>
				<TypeBadge type={question.type} />
			</div>

			{/* 電腦版左右兩欄:左邊卷面(捲動時固定),右邊作答區 */}
			<div className="mt-8 grid gap-8 lg:grid-cols-2 lg:items-start lg:gap-12">
				<section className="rounded-[2px] border border-line bg-surface p-6 text-body sm:p-8 lg:sticky lg:top-6">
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
						onSubmit={recordAnswer}
						status={recordStatus}
					/>
				) : (
					<AnswerReveal key={question.id} answer={question.answer} />
				)}
			</div>

			<nav
				aria-label="上一題與下一題"
				className="mt-12 flex flex-wrap items-center justify-between gap-3 border-t border-line pt-6 text-sm"
			>
				{prev ? (
					<Link to={`${base}/questions/${prev.id}`} state={backState} className="font-medium text-fg-soft hover:text-fg">
						← 上一題：第 {prev.number} 題
					</Link>
				) : (
					<span />
				)}
				{fromRandom ? (
					<Link to={randomUrl} className={buttonClass("primary")}>
						再抽一題
					</Link>
				) : next ? (
					<Link to={`${base}/questions/${next.id}`} state={backState} className={buttonClass("primary")}>
						下一題：第 {next.number} 題
					</Link>
				) : (
					<Link to={backTo} className={buttonClass("secondary")}>
						本章已作答完，返回題目列表
					</Link>
				)}
			</nav>
		</article>
	);
}

/** 決定這題能否線上作答;問答題或缺少標準答案時回傳 null */
function getQuiz(question: QuestionData) {
	if (!question.correct) return null;

	if (question.type === "truefalse") {
		return {
			stem: question.content,
			options: TRUE_FALSE_OPTIONS,
			correct: question.correct,
			formatAnswer: (keys: string[]) => (keys[0] === "T" ? "○ 對" : "✕ 錯"),
		};
	}

	if (question.type === "choice") {
		const { stem, options } = parseChoices(question.content);
		if (options.length < 2) return null;
		return { stem, options, correct: question.correct, formatAnswer: undefined };
	}

	return null;
}

/** 問答題:展開後顯示在卷面下方的參考答案,用正解的綠色標示 */
function AnswerReveal({ answer }: { answer: string | null }) {
	return (
		<details className="group">
			<summary className={`cursor-pointer select-none list-none [&::-webkit-details-marker]:hidden ${buttonClass("secondary")}`}>
				<span className="group-open:hidden">查看參考答案</span>
				<span className="hidden group-open:inline">收起參考答案</span>
			</summary>
			<div className="mt-5 border-t-2 border-ok pt-5 text-fg-soft">
				<h2 className="mb-2 font-serif text-lg font-bold text-fg">參考答案</h2>
				{answer ? <Markdown>{answer}</Markdown> : <p className="text-muted">答案尚未提供。</p>}
			</div>
		</details>
	);
}
