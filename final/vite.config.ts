import { reactRouter } from "@react-router/dev/vite";
import { cloudflare } from "@cloudflare/vite-plugin";
import tailwindcss from "@tailwindcss/vite";
import { defineConfig } from "vite";
import tsconfigPaths from "vite-tsconfig-paths";

export default defineConfig({
	// 避免開發時 Clerk 和專案各自載入一份 React / React Router
	resolve: {
		dedupe: ["react", "react-dom", "react-router"],
	},
	optimizeDeps: {
		include: ["@clerk/react-router"],
	},
	plugins: [
		cloudflare({ viteEnvironment: { name: "ssr" } }),
		tailwindcss(),
		reactRouter(),
		tsconfigPaths(),
	],
	server: {
		// hw7 用 5231,這裡用 5232 避免同時開發時衝突
		port: 5232,
	},
});
