import { isRouteErrorResponse, Link } from "react-router";

import { buttonClass } from "../lib/ui";

/** 錯誤頁的內容;layout 與 root 的 ErrorBoundary 共用 */
export function ErrorContent({ error }: { error: unknown }) {
	let message = "發生錯誤";
	let details = "頁面載入時發生未預期的錯誤。";
	let stack: string | undefined;

	if (isRouteErrorResponse(error)) {
		message = error.status === 404 ? "404" : "錯誤";
		details =
			error.status === 404
				? typeof error.data === "string" && error.data ? error.data : "找不到這個頁面。"
				: error.statusText || details;
	} else if (import.meta.env.DEV && error instanceof Error) {
		details = error.message;
		stack = error.stack;
	}

	return (
		<div>
			<h1 className="font-serif text-3xl font-bold text-fg">{message}</h1>
			<p className="mt-2 text-secondary">{details}</p>
			<Link to="/" className={`mt-6 ${buttonClass("secondary")}`}>
				回首頁
			</Link>
			{stack && (
				<pre className="mt-6 w-full overflow-x-auto rounded-sheet border border-line bg-subtle p-4 text-sm">
					<code>{stack}</code>
				</pre>
			)}
		</div>
	);
}
