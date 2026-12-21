import { Link } from "react-router";

import type { BackState } from "../lib/back-link";
import { parseItemSource } from "../lib/item-source";
import { formatItemRef, itemUrl } from "../lib/items";
import { parseId } from "../lib/params";
import type { ItemLink, ItemRef } from "../lib/types";
import { buttonClass, tertiaryClass } from "../lib/ui";

/**
 * 題目頁、題組頁底部的上一題 / 下一題。
 * 從「隨機抽一題」進來時,主要按鈕改成再抽一題(沿用原本的章節範圍,並排除目前這題)。
 */
export function ItemNav({
	courseSlug,
	current,
	prev,
	next,
	backTo,
	searchParams,
}: {
	courseSlug: string;
	current: ItemRef;
	prev: ItemLink | null;
	next: ItemLink | null;
	backTo: string;
	searchParams: URLSearchParams;
}) {
	// 上一題、下一題沿用同一個返回目標
	const backState: BackState = { backTo };
	const fromRandom = searchParams.get("from") === "random";
	const randomChapter = parseId(searchParams.get("chapter"));
	const randomParams = new URLSearchParams({ exclude: formatItemRef(current) });
	if (randomChapter) randomParams.set("chapter", String(randomChapter));
	// 從錯題或收藏抽進來的,再抽一題也只在同一個範圍抽
	const source = parseItemSource(searchParams.get("source"));
	if (source) randomParams.set("source", source);
	const randomUrl = `/${courseSlug}/random?${randomParams}`;

	return (
		<nav
			aria-label="上一題與下一題"
			className="mt-12 flex flex-wrap items-center justify-between gap-3 border-t border-line pt-6 text-sm"
		>
			{prev ? (
				<Link to={itemUrl(courseSlug, prev)} state={backState} className={tertiaryClass}>
					← 上一題：第 {prev.number} 題
				</Link>
			) : (
				<span />
			)}
			{fromRandom ? (
				<Link to={randomUrl} className={buttonClass("primary")}>
					再抽一題
				</Link>
			) : next ? (
				<Link to={itemUrl(courseSlug, next)} state={backState} className={buttonClass("primary")}>
					下一題：第 {next.number} 題
				</Link>
			) : (
				<Link to={backTo} className={buttonClass("secondary")}>
					本章已作答完，返回題目列表
				</Link>
			)}
		</nav>
	);
}
