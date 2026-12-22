/**
 * 共用的按鈕、連結、輸入框與卡片樣式,避免同一串 class 散落在各頁面。
 * 規則見 docs/design-system.md:紙用 rounded-sheet,能按的用 rounded-control。
 */

/** 顏色變化加上短暫過渡;使用者要求減少動態時關閉 */
const colorTransition = "transition-colors duration-150 motion-reduce:transition-none";

const buttonBase = `inline-flex shrink-0 items-center justify-center rounded-control font-medium disabled:cursor-not-allowed ${colorTransition}`;

const buttonSize = {
	/** 頁面層級的動作 */
	md: "min-h-10 px-4 py-2 text-sm",
	/** 列表列裡的動作、header;手機上維持 40px 高方便點擊 */
	sm: "min-h-10 px-3 py-1.5 text-sm sm:min-h-0",
} as const;

const buttonVariant = {
	/** 墨色實心:畫面上最主要的下一步,同一個區塊最多一個 */
	primary: "bg-primary text-on-primary hover:bg-primary-hover disabled:bg-line-strong disabled:text-muted",
	/** 格線外框:和主要動作並列的替代選項,或列表中每列重複出現的動作 */
	secondary:
		"border border-control bg-surface text-fg-soft hover:border-fg-soft hover:text-fg disabled:border-line disabled:text-faint",
} as const;

export function buttonClass(
	variant: keyof typeof buttonVariant = "primary",
	size: keyof typeof buttonSize = "md",
) {
	return `${buttonBase} ${buttonSize[size]} ${buttonVariant[variant]}`;
}

/** 文字層級(第三層):導覽、返回、分頁,不改變任何資料 */
export const tertiaryClass = `font-medium text-secondary hover:text-fg ${colorTransition}`;

/** 頁面頂端的「返回」連結 */
export const backLinkClass = `text-sm ${tertiaryClass}`;

/** 篩選表單旁的「清除篩選」 */
export const clearFilterClass = `inline-flex min-h-10 items-center px-2 text-sm ${tertiaryClass}`;

/** 內文中的連結:藍筆色加底線 */
export const linkClass = `text-accent underline decoration-accent/40 underline-offset-4 hover:decoration-accent ${colorTransition}`;

/** 輸入框與下拉選單 */
export const fieldClass =
	"min-h-10 rounded-control border border-control bg-surface px-3 py-2 text-sm text-fg placeholder:text-muted";

/** 課程卡片:試卷封面,上緣 3px 墨線像裝訂邊 */
export const courseCardClass =
	"flex flex-col rounded-sheet border border-t-[3px] border-line border-t-fg bg-surface";

/** 課程卡片底部的資訊列:虛線像答案卡的撕線 */
export const courseCardFooterClass =
	"flex flex-wrap items-center justify-between gap-x-4 gap-y-2 border-t border-dashed border-line px-6 py-3 text-sm sm:px-7";

/** 題目卷面 */
export const sheetClass = "rounded-sheet border border-line bg-surface p-6 sm:p-8";

/** 列表列的 hover:不論列在 page 或 surface 上都用 subtle(規範 3、6.3) */
export const rowHoverClass = `hover:bg-subtle ${colorTransition}`;
