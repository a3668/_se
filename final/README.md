# Final：考古題庫

資工課程考古題的刷題網站，跑在 Cloudflare Workers + D1。

**線上：<https://final.jellystudio.workers.dev/>**

| 課程       | 範圍                                                                        | 作答單位                    |
| ---------- | --------------------------------------------------------------------------- | --------------------------- |
| 作業系統   | 第四章：程序之間的溝通及同步問題                                            | 106                         |
| 計算機組織 | 記憶體階層（Cache）                                                         | 69                          |
| 演算法     | Time Complexity、Recurrence、DP、Graph、Computational Geometry、NP-complete | 232（186 題，含 18 個題組） |

演算法題目整理自歷屆考古題，不含校名與年份；答案與詳解另行撰寫。

## 功能

- **題目列表**：依章節、題型（選擇／是非／問答）、關鍵字篩選，每頁 20 題
- **全文搜尋**：題目與詳解一起搜，多個關鍵字須全部命中，並標示命中處
- **作答**：單選、複選、數字選項、是非題；問答題可展開參考答案
- **題組**：共用題幹的小題逐題解鎖，避免前一題的詳解洩漏後面的答案
- **隨機抽題**：可限定章節，不會連續抽到同一題；題組算一題
- **附圖與數學式**：附圖以文字描述存在 Markdown 裡，即時畫成 SVG（支援深色模式）；數學式用 KaTeX
- **作答紀錄**：用 Clerk 登入後，記錄選擇題與是非題的作答（對錯由伺服器判斷），可查看各課程的正確率與歷史紀錄。不登入也能刷題。
- **錯題本與收藏**：作答紀錄可依章節、只看答錯篩選；題目列表可只看曾答錯或已收藏的題目，也能從錯題或收藏隨機抽題。題目頁與列表點星星即可收藏，題組整組算一題

以 [hw7](../hw7) 為基礎重新設計，新增全文搜尋、分頁與隨機抽題、題組、附圖、登入與作答紀錄、單元測試。

**技術**：React 19 + React Router 7（SSR）、Tailwind CSS 4、Cloudflare Workers、D1 + FTS5、Clerk、Vitest、Vite 7 + TypeScript

## 網址

| 路徑                           | 頁面                                                         |
| ------------------------------ | ------------------------------------------------------------ |
| `/`                            | 課程列表                                                     |
| `/:course`                     | 章節總覽，例如 `/os`                                         |
| `/:course/questions`           | 題目列表（`chapter`、`type`、`q`、`page`）                   |
| `/:course/questions/:id`       | 單題；題組的小題會轉到題組頁                                 |
| `/:course/groups/:id`          | 題組                                                         |
| `/:course/random`              | 隨機抽題後轉址（`chapter`、`exclude`，格式為 `q12` 或 `g3`） |
| `/history`、`/:course/history` | 作答統計、單一課程的紀錄（需登入）                           |

## 資料表

`courses` → `chapters` → `questions`，題組的共用題幹存在 `question_groups`，小題用 `group_id` + `position` 指向題組。作答紀錄存在 `attempts`、收藏存在 `favorites`（`user_id` 是 Clerk 的 userId，所以沒有 users 表）。

- `questions.correct` 有 CHECK 限制：問答題為 `NULL`，是非題為 `T`/`F`，選擇題只能是大寫字母或數字
- 題組的小題共用題號，所以 `number` 不設唯一限制
- `favorites` 的 `question_id`、`group_id` 剛好一個有值：單獨的題目存題目 id，題組存題組 id
- 全文索引 `questions_fts`、`question_groups_fts` 由 trigger 自動同步；3 字以上的關鍵字用 FTS5 trigram，較短的改用 LIKE

## 題目附圖

在 Markdown 中寫成 ` ```graph ` 區塊，`app/components/markdown.tsx` 會把它畫成 SVG：

```graph
caption Fig. 1            圖說(選填)
node A 0 0                節點代號與座標(格點單位,y 向下);n_1 顯示成下標
node a 2 0 "3/" below     引號內是圈內文字,代號改標在圈外
A -- B 5                  無向邊,權重 5
A -> B -3 bold            有向邊,標粗
A -> C 2 bend=0.3 @0.4    彎曲程度、權重標示位置(0–1)
---                       之後是並排的下一張圖
```

另有 ` ```shapes ` 和 ` ```switch-network `，完整格式見 `app/lib/figure.ts`。

## 開發與部署

```bash
cd final
npm install
cp .dev.vars.example .dev.vars   # 填入 Clerk 金鑰
npm run db:migrate:local
npm run dev                      # http://localhost:5232
```

| 變數                         | 說明                                                   | 線上設定方式 |
| ---------------------------- | ------------------------------------------------------ | ------------ |
| `VITE_CLERK_PUBLISHABLE_KEY` | Clerk Publishable key                                  | Variable     |
| `CLERK_SECRET_KEY`           | Clerk Secret key                                       | Secret       |
| `CLERK_AUTHORIZED_PARTIES`   | 允許的來源，以逗號分隔（本機 `http://localhost:5232`） | Variable     |

金鑰在執行時從 Worker env 讀取，所以建置時不需要設定。線上環境在 Cloudflare 後台的 Worker → Settings → Variables and Secrets 設定；`wrangler.jsonc` 設了 `keep_vars: true`，部署時不會清掉這些變數。

部署由 Workers Builds 連接 GitHub（Root directory `final`，build `npm install && npm run build`，deploy `npx wrangler deploy`）。

> **部署不會自動套用 migration**，新增 migration 後要手動執行 `npm run db:migrate:remote`。

其他指令：`npm test`、`npm run typecheck`、`npm run check`（型別檢查 + 測試 + 建置 + `wrangler deploy --dry-run`）
