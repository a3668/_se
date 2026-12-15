import { getAuth } from "@clerk/react-router/server";
import type { LoaderFunctionArgs } from "react-router";

/** 目前登入者的 Clerk userId;未登入時回傳 null */
export async function getUserId(args: LoaderFunctionArgs): Promise<string | null> {
	const { isAuthenticated, userId } = await getAuth(args);
	return isAuthenticated && userId ? userId : null;
}
