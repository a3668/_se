import { Show, UserButton } from "@clerk/react-router";
import { Form, Link, Outlet, useParams, useSearchParams } from "react-router";

import { ThemeToggle } from "../components/theme-toggle";

export default function Layout() {
	const { course } = useParams();
	const [searchParams] = useSearchParams();

	return (
		<div className="min-h-screen">
			<header className="sticky top-0 z-10 border-b border-line bg-surface/90 backdrop-blur">
				<div className="mx-auto flex max-w-7xl items-center gap-4 px-4 py-3 lg:px-8">
					<Link to="/" className="shrink-0 text-lg font-bold text-fg">
						考古題庫
					</Link>
					<div className="ml-auto flex min-w-0 flex-1 items-center justify-end gap-3">
						{course && (
							<Form action={`/${course}/questions`} className="w-full max-w-md">
								<input
									type="search"
									name="q"
									defaultValue={searchParams.get("q") ?? ""}
									placeholder="搜尋題目或詳解…"
									aria-label="搜尋題目"
									className="w-full rounded-lg border border-line-strong bg-surface px-3 py-1.5 text-sm outline-none focus:border-primary focus:ring-2 focus:ring-accent-ring"
								/>
							</Form>
						)}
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
			<main className="mx-auto max-w-7xl px-4 py-8 lg:px-8 lg:py-10">
				<Outlet />
			</main>
		</div>
	);
}
