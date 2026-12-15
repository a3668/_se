export type ThemePreference = "light" | "dark" | "system";

export const THEME_STORAGE_KEY = "theme";

const DARK_QUERY = "(prefers-color-scheme: dark)";

export function isThemePreference(value: unknown): value is ThemePreference {
	return value === "light" || value === "dark" || value === "system";
}

export function readThemePreference(): ThemePreference {
	try {
		const stored = localStorage.getItem(THEME_STORAGE_KEY);
		return isThemePreference(stored) ? stored : "system";
	} catch {
		return "system";
	}
}

export function saveThemePreference(preference: ThemePreference) {
	try {
		if (preference === "system") localStorage.removeItem(THEME_STORAGE_KEY);
		else localStorage.setItem(THEME_STORAGE_KEY, preference);
	} catch {
		// 無痕模式等情況無法寫入,只套用到目前頁面
	}
}

export function systemPrefersDark() {
	return window.matchMedia(DARK_QUERY).matches;
}

export function watchSystemTheme(onChange: () => void) {
	const media = window.matchMedia(DARK_QUERY);
	media.addEventListener("change", onChange);
	return () => media.removeEventListener("change", onChange);
}

export function applyTheme(preference: ThemePreference) {
	const dark = preference === "dark" || (preference === "system" && systemPrefersDark());
	document.documentElement.classList.toggle("dark", dark);
}

/**
 * 放在 <head> 的 inline script,在畫面繪製前就套用 dark class,
 * 避免 SSR 頁面先閃一下淺色。邏輯與 applyTheme 相同。
 */
export const THEME_INIT_SCRIPT = `(function(){try{var t=localStorage.getItem(${JSON.stringify(THEME_STORAGE_KEY)});var d=t==="dark"||(t!=="light"&&window.matchMedia(${JSON.stringify(DARK_QUERY)}).matches);document.documentElement.classList.toggle("dark",d)}catch(e){}})()`;
