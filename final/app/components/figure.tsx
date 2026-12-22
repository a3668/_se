import {
	describeGraph,
	type GraphEdge,
	type GraphNode,
	type GraphPanel,
	parseGraph,
	parseShapes,
	type Shape,
} from "../lib/figure";

/** 格點單位換算成像素 */
const UNIT = 64;
const PADDING = 24;
const FONT_SIZE = 15;
const LABEL_FONT_SIZE = 14;

/** 依程式碼區塊的語言畫出對應的圖 */
export function Figure({ language, source }: { language: string; source: string }) {
	if (language === "graph") return <GraphFigure source={source} />;
	if (language === "shapes") return <ShapesFigure source={source} />;
	if (language === "switch-network") return <SwitchNetworkFigure />;
	return null;
}

function GraphFigure({ source }: { source: string }) {
	const panels = parseGraph(source);
	return (
		<div className="flex flex-wrap items-end gap-x-10 gap-y-6 rounded-sheet bg-surface p-2 font-serif text-fg">
			{panels.map((panel, i) => (
				<figure key={i} className="m-0 max-w-full">
					<GraphSvg panel={panel} />
					{panel.caption && (
						<figcaption className="mt-1 text-center font-sans text-sm text-secondary">
							{panel.caption}
						</figcaption>
					)}
				</figure>
			))}
		</div>
	);
}

type Point = { x: number; y: number };

function nodeRadius(node: GraphNode) {
	const text = node.inner ?? displayName(node.id);
	return Math.max(17, [...text].length * 4.5 + 9);
}

/** n_1 → n 加下標 1 */
function displayName(id: string) {
	return id.replace("_", "");
}

function NodeName({ id, x, y }: { id: string; x: number; y: number }) {
	const [base, sub] = id.split("_");
	return (
		<text x={x} y={y} textAnchor="middle" dominantBaseline="central" fontSize={FONT_SIZE} fontStyle="italic">
			{base}
			{sub && (
				<tspan fontSize={FONT_SIZE * 0.72} dy="0.35em" fontStyle="normal">
					{sub}
				</tspan>
			)}
		</text>
	);
}

function GraphSvg({ panel }: { panel: GraphPanel }) {
	const byId = new Map(panel.nodes.map((n) => [n.id, n]));
	// 範圍要包含弧線的最高點,彎曲的邊才不會被裁掉
	const extents = [...panel.nodes, ...curveApexes(panel, byId)];
	const xs = extents.map((n) => n.x);
	const ys = extents.map((n) => n.y);
	const minX = Math.min(...xs);
	const minY = Math.min(...ys);
	// 圈外代號、弧線與權重可能超出節點範圍,多留一點邊界
	const margin = PADDING + 26;
	const width = (Math.max(...xs) - minX) * UNIT + margin * 2;
	const height = (Math.max(...ys) - minY) * UNIT + margin * 2;
	const toPx = (n: GraphNode): Point => ({
		x: (n.x - minX) * UNIT + margin,
		y: (n.y - minY) * UNIT + margin,
	});

	const markerId = `arrow-${stableId(panel)}`;

	return (
		<svg
			role="img"
			aria-label={describeGraph(panel)}
			viewBox={`0 0 ${width} ${height}`}
			width={width}
			fill="currentColor"
			className="h-auto max-w-full"
		>
			<defs>
				<marker
					id={markerId}
					viewBox="0 0 10 10"
					refX="9"
					refY="5"
					markerWidth="8"
					markerHeight="8"
					orient="auto-start-reverse"
				>
					<path d="M 0 0 L 10 5 L 0 10 z" fill="currentColor" />
				</marker>
			</defs>

			{panel.edges.map((edge, i) => {
				const from = byId.get(edge.from);
				const to = byId.get(edge.to);
				if (!from || !to) return null;
				return (
					<Edge
						key={i}
						edge={edge}
						from={toPx(from)}
						to={toPx(to)}
						fromRadius={nodeRadius(from)}
						toRadius={nodeRadius(to)}
						markerId={markerId}
					/>
				);
			})}

			{panel.nodes.map((node) => {
				const p = toPx(node);
				const r = nodeRadius(node);
				const hasInner = node.inner !== undefined;
				const name = namePoint(p, r, node.namePosition);
				return (
					<g key={node.id}>
						<circle cx={p.x} cy={p.y} r={r} fill="var(--surface)" stroke="currentColor" strokeWidth={1.5} />
						{hasInner ? (
							<text
								x={p.x}
								y={p.y}
								textAnchor="middle"
								dominantBaseline="central"
								fontSize={FONT_SIZE}
							>
								{node.inner}
							</text>
						) : (
							<NodeName id={node.id} x={p.x} y={p.y} />
						)}
						{hasInner && !node.id.startsWith("_") && <NodeName id={node.id} x={name.x} y={name.y} />}
					</g>
				);
			})}
		</svg>
	);
}

/** 每條彎曲的邊在 t = 0.5 的位置(格點單位) */
function curveApexes(panel: GraphPanel, byId: Map<string, GraphNode>): Point[] {
	return panel.edges.flatMap((edge) => {
		const from = byId.get(edge.from);
		const to = byId.get(edge.to);
		if (!from || !to || !edge.bend) return [];
		const dx = to.x - from.x;
		const dy = to.y - from.y;
		// 控制點偏移 bend × 邊長,二次曲線在中點的位置只偏移一半
		return [{ x: (from.x + to.x) / 2 - (dy * edge.bend) / 2, y: (from.y + to.y) / 2 + (dx * edge.bend) / 2 }];
	});
}

/** panel 內容固定時產生固定的 id,伺服器與瀏覽器算繪結果一致 */
function stableId(panel: GraphPanel) {
	const text = JSON.stringify(panel);
	let hash = 0;
	for (let i = 0; i < text.length; i++) hash = (hash * 31 + text.charCodeAt(i)) | 0;
	return (hash >>> 0).toString(36);
}

function namePoint(p: Point, r: number, position: GraphNode["namePosition"]): Point {
	const gap = r + 11;
	switch (position) {
		case "below":
			return { x: p.x, y: p.y + gap };
		case "left":
			return { x: p.x - gap, y: p.y };
		case "right":
			return { x: p.x + gap, y: p.y };
		default:
			return { x: p.x, y: p.y - gap };
	}
}

function Edge({
	edge,
	from,
	to,
	fromRadius,
	toRadius,
	markerId,
}: {
	edge: GraphEdge;
	from: Point;
	to: Point;
	fromRadius: number;
	toRadius: number;
	markerId: string;
}) {
	const dx = to.x - from.x;
	const dy = to.y - from.y;
	const length = Math.hypot(dx, dy) || 1;
	// 控制點:中點沿法向量偏移 bend × 邊長
	const control: Point = {
		x: (from.x + to.x) / 2 - (dy / length) * edge.bend * length,
		y: (from.y + to.y) / 2 + (dx / length) * edge.bend * length,
	};

	// 線段從圓周開始、到圓周結束,箭頭才不會被節點蓋住
	const start = towards(from, edge.bend ? control : to, fromRadius);
	const end = towards(to, edge.bend ? control : from, toRadius + (edge.directed ? 1 : 0));
	const d = edge.bend
		? `M ${start.x} ${start.y} Q ${control.x} ${control.y} ${end.x} ${end.y}`
		: `M ${start.x} ${start.y} L ${end.x} ${end.y}`;

	const t = edge.labelAt;
	const label: Point = {
		x: (1 - t) * (1 - t) * from.x + 2 * (1 - t) * t * control.x + t * t * to.x,
		y: (1 - t) * (1 - t) * from.y + 2 * (1 - t) * t * control.y + t * t * to.y,
	};
	const labelWidth = edge.label ? [...edge.label].length * 8 + 6 : 0;

	return (
		<g>
			<path
				d={d}
				fill="none"
				stroke="currentColor"
				strokeWidth={edge.bold ? 4 : 1.4}
				markerEnd={edge.directed ? `url(#${markerId})` : undefined}
			/>
			{edge.label && (
				<>
					<rect
						x={label.x - labelWidth / 2}
						y={label.y - 9}
						width={labelWidth}
						height={18}
						fill="var(--surface)"
					/>
					<text
						x={label.x}
						y={label.y}
						textAnchor="middle"
						dominantBaseline="central"
						fontSize={LABEL_FONT_SIZE}
						fontFamily="var(--font-sans)"
					>
						{edge.label.replace("-", "−")}
					</text>
				</>
			)}
		</g>
	);
}

/** 從 p 朝 target 方向走 distance */
function towards(p: Point, target: Point, distance: number): Point {
	const dx = target.x - p.x;
	const dy = target.y - p.y;
	const length = Math.hypot(dx, dy) || 1;
	return { x: p.x + (dx / length) * distance, y: p.y + (dy / length) * distance };
}

const SHAPE_SIZE = 34;
const SHAPE_GAP = 18;
const SHAPE_NAMES: Record<Shape, string> = { square: "方形", circle: "圓形", triangle: "三角形" };

/** 一串以線相連的圖形,例如 □○△ */
function ShapesFigure({ source }: { source: string }) {
	const shapes = parseShapes(source);
	const step = SHAPE_SIZE + SHAPE_GAP;
	const width = shapes.length * step + SHAPE_GAP;
	const height = SHAPE_SIZE + 12;
	const mid = height / 2;

	return (
		<svg
			role="img"
			aria-label={`圖形序列：${shapes.map((s) => SHAPE_NAMES[s]).join("、")}`}
			viewBox={`0 0 ${width} ${height}`}
			width={width}
			fill="currentColor"
			className="h-auto max-w-full rounded-sheet bg-surface text-fg"
		>
			<line x1={0} y1={mid} x2={width} y2={mid} stroke="currentColor" strokeWidth={1.4} />
			{shapes.map((shape, i) => {
				const x = SHAPE_GAP + i * step;
				const common = { fill: "var(--surface)", stroke: "currentColor", strokeWidth: 1.5 };
				if (shape === "square") {
					return <rect key={i} x={x} y={mid - SHAPE_SIZE / 2} width={SHAPE_SIZE} height={SHAPE_SIZE} {...common} />;
				}
				if (shape === "circle") {
					return <circle key={i} cx={x + SHAPE_SIZE / 2} cy={mid} r={SHAPE_SIZE / 2} {...common} />;
				}
				return (
					<polygon
						key={i}
						points={`${x},${mid - SHAPE_SIZE / 2} ${x + SHAPE_SIZE},${mid} ${x},${mid + SHAPE_SIZE / 2}`}
						{...common}
					/>
				);
			})}
		</svg>
	);
}

/**
 * 遞迴的 permutation network:左右各一排 n/2 個 2×2 switch,中間是兩個 size n/2 的子網路。
 * 每個左側 switch 的上方輸出接上面的子網路、下方輸出接下面的子網路;右側反過來收回。
 */
function SwitchNetworkFigure() {
	const rows = [0, 1, 3, 4]; // 第 2 列畫成 ⋮
	const rowY = (r: number) => 30 + r * 52;
	const sw = { w: 34, h: 30 };
	const leftX = 70;
	const rightX = 430;
	const box = { x: 190, w: 140, h: 112 };
	const upperY = rowY(0) - 15;
	const lowerY = rowY(3) - 15;
	const inputLabels = ["1, 2", "3, 4", "n−3, n−2", "n−1, n"];
	const stroke = { stroke: "currentColor", strokeWidth: 1.3, fill: "none" };

	const switchBox = (x: number, y: number, key: string) => (
		<g key={key}>
			<rect x={x} y={y - sw.h / 2} width={sw.w} height={sw.h} fill="var(--surface)" stroke="currentColor" strokeWidth={1.5} />
			<line x1={x} y1={y - 7} x2={x + sw.w} y2={y + 7} {...stroke} />
			<line x1={x} y1={y + 7} x2={x + sw.w} y2={y - 7} {...stroke} />
		</g>
	);

	return (
		<div className="flex flex-wrap items-start gap-x-12 gap-y-6 rounded-sheet bg-surface p-2 font-serif text-fg">
			<figure className="m-0">
				<svg role="img" aria-label="Fig. A：一個 2 輸入 2 輸出的 switch，可以直通或交叉" viewBox="0 0 230 90" width={230} fill="currentColor" className="h-auto max-w-full">
					<text x={0} y={35} fontSize={13} dominantBaseline="central">input 1</text>
					<text x={0} y={55} fontSize={13} dominantBaseline="central">input 2</text>
					<line x1={50} y1={35} x2={90} y2={35} {...stroke} />
					<line x1={50} y1={55} x2={90} y2={55} {...stroke} />
					<rect x={90} y={22} width={50} height={46} fill="var(--surface)" stroke="currentColor" strokeWidth={1.5} />
					<line x1={90} y1={35} x2={140} y2={35} {...stroke} />
					<line x1={90} y1={55} x2={140} y2={55} {...stroke} />
					<line x1={90} y1={35} x2={140} y2={55} {...stroke} strokeDasharray="4 3" />
					<line x1={90} y1={55} x2={140} y2={35} {...stroke} strokeDasharray="4 3" />
					<line x1={140} y1={35} x2={180} y2={35} {...stroke} />
					<line x1={140} y1={55} x2={180} y2={55} {...stroke} />
					<text x={184} y={35} fontSize={13} dominantBaseline="central">output 1</text>
					<text x={184} y={55} fontSize={13} dominantBaseline="central">output 2</text>
				</svg>
				<figcaption className="mt-1 text-center font-sans text-sm text-secondary">Fig. A：實線為直通、虛線為交叉</figcaption>
			</figure>

			<figure className="m-0 max-w-full">
				<svg
					role="img"
					aria-label="Fig. B：n 個輸入兩兩接到左側 n/2 個 switch，每個 switch 的兩個輸出分別接到上、下兩個 size n/2 的 switch network，兩個子網路的輸出再由右側 n/2 個 switch 兩兩合併成 n 個輸出"
					viewBox="0 0 540 275"
					width={540}
					fill="currentColor"
					className="h-auto max-w-full"
				>
					<rect x={box.x} y={upperY} width={box.w} height={box.h - 20} fill="var(--surface)" stroke="currentColor" strokeWidth={1.5} />
					<rect x={box.x} y={lowerY} width={box.w} height={box.h - 20} fill="var(--surface)" stroke="currentColor" strokeWidth={1.5} />
					{[upperY, lowerY].map((y) => (
						<text key={y} x={box.x + box.w / 2} y={y + (box.h - 20) / 2} textAnchor="middle" dominantBaseline="central" fontSize={13}>
							size n/2 network
						</text>
					))}
					<text x={leftX + sw.w / 2} y={rowY(2)} textAnchor="middle" dominantBaseline="central" fontSize={16}>⋮</text>
					<text x={rightX + sw.w / 2} y={rowY(2)} textAnchor="middle" dominantBaseline="central" fontSize={16}>⋮</text>

					{rows.map((r, i) => {
						const y = rowY(r);
						// 每個 switch 的上方輸出接上面的子網路,下方輸出接下面的子網路
						const upperIn = upperY + 14 + i * 16;
						const lowerIn = lowerY + 14 + i * 16;
						return (
							<g key={r}>
								<text x={leftX - 60} y={y} fontSize={12} dominantBaseline="central">{inputLabels[i]}</text>
								<line x1={leftX - 16} y1={y - 7} x2={leftX} y2={y - 7} {...stroke} />
								<line x1={leftX - 16} y1={y + 7} x2={leftX} y2={y + 7} {...stroke} />
								<polyline points={`${leftX + sw.w},${y - 7} ${box.x},${upperIn}`} {...stroke} />
								<polyline points={`${leftX + sw.w},${y + 7} ${box.x},${lowerIn}`} {...stroke} />
								<polyline points={`${box.x + box.w},${upperIn} ${rightX},${y - 7}`} {...stroke} />
								<polyline points={`${box.x + box.w},${lowerIn} ${rightX},${y + 7}`} {...stroke} />
								<line x1={rightX + sw.w} y1={y - 7} x2={rightX + sw.w + 16} y2={y - 7} {...stroke} />
								<line x1={rightX + sw.w} y1={y + 7} x2={rightX + sw.w + 16} y2={y + 7} {...stroke} />
								{switchBox(leftX, y, `l${r}`)}
								{switchBox(rightX, y, `r${r}`)}
							</g>
						);
					})}
				</svg>
				<figcaption className="mt-1 text-center font-sans text-sm text-secondary">Fig. B：size n 的 switch network</figcaption>
			</figure>
		</div>
	);
}
