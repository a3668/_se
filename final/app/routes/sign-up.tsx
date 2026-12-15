import { SignUp } from "@clerk/react-router";

import type { Route } from "./+types/sign-up";

export function meta({}: Route.MetaArgs) {
	return [{ title: "註冊 | 考古題庫" }, { name: "robots", content: "noindex, nofollow" }];
}

export default function SignUpPage() {
	return (
		<div className="flex flex-col items-center">
			<h1 className="font-serif text-3xl font-bold text-fg">註冊</h1>
			<p className="mt-2 text-secondary">註冊後會保存你的作答紀錄。</p>
			<div className="mt-8">
				<SignUp path="/sign-up" routing="path" signInUrl="/sign-in" fallbackRedirectUrl="/" />
			</div>
		</div>
	);
}
