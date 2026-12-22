import { data } from "react-router";

/** 沒有對應路由的網址:丟出 404,由 layout 的 ErrorBoundary 顯示,保留頁首與頁尾 */
export function loader() {
	throw data("找不到這個頁面。", { status: 404 });
}

export default function NotFound() {
	return null;
}
