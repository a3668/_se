import { SignIn } from "@clerk/react-router";

import type { Route } from "./+types/sign-in";

export function meta({}: Route.MetaArgs) {
	return [{ title: "登入 | 考古題庫" }, { name: "robots", content: "noindex, nofollow" }];
}

export default function SignInPage() {
	return (
		<div className="flex flex-col items-center">
			<h1 className="text-2xl font-bold text-fg">登入</h1>
			<p className="mt-2 text-sm text-secondary">登入後會保存你的作答紀錄。</p>
			<div className="mt-6">
				{/* routing="path" 讓 Clerk 的多步驟流程使用 /sign-in/* 子路徑 */}
				<SignIn path="/sign-in" routing="path" signUpUrl="/sign-up" fallbackRedirectUrl="/" />
			</div>
		</div>
	);
}
