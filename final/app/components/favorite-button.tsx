import { Link, useFetcher, useLocation } from "react-router";

import { formatItemRef } from "../lib/items";
import { signInUrl } from "../lib/sign-in-url";
import type { ItemRef } from "../lib/types";

/**
 * 收藏星星:實心為已收藏,空心為未收藏。
 * 按下後馬上顯示新狀態(用送出中的表單值),背景再寫入,失敗時恢復原狀並顯示訊息;未登入時改成連到登入頁。
 * 放在整列可點的列表裡時,呼叫端要讓它疊在連結上方(relative z-10)。
 */
export function FavoriteButton({
	item,
	favorite,
	signedIn,
	className = "",
}: {
	item: ItemRef;
	favorite: boolean;
	signedIn: boolean;
	className?: string;
}) {
	const fetcher = useFetcher<{ ok: boolean }>();
	const location = useLocation();
	const pending = fetcher.formData?.get("favorite");
	const active = pending ? pending === "1" : favorite;

	const failed = fetcher.state === "idle" && fetcher.data?.ok === false;

	const base = `inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-control text-2xl leading-none transition-colors duration-150 hover:bg-subtle motion-reduce:transition-none`;

	if (!signedIn) {
		return (
			<Link to={signInUrl(location)} title="登入後收藏" aria-label="登入後收藏" className={`${base} text-muted hover:text-fg ${className}`}>
				<span aria-hidden="true">☆</span>
			</Link>
		);
	}

	return (
		<fetcher.Form method="post" action="/favorites" className={`flex items-center ${className}`}>
			<input type="hidden" name="item" value={formatItemRef(item)} />
			<input type="hidden" name="favorite" value={active ? "0" : "1"} />
			<button
				type="submit"
				aria-pressed={active}
				aria-label="收藏"
				title={active ? "取消收藏" : "加入收藏"}
				className={`${base} ${active ? "text-accent" : "text-muted hover:text-fg"}`}
			>
				<span aria-hidden="true">{active ? "★" : "☆"}</span>
			</button>
			<span role="status" className="text-xs font-medium text-fg">
				{failed && "收藏未更新，請再試一次"}
			</span>
		</fetcher.Form>
	);
}
