import { Link } from "react-router";

import type { BackState } from "../lib/back-link";
import { parseItemSource } from "../lib/item-source";
import { formatItemRef } from "../lib/items";
import { itemUrlInList, type ListScope } from "../lib/list-scope";
import { parseId } from "../lib/params";
import type { ItemLink, ItemRef } from "../lib/types";
import { buttonClass, tertiaryClass } from "../lib/ui";

/**
 * 題目頁、題組頁底部的上一題 / 下一題。從列表進來時沿著同一份清單,其餘以本章為範圍。
 * 從「隨機抽一題」進來時,主要按鈕改成再抽一題(沿用原本的章節範圍,並排除目前這題)。
 */
export function ItemNav({
	courseSlug,
	current,
	prev,
	next,
	list,
	backTo,
	searchParams,
}: {
	courseSlug: string;
	current: ItemRef;
	prev: ItemLink | null;
	next: ItemLink | null;
	/** 上一題、下一題所在的清單;null 為本章 */
	list: ListScope | null;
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
				<Link to={itemUrlInList(courseSlug, prev, list)} state={backState} className={tertiaryClass}>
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
				<Link to={itemUrlInList(courseSlug, next, list)} state={backState} className={buttonClass("primary")}>
					下一題：第 {next.number} 題
				</Link>
			) : (
				<Link to={backTo} className={buttonClass("secondary")}>
					{list ? "已是清單最後一題，返回列表" : "已是本章最後一題，返回列表"}
				</Link>
			)}
		</nav>
	);
}
