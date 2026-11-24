import { Show } from "@clerk/react-router";
import { Link } from "react-router";

import { attemptStatsByCourse } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { listCourses } from "../lib/queries.server";
import { type AttemptStats, correctRate } from "../lib/stats";
import type { Route } from "./+types/home";

export function meta() {
	return [
		{ title: "考古題庫" },
		{ name: "description", content: "資工課程考古題線上練習:依章節、題型與關鍵字刷題,立即看到詳解。" },
	];
}

export async function loader(args: Route.LoaderArgs) {
	const db = getAppEnv(args.context).DB;
	const userId = await getUserId(args);
	const [courses, statsMap] = await Promise.all([
		listCourses(db),
		userId ? attemptStatsByCourse(db, userId) : null,
	]);
	// 未登入時 stats 為 null,卡片就不顯示個人進度
	return {
		courses: courses.map((c) => ({ ...c, stats: statsMap ? (statsMap.get(c.id) ?? null) : null })),
		signedIn: userId !== null,
	};
}

const FEATURES = [
	{ title: "依章節與題型篩選", body: "選擇題、是非題、問答題分開練，也能只看某一章。" },
	{ title: "全文搜尋", body: "同時搜尋題目和詳解，命中的關鍵字會標示出來。" },
	{ title: "即時批改與詳解", body: "送出後立刻看到對錯、正解和完整詳解。" },
	{ title: "保存作答紀錄", body: "登入後自動記錄每次作答，隨時回顧答錯的題目。" },
];

export default function Home({ loaderData }: Route.ComponentProps) {
	const { courses, signedIn } = loaderData;

	return (
		<div>
			<section className="rounded-2xl border border-line bg-surface px-6 py-10 sm:px-10 sm:py-14">
				<h1 className="text-3xl font-bold text-fg sm:text-4xl">資工考古題，線上刷題</h1>
				<p className="mt-3 max-w-2xl text-secondary">
					依章節、題型與關鍵字練習歷屆考題，送出即看詳解。登入後會保存作答紀錄，方便回頭複習答錯的題目。
				</p>
				<div className="mt-6 flex flex-wrap gap-3">
					<a
						href="#courses"
						className="rounded-lg bg-inverse px-5 py-2.5 text-sm font-medium text-on-inverse hover:bg-inverse-hover"
					>
						開始刷題
					</a>
					<Show when="signed-in">
						<Link
							to="/history"
							className="rounded-lg border border-line-strong bg-surface px-5 py-2.5 text-sm font-medium text-fg-soft hover:bg-subtle"
						>
							查看作答紀錄
						</Link>
					</Show>
					<Show when="signed-out">
						<Link
							to="/sign-in"
							className="rounded-lg border border-line-strong bg-surface px-5 py-2.5 text-sm font-medium text-fg-soft hover:bg-subtle"
						>
							登入保存紀錄
						</Link>
					</Show>
				</div>
			</section>

			<section id="courses" className="mt-12 scroll-mt-24">
				<h2 className="text-2xl font-bold text-fg">課程</h2>
				<p className="mt-1 text-secondary">選一門課開始刷題。</p>

				{courses.length === 0 ? (
					<p className="mt-8 text-muted">目前還沒有課程。</p>
				) : (
					<ul className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
						{courses.map((c) => (
							<li
								key={c.id}
								className="flex flex-col rounded-xl border border-line bg-surface p-5 transition hover:border-accent-border hover:shadow-sm"
							>
								<Link to={`/${c.slug}`} className="block flex-1">
									<span className="text-lg font-semibold text-fg">{c.name}</span>
									{c.description && <p className="mt-1 text-sm text-secondary">{c.description}</p>}
									<p className="mt-3 text-sm text-muted">
										{c.chapters} 個章節 · {c.questions} 題
									</p>
								</Link>
								{signedIn && <CourseProgress slug={c.slug} stats={c.stats} />}
							</li>
						))}
					</ul>
				)}
			</section>

			<section className="mt-16">
				<h2 className="text-2xl font-bold text-fg">功能</h2>
				<ul className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
					{FEATURES.map((f) => (
						<li key={f.title} className="rounded-xl border border-line bg-surface p-5">
							<h3 className="font-semibold text-fg">{f.title}</h3>
							<p className="mt-1 text-sm text-secondary">{f.body}</p>
						</li>
					))}
				</ul>
			</section>
		</div>
	);
}

function CourseProgress({ slug, stats }: { slug: string; stats: AttemptStats | null }) {
	return (
		<div className="mt-4 flex items-center justify-between gap-2 border-t border-line pt-3 text-sm">
			<span className="text-muted">
				{stats ? `作答 ${stats.total} 次 · 正確率 ${correctRate(stats)}%` : "還沒有作答"}
			</span>
			{stats && (
				<Link to={`/${slug}/history`} className="shrink-0 font-medium text-accent hover:underline">
					作答紀錄 →
				</Link>
			)}
		</div>
	);
}
