import { type ItemSource, parseItemSource } from "./item-source";
import { itemUrl } from "./items";
import { parseId } from "./params";
import { isQuestionType, type ItemRef, type QuestionType } from "./types";

/** 題目列表的篩選條件(不含頁數) */
export type ListScope = {
	chapterId?: number;
	type?: QuestionType;
	/** wrong 為曾答錯(答對後也保留),favorite 為已收藏;都要登入 */
	status?: ItemSource;
	q?: string;
};

export function parseListScope(params: URLSearchParams): ListScope {
	const type = params.get("type");
	return {
		chapterId: parseId(params.get("chapter")),
		type: isQuestionType(type) ? type : undefined,
		status: parseItemSource(params.get("status")),
		q: params.get("q")?.trim() || undefined,
	};
}

function scopeParams(scope: ListScope) {
	const params = new URLSearchParams();
	if (scope.chapterId) params.set("chapter", String(scope.chapterId));
	if (scope.type) params.set("type", scope.type);
	if (scope.status) params.set("status", scope.status);
	if (scope.q) params.set("q", scope.q);
	return params;
}

/** 套用這組篩選條件的題目列表網址 */
export function listUrl(courseSlug: string, scope: ListScope) {
	const search = scopeParams(scope).toString();
	return `/${courseSlug}/questions${search ? `?${search}` : ""}`;
}

/**
 * 題目網址。從列表進入時帶上 ?from=list 和篩選條件,上一題、下一題就能沿著同一份清單走;
 * scope 為 null 時不帶參數,上一題、下一題以本章為範圍。
 */
export function itemUrlInList(courseSlug: string, ref: ItemRef, scope: ListScope | null) {
	const url = itemUrl(courseSlug, ref);
	if (!scope) return url;
	const params = scopeParams(scope);
	params.set("from", "list");
	return `${url}?${params}`;
}

/** 題目網址帶的清單範圍;不是從列表進入,或範圍要登入但目前未登入時回傳 null */
export function readListScope(params: URLSearchParams, signedIn: boolean): ListScope | null {
	if (params.get("from") !== "list") return null;
	const scope = parseListScope(params);
	return scope.status && !signedIn ? null : scope;
}
