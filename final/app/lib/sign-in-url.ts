/** 登入頁網址,登入後回到目前這一頁 */
export function signInUrl({ pathname, search }: { pathname: string; search: string }) {
	// 已經在登入或註冊頁時,沿用原本要回去的網址
	if (/^\/sign-(in|up)(\/|$)/.test(pathname)) return `/sign-in${search}`;
	return `/sign-in?redirect_url=${encodeURIComponent(pathname + search)}`;
}
