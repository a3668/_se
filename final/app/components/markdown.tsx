import ReactMarkdown, { type Components } from "react-markdown";
import rehypeKatex from "rehype-katex";
import remarkBreaks from "remark-breaks";
import remarkMath from "remark-math";

import { FIGURE_LANGUAGES } from "../lib/figure";
import { Figure } from "./figure";

const remarkPlugins = [remarkBreaks, remarkMath];
const rehypePlugins = [rehypeKatex];

/** 語言是 graph、shapes 等的程式碼區塊畫成 SVG,其餘照常顯示成程式碼 */
const components: Components = {
	pre({ node, children, ...props }) {
		const code = node?.children[0];
		if (code?.type === "element" && code.tagName === "code") {
			const classes = code.properties.className;
			const language = Array.isArray(classes)
				? classes.map(String).find((c) => c.startsWith("language-"))?.slice("language-".length)
				: undefined;
			if (language && FIGURE_LANGUAGES.has(language)) {
				const text = code.children.map((child) => (child.type === "text" ? child.value : "")).join("");
				return <Figure language={language} source={text} />;
			}
		}
		return <pre {...props}>{children}</pre>;
	},
};

/**
 * 題目內容的 Markdown。
 * 選項以單一換行分隔,remark-breaks 讓單一換行也能顯示成換行;$...$ 與 $$...$$ 用 KaTeX 排版。
 */
export function Markdown({ children }: { children: string }) {
	return (
		<div className="markdown">
			<ReactMarkdown remarkPlugins={remarkPlugins} rehypePlugins={rehypePlugins} components={components}>
				{children}
			</ReactMarkdown>
		</div>
	);
}
