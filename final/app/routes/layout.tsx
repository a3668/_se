import { Show, UserButton } from "@clerk/react-router";
import { Link, NavLink, Outlet, useParams } from "react-router";

import { ThemeToggle } from "../components/theme-toggle";

const navClass = ({ isActive }: { isActive: boolean }) =>
	`shrink-0 rounded-md px-2.5 py-1.5 text-sm font-medium transition ${
		isActive ? "bg-subtle text-fg" : "text-fg-soft hover:text-accent"
	}`;

export default function Layout() {
	const { course } = useParams();
	// 在課程底下時直接進該課程的紀錄,其他頁面進全站總覽
	const historyTo = course ? `/${course}/history` : "/history";

	return (
		<div className="flex min-h-screen flex-col">
			<header className="sticky top-0 z-10 border-b border-line bg-surface/90 backdrop-blur">
				<div className="mx-auto flex max-w-7xl items-center gap-4 px-4 py-3 lg:px-8">
					<Link to="/" className="shrink-0 text-lg font-bold text-fg">
						考古題庫
					</Link>
					<nav aria-label="主選單" className="flex items-center gap-1">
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
							<Link
								to="/sign-in"
								className="shrink-0 rounded-lg border border-line-strong bg-surface px-3 py-1.5 text-sm font-medium text-fg-soft hover:bg-subtle"
							>
								登入
							</Link>
						</Show>
						<Show when="signed-in">
							<UserButton />
						</Show>
					</div>
				</div>
			</header>
			<main className="mx-auto w-full max-w-7xl flex-1 px-4 py-8 lg:px-8 lg:py-10">
				<Outlet />
			</main>
			<footer className="border-t border-line">
				<div className="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-2 px-4 py-6 text-sm text-muted lg:px-8">
					<span>考古題庫 · 資工課程考古題線上練習</span>
					<nav aria-label="頁尾選單" className="flex gap-4">
						<Link to="/" className="hover:text-accent">
							課程
						</Link>
						<Link to="/history" className="hover:text-accent">
							作答紀錄
						</Link>
					</nav>
				</div>
			</footer>
		</div>
	);
}
