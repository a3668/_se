import { createContext, type RouterContextProvider } from "react-router";

/** wrangler.jsonc 的 binding 加上 Clerk 用的變數(本機放 .dev.vars,線上在 Cloudflare 後台設定) */
export type AppEnv = Env & {
	VITE_CLERK_PUBLISHABLE_KEY?: string;
	CLERK_SECRET_KEY?: string;
	/** 允許的網站來源,多個用逗號分隔,例如 https://final.jellystudio.workers.dev */
	CLERK_AUTHORIZED_PARTIES?: string;
};

type CloudflareContextValue = {
	env: AppEnv;
	ctx: ExecutionContext;
};

/**
 * 開啟 v8_middleware 後,loader 的 context 是 RouterContextProvider,
 * 不能再直接放 { cloudflare: { env, ctx } },改由 Worker 入口用這個 key 存入。
 */
export const cloudflareContext = createContext<CloudflareContextValue>();

export function getCloudflareContext(context: Readonly<RouterContextProvider>) {
	return context.get(cloudflareContext);
}

export function getAppEnv(context: Readonly<RouterContextProvider>) {
	return getCloudflareContext(context).env;
}
