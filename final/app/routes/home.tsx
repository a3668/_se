import { Show } from "@clerk/react-router";
import { Link } from "react-router";

import { attemptStatsByCourse } from "../lib/attempts.server";
import { getUserId } from "../lib/auth.server";
import { getAppEnv } from "../lib/cloudflare-context";
import { listCourses } from "../lib/queries.server";
import { type AttemptStats, correctRate } from "../lib/stats";
import { buttonClass, linkClass } from "../lib/ui";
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

export default function Home({ loaderData }: Route.ComponentProps) {
	const { courses, signedIn } = loaderData;

	return (
		<div>
			<section className="max-w-3xl">
				<h1 className="font-serif text-4xl font-bold text-fg sm:text-[3.05rem] sm:leading-[1.15]">
					資工考古題線上練習
				</h1>
				<p className="mt-5 max-w-[36em] text-lg leading-relaxed text-secondary">
					依章節、題型或關鍵字找題目。選擇題和是非題送出就批改，並附上詳解；問答題可以展開參考答案。登入後會保存每次作答，方便回頭複習答錯的題目。
				</p>
				<div className="mt-6">
					<Show when="signed-in">
						<Link to="/history" className={buttonClass("secondary")}>
							查看作答紀錄
						</Link>
					</Show>
					<Show when="signed-out">
						<Link to="/sign-in" className={buttonClass("secondary")}>
							登入以保存作答紀錄
						</Link>
					</Show>
				</div>
			</section>

			<section className="mt-16">
				<h2 className="font-serif text-2xl font-bold text-fg">選一門課開始</h2>

				{courses.length === 0 ? (
					<p className="mt-6 text-muted">目前還沒有課程。</p>
				) : (
					<ul className="mt-6 grid gap-6 md:grid-cols-2">
						{courses.map((c) => (
							// 每門課像一份試卷的封面:上緣一條粗墨線
							<li
								key={c.id}
								className="flex flex-col rounded-[2px] border border-t-[3px] border-line border-t-fg bg-surface"
							>
								<Link to={`/${c.slug}`} className="group block flex-1 p-6 sm:p-7">
									<span className="font-serif text-2xl font-bold text-fg group-hover:text-accent">
										{c.name}
									</span>
									{c.description && <p className="mt-2 text-secondary">{c.description}</p>}
									<p className="mt-4 text-sm text-muted">
										{c.chapters} 個章節，{c.questions} 題
									</p>
								</Link>
								{signedIn && <CourseProgress slug={c.slug} stats={c.stats} />}
							</li>
						))}
					</ul>
				)}
			</section>
		</div>
	);
}

function CourseProgress({ slug, stats }: { slug: string; stats: AttemptStats | null }) {
	return (
		<div className="flex flex-wrap items-center justify-between gap-2 border-t border-dashed border-line px-6 py-3 text-sm sm:px-7">
			<span className="text-secondary">
				{stats ? `作答 ${stats.total} 次，正確率 ${correctRate(stats)}%` : "還沒有作答"}
			</span>
			{stats && (
				<Link to={`/${slug}/history`} className={linkClass}>
					作答紀錄
				</Link>
			)}
		</div>
	);
}
