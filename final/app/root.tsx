import { zhTW } from "@clerk/localizations/zh-TW";
import { ClerkProvider } from "@clerk/react-router";
import { rootAuthLoader } from "@clerk/react-router/server";
import {
	Links,
	Meta,
	Outlet,
	Scripts,
	ScrollRestoration,
} from "react-router";

import type { Route } from "./+types/root";
import "katex/dist/katex.min.css";
import "./app.css";
import { ErrorContent } from "./components/error-content";
import { clerkAppearance } from "./lib/clerk-appearance";
import { clerkAuthMiddleware } from "./lib/clerk.server";
import { THEME_INIT_SCRIPT } from "./lib/theme";

// Clerk 的 getAuth / rootAuthLoader 都要先經過這個 middleware
export const middleware: Route.MiddlewareFunction[] = [clerkAuthMiddleware];

// 把登入狀態傳給前端的 ClerkProvider
export const loader = (args: Route.LoaderArgs) => rootAuthLoader(args);

export const links: Route.LinksFunction = () => [
	{ rel: "icon", href: "/favicon.svg", type: "image/svg+xml" },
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

/** layout 以外的錯誤(例如 root loader 失敗)才會到這裡,這時沒有頁首與頁尾 */
export function ErrorBoundary({ error }: Route.ErrorBoundaryProps) {
	return (
		<main className="mx-auto max-w-6xl px-4 py-16 lg:px-8">
			<ErrorContent error={error} />
		</main>
	);
}
