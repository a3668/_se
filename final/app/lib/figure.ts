/**
 * 題目附圖的文字格式。題庫不存圖片,圖以 Markdown 程式碼區塊描述,網站即時畫成 SVG。
 *
 * ```graph
 * caption Fig. 1            圖說(選填)
 * node A 0 0                節點代號與座標(格點單位,y 向下)
 * node a 2 0 "3/" below     引號內是圈內文字,此時代號改標在圈外(above/below/left/right,預設 above)
 * node _x 4 1 ""            代號以 _ 開頭時不顯示代號
 * A -- B 5                  無向邊,權重 5
 * A -> B -3 bold            有向邊;bold 標粗
 * A -> C 2 bend=0.3 @0.4    bend 讓邊彎曲(正負決定方向),@ 指定權重標在邊上的位置(0–1)
 * ---                       分隔線之後是並排的下一張圖
 * ```
 *
 * 同一對節點有雙向的邊時,沒有指定 bend 的兩條邊會自動錯開成弧線。
 */

export type GraphNode = {
	id: string;
	x: number;
	y: number;
	/** 圈內文字;undefined 時圈內顯示代號 */
	inner?: string;
	/** 代號標在圈外的位置(有圈內文字時才用到) */
	namePosition: "above" | "below" | "left" | "right";
};

export type GraphEdge = {
	from: string;
	to: string;
	directed: boolean;
	label?: string;
	bold: boolean;
	/** 弧度:控制點偏離中點的距離,以邊長為單位 */
	bend: number;
	/** 權重標示在邊上的位置,0 為起點、1 為終點 */
	labelAt: number;
};

export type GraphPanel = {
	caption?: string;
	nodes: GraphNode[];
	edges: GraphEdge[];
};

const NAME_POSITIONS = new Set(["above", "below", "left", "right"]);

/** 以空白切開一行,保留引號內的空白 */
function tokenize(line: string): string[] {
	const tokens: string[] = [];
	for (const match of line.matchAll(/"([^"]*)"|(\S+)/g)) {
		tokens.push(match[1] !== undefined ? `"${match[1]}"` : match[2]);
	}
	return tokens;
}

function unquote(token: string): string | undefined {
	return token.startsWith('"') && token.endsWith('"') ? token.slice(1, -1) : undefined;
}

/** 解析 graph 區塊;格式錯誤的行直接略過,不讓整頁壞掉 */
export function parseGraph(source: string): GraphPanel[] {
	const panels: GraphPanel[] = [];
	let panel: GraphPanel = { nodes: [], edges: [] };

	for (const raw of source.split("\n")) {
		const line = raw.trim();
		if (!line || line.startsWith("#")) continue;

		if (/^-{3,}$/.test(line)) {
			panels.push(panel);
			panel = { nodes: [], edges: [] };
			continue;
		}
		if (line.startsWith("caption ")) {
			panel.caption = line.slice("caption ".length).trim();
			continue;
		}

		const tokens = tokenize(line);
		if (tokens[0] === "node" && tokens.length >= 4) {
			const x = Number(tokens[2]);
			const y = Number(tokens[3]);
			if (!Number.isFinite(x) || !Number.isFinite(y)) continue;
			const node: GraphNode = { id: tokens[1], x, y, namePosition: "above" };
			for (const token of tokens.slice(4)) {
				const inner = unquote(token);
				if (inner !== undefined) node.inner = inner;
				else if (NAME_POSITIONS.has(token)) node.namePosition = token as GraphNode["namePosition"];
			}
			panel.nodes.push(node);
			continue;
		}

		if (tokens.length >= 3 && (tokens[1] === "--" || tokens[1] === "->")) {
			const edge: GraphEdge = {
				from: tokens[0],
				to: tokens[2],
				directed: tokens[1] === "->",
				bold: false,
				bend: Number.NaN,
				labelAt: 0.5,
			};
			for (const token of tokens.slice(3)) {
				if (token === "bold") edge.bold = true;
				else if (token === "bend") edge.bend = 0.25;
				else if (token.startsWith("bend=")) edge.bend = Number(token.slice(5)) || 0;
				else if (/^@(0(\.\d+)?|1)$/.test(token)) edge.labelAt = Number(token.slice(1));
				else edge.label = unquote(token) ?? token;
			}
			panel.edges.push(edge);
		}
	}
	panels.push(panel);

	for (const p of panels) autoBend(p);
	return panels.filter((p) => p.nodes.length > 0);
}

/** 雙向邊自動錯開;其餘沒指定 bend 的邊畫成直線 */
function autoBend(panel: GraphPanel) {
	const keys = new Set(panel.edges.map((e) => `${e.from}\u0000${e.to}`));
	for (const edge of panel.edges) {
		if (!Number.isNaN(edge.bend)) continue;
		const reverse = keys.has(`${edge.to}\u0000${edge.from}`);
		edge.bend = edge.directed && reverse ? 0.12 : 0;
	}
}

/** 給螢幕閱讀器的文字描述 */
export function describeGraph(panel: GraphPanel): string {
	const directed = panel.edges.some((e) => e.directed);
	const nodes = panel.nodes
		.filter((n) => !n.id.startsWith("_"))
		.map((n) => (n.inner ? `${n.id}（${n.inner || "空白"}）` : n.id));
	const edges = panel.edges.map(
		(e) => `${e.from}${e.directed ? "→" : "–"}${e.to}${e.label ? ` ${e.label}` : ""}`,
	);
	return [
		panel.caption,
		`${directed ? "有向圖" : "無向圖"}，節點 ${nodes.join("、")}`,
		edges.length ? `邊 ${edges.join("、")}` : "",
	]
		.filter(Boolean)
		.join("；");
}

/** ```shapes 區塊:以 □ ○ △ 表示一串相連的圖形 */
export type Shape = "square" | "circle" | "triangle";

const SHAPE_CHARS: Record<string, Shape> = { "□": "square", "○": "circle", "△": "triangle" };

export function parseShapes(source: string): Shape[] {
	return [...source].map((c) => SHAPE_CHARS[c]).filter((s): s is Shape => s !== undefined);
}

/** 會畫成 SVG 的程式碼區塊語言 */
export const FIGURE_LANGUAGES = new Set(["graph", "shapes", "switch-network"]);

/** 去掉圖的程式碼區塊,換成「〔附圖〕」,給列表預覽與搜尋摘要使用 */
export function stripFigures(markdown: string): string {
	return markdown.replace(/^```(graph|shapes|switch-network)\s*\n[\s\S]*?^```\s*$/gm, "〔附圖〕");
}
