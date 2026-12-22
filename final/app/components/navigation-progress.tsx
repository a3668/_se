import { useNavigation } from "react-router";

/** 換頁、篩選、抽題等待伺服器時,在畫面頂端顯示載入條;很快就完成時不會出現(延遲寫在 app.css) */
export function NavigationProgress() {
	const loading = useNavigation().state !== "idle";
	return (
		<div role="status">
			{loading && (
				<div className="nav-progress">
					<span className="sr-only">載入中…</span>
				</div>
			)}
		</div>
	);
}
