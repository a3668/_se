import { useEffect, useState } from "react";

import {
	applyTheme,
	readThemePreference,
	saveThemePreference,
	watchSystemTheme,
	type ThemePreference,
} from "../lib/theme";

const OPTIONS: { value: ThemePreference; label: string; icon: React.ReactNode }[] = [
	{
		value: "light",
		label: "淺色",
		icon: (
			<>
				<circle cx="12" cy="12" r="4" />
				<path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41" />
			</>
		),
	},
	{
		value: "dark",
		label: "深色",
		icon: <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />,
	},
	{
		value: "system",
		label: "跟隨系統",
		icon: (
			<>
				<rect x="3" y="4" width="18" height="12" rx="2" />
				<path d="M8 20h8M12 16v4" />
			</>
		),
	},
];

/** 淺色 / 深色 / 跟隨系統 切換;初始 class 由 root 的 inline script 設定 */
export function ThemeToggle() {
	// SSR 時不知道使用者的選擇,掛載後才讀取,避免 hydration 不一致
	const [preference, setPreference] = useState<ThemePreference | null>(null);

	useEffect(() => {
		setPreference(readThemePreference());
	}, []);

	useEffect(() => {
		if (preference !== "system") return;
		return watchSystemTheme(() => applyTheme("system"));
	}, [preference]);

	function choose(value: ThemePreference) {
		setPreference(value);
		saveThemePreference(value);
		applyTheme(value);
	}

	return (
		<div
			role="group"
			aria-label="顯示主題"
			className="flex shrink-0 rounded-control border border-control bg-surface p-0.5"
		>
			{OPTIONS.map((option) => {
				const active = preference === option.value;
				return (
					<button
						key={option.value}
						type="button"
						onClick={() => choose(option.value)}
						aria-pressed={active}
						aria-label={option.label}
						title={option.label}
						className={`flex h-10 w-9 items-center justify-center rounded-inner sm:h-8 sm:w-8 transition-colors duration-150 motion-reduce:transition-none ${active ? "bg-subtle text-fg" : "text-muted hover:text-fg"}`}
					>
						<svg
							viewBox="0 0 24 24"
							fill="none"
							stroke="currentColor"
							strokeWidth="2"
							strokeLinecap="round"
							strokeLinejoin="round"
							aria-hidden="true"
							className="h-4 w-4"
						>
							{option.icon}
						</svg>
					</button>
				);
			})}
		</div>
	);
}
