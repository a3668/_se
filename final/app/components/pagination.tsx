import { Link, useLocation } from "react-router";

/** 上一頁 / 下一頁,保留其他查詢參數 */
export function Pagination({ page, pages }: { page: number; pages: number }) {
	const location = useLocation();
	if (pages <= 1) return null;

	function hrefFor(target: number) {
		const params = new URLSearchParams(location.search);
		if (target === 1) params.delete("page");
		else params.set("page", String(target));
		const qs = params.toString();
		return `${location.pathname}${qs ? `?${qs}` : ""}`;
	}

	const linkClass = "font-medium text-fg-soft underline decoration-line-strong underline-offset-4 hover:text-fg hover:decoration-fg";
	const disabledClass = "text-faint";

	return (
		<nav aria-label="分頁" className="mt-8 flex items-center justify-center gap-6 text-sm">
			{page > 1 ? (
				<Link to={hrefFor(page - 1)} className={linkClass}>上一頁</Link>
			) : (
				<span className={disabledClass}>上一頁</span>
			)}
			<span className="text-secondary tabular-nums">
				第 {page} / {pages} 頁
			</span>
			{page < pages ? (
				<Link to={hrefFor(page + 1)} className={linkClass}>下一頁</Link>
			) : (
				<span className={disabledClass}>下一頁</span>
			)}
		</nav>
	);
}
