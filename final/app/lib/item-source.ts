/** 隨機抽題的範圍,寫在網址 ?source=:wrong 為錯過的題目,favorite 為收藏的題目 */
export type ItemSource = "wrong" | "favorite";

export function parseItemSource(raw: string | null | undefined): ItemSource | undefined {
	return raw === "wrong" || raw === "favorite" ? raw : undefined;
}

/** 從某個範圍抽到的題目,「返回列表」回到那個範圍的入口 */
export function sourceBackTo(courseSlug: string, source: ItemSource | undefined): string | undefined {
	if (source === "wrong") return `/${courseSlug}/history`;
	if (source === "favorite") return `/${courseSlug}/questions?status=favorite`;
	return undefined;
}
