import { zhTW } from "@clerk/localizations/zh-TW";
import { ClerkProvider } from "@clerk/react-router";
import { rootAuthLoader } from "@clerk/react-router/server";
import {
	isRouteErrorResponse,
	Link,
	Links,
	Meta,
	Outlet,
	Scripts,
	ScrollRestoration,
} from "react-router";

import type { Route } from "./+types/root";
import "katex/dist/katex.min.css";
import "./app.css";
import { clerkAppearance } from "./lib/clerk-appearance";
import { clerkAuthMiddleware } from "./lib/clerk.server";
import { THEME_INIT_SCRIPT } from "./lib/theme";
import { buttonClass } from "./lib/ui";

// Clerk 的 getAuth / rootAuthLoader 都要先經過這個 middleware
export const middleware: Route.MiddlewareFunction[] = [clerkAuthMiddleware];

// 把登入狀態傳給前端的 ClerkProvider
export const loader = (args: Route.LoaderArgs) => rootAuthLoader(args);

export const links: Route.LinksFunction = () => [
	{ rel: "preconnect", href: "https://fonts.googleapis.com" },
	{ rel: "preconnect", href: "https://fonts.gstatic.com", crossOrigin: "anonymous" },
	{
		rel: "stylesheet",
		href: "https://fonts.googleapis.com/css2?family=Noto+Sans+TC:wght@400;500;700&family=Noto+Serif+TC:wght@500;700&display=swap",
	},
];

export function Layout({ children }: { children: React.ReactNode }) {
	return (
		// inline script 會在 hydration 前改 <html> 的 class
		<html lang="zh-Hant" suppressHydrationWarning>
			<head>
				<meta charSet="utf-8" />
				<meta name="viewport" content="width=device-width, initial-scale=1" />
				<script dangerouslySetInnerHTML={{ __html: THEME_INIT_SCRIPT }} />
				<Meta />
				<Links />
			</head>
			<body>
				{children}
				<ScrollRestoration />
				<Scripts />
			</body>
		</html>
	);
}

export default function App({ loaderData }: Route.ComponentProps) {
	return (
		<ClerkProvider
			loaderData={loaderData}
			localization={zhTW}
			appearance={clerkAppearance}
			signInUrl="/sign-in"
			signUpUrl="/sign-up"
		>
			<Outlet />
		</ClerkProvider>
	);
}

export function ErrorBoundary({ error }: Route.ErrorBoundaryProps) {
	let message = "發生錯誤";
	let details = "頁面載入時發生未預期的錯誤。";
	let stack: string | undefined;

	if (isRouteErrorResponse(error)) {
		message = error.status === 404 ? "404" : "錯誤";
		details =
			error.status === 404
				? typeof error.data === "string" ? error.data : "找不到這個頁面。"
				: error.statusText || details;
	} else if (import.meta.env.DEV && error instanceof Error) {
		details = error.message;
		stack = error.stack;
	}

	return (
		<main className="mx-auto max-w-3xl p-6 pt-16">
			<h1 className="font-serif text-3xl font-bold text-fg">{message}</h1>
			<p className="mt-2 text-secondary">{details}</p>
			<Link to="/" className={`mt-6 inline-block ${buttonClass("secondary")}`}>
				回首頁
			</Link>
			{stack && (
				<pre className="mt-6 w-full overflow-x-auto rounded-sheet border border-line bg-subtle p-4 text-sm">
					<code>{stack}</code>
				</pre>
			)}
		</main>
	);
}
