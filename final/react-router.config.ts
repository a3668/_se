import type { Config } from "@react-router/dev/config";

export default {
	ssr: true,
	future: {
		v8_viteEnvironmentApi: true,
		// Clerk 的 getAuth / rootAuthLoader 需要 route middleware
		v8_middleware: true,
	},
} satisfies Config;
