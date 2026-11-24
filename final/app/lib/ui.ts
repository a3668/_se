/** 共用的按鈕與連結樣式,避免同一串 class 散落在各頁面 */

const buttonBase =
	"inline-flex shrink-0 items-center justify-center rounded-[4px] font-medium disabled:cursor-not-allowed";

const buttonSize = {
	md: "px-4 py-2 text-sm",
	sm: "px-3 py-1.5 text-sm",
} as const;

const buttonVariant = {
	/** 墨色實心:每個畫面最主要的動作 */
	primary: "bg-primary text-on-primary hover:bg-primary-hover disabled:bg-line-strong disabled:text-muted",
	/** 格線外框:次要動作 */
	secondary: "border border-line-strong bg-surface text-fg-soft hover:border-fg-soft hover:text-fg",
} as const;

export function buttonClass(
	variant: keyof typeof buttonVariant = "primary",
	size: keyof typeof buttonSize = "md",
) {
	return `${buttonBase} ${buttonSize[size]} ${buttonVariant[variant]}`;
}

/** 內文中的連結:藍筆色加底線 */
export const linkClass =
	"text-accent underline decoration-accent/40 underline-offset-4 hover:decoration-accent";

/** 頁面頂端的「返回」連結 */
export const backLinkClass = "text-sm text-secondary hover:text-fg";
