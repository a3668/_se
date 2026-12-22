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

- 依章節、題型、關鍵字篩選題目，全文搜尋涵蓋題目與詳解
- 選擇題與是非題線上批改並附詳解，問答題可展開參考答案
- 題組的小題逐題解鎖
- 隨機抽題，可限定章節、錯題或收藏
- 登入後保存作答紀錄、錯題本與收藏；不登入也能刷題

**技術**：React 19 + React Router 7（SSR）、Tailwind CSS 4、Cloudflare Workers、D1 + FTS5、Clerk、Vitest

題目附圖以文字描述寫在 Markdown 裡，再畫成 SVG，格式見 `app/lib/figure.ts`。

## 開發與部署

```bash
cd final
npm install
cp .dev.vars.example .dev.vars   # 填入 Clerk 金鑰
npm run db:migrate:local
npm run dev                      # http://localhost:5232
```

線上環境變數在 Cloudflare 後台設定：`VITE_CLERK_PUBLISHABLE_KEY`、`CLERK_SECRET_KEY`（Secret）、`CLERK_AUTHORIZED_PARTIES`（允許的來源，以逗號分隔）。

推送到 GitHub 後由 Workers Builds 自動部署，但**不會自動套用 migration**，新增 migration 後要手動執行 `npm run db:migrate:remote`。

其他指令：`npm test`、`npm run typecheck`、`npm run check`（型別檢查、測試、建置與部署預演）
