import { Show, UserButton } from "@clerk/react-router";
import { Link, NavLink, Outlet, useParams } from "react-router";

import { ThemeToggle } from "../components/theme-toggle";
import { buttonClass } from "../lib/ui";

const navClass = ({ isActive }: { isActive: boolean }) =>
	`shrink-0 border-b-2 py-1 text-sm font-medium ${
		isActive ? "border-fg text-fg" : "border-transparent text-secondary hover:text-fg"
	}`;

export default function Layout() {
	const { course } = useParams();
	// 在課程底下時直接進該課程的紀錄,其他頁面進全站總覽
	const historyTo = course ? `/${course}/history` : "/history";

	return (
		<div className="flex min-h-screen flex-col">
			<header className="border-b border-line">
				<div className="mx-auto flex max-w-6xl items-center gap-x-6 gap-y-2 px-4 py-4 lg:px-8">
					<Link to="/" className="shrink-0 font-serif text-xl font-bold tracking-wide text-fg">
						考古題庫
					</Link>
					<nav aria-label="主選單" className="flex items-center gap-5">
						<NavLink to="/" end className={navClass}>
							課程
						</NavLink>
						<NavLink to={historyTo} className={navClass}>
							作答紀錄
						</NavLink>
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
				<div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-2 px-4 py-6 text-sm text-muted lg:px-8">
					<span>考古題庫，資工課程歷屆考題線上練習</span>
					<nav aria-label="頁尾選單" className="flex gap-5">
						<Link to="/" className="hover:text-fg">
							課程
						</Link>
						<Link to="/history" className="hover:text-fg">
							作答紀錄
						</Link>
					</nav>
				</div>
			</footer>
		</div>
	);
}
