import { Link, useFetcher, useLocation } from "react-router";

import { linkClass } from "../lib/ui";

type RecordResult = { ok: true } | { ok: false; error: string };

/**
 * 登入時在背景把作答送給目前頁面的 action 記錄;對錯仍由 Quiz 立即顯示,不等伺服器。
 * questionId 用在題組頁,讓 action 知道是哪一個子題。
 * 回傳送出函式與顯示在結果區的紀錄狀態。
 */
export function useAttemptRecorder(signedIn: boolean, questionId?: number) {
	const fetcher = useFetcher<RecordResult>();
	const location = useLocation();

	function record(selected: string[]) {
		if (!signedIn) return;
		const formData = new FormData();
		if (questionId !== undefined) formData.set("questionId", String(questionId));
		for (const key of selected) formData.append("selected", key);
		fetcher.submit(formData, { method: "post" });
	}

	const signInUrl = `/sign-in?redirect_url=${encodeURIComponent(location.pathname + location.search)}`;
	const status = !signedIn ? (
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

	return { record, status };
}
