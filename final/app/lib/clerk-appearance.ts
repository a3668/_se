/**
 * Clerk 元件(登入卡片、UserButton 選單)的外觀。
 * 顏色引用 app.css 的語意化色票,切換深淺色時會跟著變。
 */
export const clerkAppearance = {
	variables: {
		colorPrimary: "var(--primary)",
		colorPrimaryForeground: "var(--on-primary)",
		colorBackground: "var(--surface)",
		colorForeground: "var(--fg)",
		colorMutedForeground: "var(--muted)",
		colorInput: "var(--surface)",
		colorInputForeground: "var(--fg)",
		colorBorder: "var(--line-strong)",
		colorRing: "var(--accent-ring)",
		fontFamily: '"Noto Sans TC", ui-sans-serif, system-ui, sans-serif',
		borderRadius: "0.75rem",
	},
} as const;
