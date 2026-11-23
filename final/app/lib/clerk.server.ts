import { clerkMiddleware } from "@clerk/react-router/server";
import type { MiddlewareFunction } from "react-router";

import { getCloudflareContext } from "./cloudflare-context";

/** 本機開發的預設來源,要和 vite.config.ts 的 port 一致 */
const DEV_ORIGIN = "http://localhost:5232";

/** 把逗號分隔的來源字串轉成陣列,並確認每一個都是不含路徑的 origin */
function parseAuthorizedParties(value: string | undefined): string[] {
	const entries = value
		?.split(",")
		.map((entry) => entry.trim())
		.filter(Boolean);
	const parties = entries?.length ? entries : import.meta.env.DEV ? [DEV_ORIGIN] : [];

	if (parties.length === 0) {
		throw new Error("正式環境必須設定 CLERK_AUTHORIZED_PARTIES");
	}

	for (const party of parties) {
		const url = new URL(party);
		if ((url.protocol !== "https:" && url.protocol !== "http:") || url.origin !== party) {
			throw new Error("CLERK_AUTHORIZED_PARTIES 必須是以逗號分隔的 origin,例如 https://example.com");
		}
	}
	return parties;
}

/**
 * Clerk 預設從 process.env 讀金鑰,但 Workers 的變數在 env binding 裡,
 * 所以每個請求從 router context 取出 env,再明確傳給 clerkMiddleware。
 */
export const clerkAuthMiddleware: MiddlewareFunction<Response> = (args, next) => {
	const { env } = getCloudflareContext(args.context);
	return clerkMiddleware({
		publishableKey: env.VITE_CLERK_PUBLISHABLE_KEY,
		secretKey: env.CLERK_SECRET_KEY,
		authorizedParties: parseAuthorizedParties(env.CLERK_AUTHORIZED_PARTIES),
	})(args, next);
};
