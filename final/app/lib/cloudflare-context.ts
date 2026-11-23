import { createContext, type RouterContextProvider } from "react-router";

type CloudflareContextValue = {
	env: Env;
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
