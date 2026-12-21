import { Show, UserButton } from "@clerk/react-router";
import { Link, NavLink, Outlet, useLocation, useParams } from "react-router";

import { ThemeToggle } from "../components/theme-toggle";
import { buttonClass, tertiaryClass } from "../lib/ui";

/** 選中的項目用 2px 墨線底線標示,像在試卷上畫重點 */
const navClass = ({ isActive }: { isActive: boolean }) =>
	`inline-flex min-h-10 shrink-0 items-center border-b-2 text-sm font-medium transition-colors duration-150 motion-reduce:transition-none ${
		isActive ? "border-fg text-fg" : "border-transparent text-secondary hover:text-fg"
	}`;

export default function Layout() {
	const { course } = useParams();
	// 在課程底下時直接進該課程的紀錄,其他頁面進全站總覽
	const historyTo = course ? `/${course}/history` : "/history";
	// 收藏:課程底下進該課程的收藏列表,其他頁面進全站收藏總覽
	const favoritesTo = course ? `/${course}/questions?status=favorite` : "/favorites";
	// 課程收藏列表和一般題目列表同一個 pathname,NavLink 只比對 pathname,所以自己判斷:要帶 status=favorite 才算選中
	const location = useLocation();
	const favoritesActive = course
		? location.pathname === `/${course}/questions` &&
			new URLSearchParams(location.search).get("status") === "favorite"
		: location.pathname === "/favorites";

	return (
		<div className="flex min-h-screen flex-col">
			<header className="border-b border-line bg-page">
				{/* 手機上導覽換到第二列,避免和主題切換、登入擠在一起 */}
				<div className="mx-auto flex max-w-6xl flex-wrap items-center gap-x-8 px-4 py-2 sm:flex-nowrap sm:py-3 lg:px-8">
					<Link to="/" className="inline-flex min-h-10 shrink-0 items-center font-serif text-xl font-bold tracking-wide text-fg">
						考古題庫
					</Link>
					<nav aria-label="主選單" className="order-last flex w-full items-center gap-6 sm:order-none sm:w-auto">
						<NavLink to="/" end className={navClass}>
							課程
						</NavLink>
						<NavLink to={historyTo} className={navClass}>
							作答紀錄
						</NavLink>
						{/* 用 Link 自己判斷選中狀態:NavLink 會依 pathname 自動加 aria-current */}
						<Link
							to={favoritesTo}
							className={navClass({ isActive: favoritesActive })}
							aria-current={favoritesActive ? "page" : undefined}
						>
							收藏
						</Link>
					</nav>
					<div className="ml-auto flex items-center gap-3">
						<ThemeToggle />
						<Show when="signed-out">
							<Link to="/sign-in" className={buttonClass("secondary", "sm")}>
								登入
							</Link>
						</Show>
						<Show when="signed-in">
							<UserButton />
						</Show>
					</div>
				</div>
			</header>
			<main className="mx-auto w-full max-w-6xl flex-1 px-4 py-10 lg:px-8 lg:py-14">
				<Outlet />
			</main>
			<footer className="border-t border-line">
				<div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-x-6 gap-y-3 px-4 py-6 text-sm lg:px-8">
					<p className="text-muted">
						<span className="font-serif font-bold text-fg-soft">考古題庫</span>
						<span className="mx-2 text-line-strong" aria-hidden="true">|</span>
						資工課程歷屆考題線上練習
					</p>
					<nav aria-label="頁尾選單" className="flex gap-6">
						<Link to="/" className={tertiaryClass}>
							課程
						</Link>
						<Link to="/history" className={tertiaryClass}>
							作答紀錄
						</Link>
						<Link to="/favorites" className={tertiaryClass}>
							收藏
						</Link>
					</nav>
				</div>
			</footer>
		</div>
	);
}
