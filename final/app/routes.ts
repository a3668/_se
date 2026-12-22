import {
	type RouteConfig,
	index,
	layout,
	route,
} from "@react-router/dev/routes";

export default [
	layout("routes/layout.tsx", [
		index("routes/home.tsx"),
		// 靜態路徑優先於 :course,所以 /sign-in、/history 不會被當成課程代號
		route("sign-in/*", "routes/sign-in.tsx"),
		route("sign-up/*", "routes/sign-up.tsx"),
		route("history", "routes/history-overview.tsx"),
		route("favorites", "routes/favorites.tsx"),
		route(":course", "routes/course.tsx"),
		route(":course/questions", "routes/questions.tsx"),
		route(":course/questions/:id", "routes/question.tsx"),
		route(":course/groups/:id", "routes/group.tsx"),
		route(":course/random", "routes/random.ts"),
		route(":course/history", "routes/history.tsx"),
		route("*", "routes/not-found.tsx"),
	]),
] satisfies RouteConfig;
