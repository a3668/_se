/** 從列表進入題目頁時,用 location state 記住來源列表網址(含篩選與頁數) */
export type BackState = { backTo: string };

export function readBackTo(state: unknown): string | undefined {
	if (typeof state !== "object" || state === null) return undefined;
	const backTo = (state as Partial<BackState>).backTo;
	// 只接受站內路徑
	if (typeof backTo !== "string" || !backTo.startsWith("/") || backTo.startsWith("//")) return undefined;
	return backTo;
}
