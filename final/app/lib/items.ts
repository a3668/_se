import type { ItemRef } from "./types";

/** 單獨題目連到題目頁,題組連到題組頁 */
export function itemUrl(courseSlug: string, ref: ItemRef) {
	return `/${courseSlug}/${ref.kind === "group" ? "groups" : "questions"}/${ref.id}`;
}

/** 放在網址參數裡的寫法:題目為 q12,題組為 g3 */
export function formatItemRef(ref: ItemRef) {
	return `${ref.kind === "group" ? "g" : "q"}${ref.id}`;
}

/** 解析 formatItemRef 的結果;只有數字時視為題目 id(舊網址) */
export function parseItemRef(raw: string | null | undefined): ItemRef | undefined {
	const match = raw ? /^([gq]?)([1-9]\d*)$/.exec(raw) : null;
	if (!match) return undefined;
	return { kind: match[1] === "g" ? "group" : "question", id: Number(match[2]) };
}
