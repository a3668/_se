# 現代軟體工程：期末總整理

| 週次 | 主題                | 成果                                        | 連結                                                                             |
| ---- | ------------------- | ------------------------------------------- | -------------------------------------------------------------------------------- |
| 1    | curl                | kcurl：Rust 寫的 HTTP 命令列工具            | [hw1](hw1/)                                                                      |
| 2    | 校務系統            | 學生、教師、管理員三種角色的校務資訊系統    | [hw2](hw2/)                                                                      |
| 3    | 有價值專案          | AI 智慧餐廳帶位機器人（Python 桌面版）      | [hw3](hw3/)                                                                      |
| 4    | git flow            | 分支、合併、Fork、Pull Request 完整操作紀錄 | [git-examples](https://github.com/se-test-example-shain/git-examples)            |
| 5    | 放假                | —                                           | —                                                                                |
| 6    | Docker              | 三個容器組成的 AI 聊天系統                  | [hw4](hw4/)                                                                      |
| 7    | 網站測試            | MIPS 五級管線教學網站，附三種測試           | [hw5](hw5/)                                                                      |
| 8    | 有價值專案          | AI 智慧餐廳帶位機器人（網頁版）             | [hw6](hw6/)                                                                      |
| 9    | Cloudflare 網站專案 | 作業系統考古題庫                            | [hw7](hw7/)、[線上網站](https://hw7.jellystudio.workers.dev/)                    |
| 10   | 套件發佈            | csie-quiz：一行指令建立考古題網站           | [hw8](hw8/)                                                                      |
| 11   | 整理期末作品        | 考古題庫（期末專案）                        | [hw9](hw9/)、[final](final/)、[線上網站](https://final.jellystudio.workers.dev/) |
| 12   | 從 LLM API 到 Agent | 一本 10 章的教學書，附可執行的範例程式      | [hw10](hw10/book/)                                                               |
| 13   | Lean 數學證明       | 讀懂三個邏輯定理的證明，並完成一個練習      | [hw11](hw11/)                                                                    |

## 第 1 週：curl（hw1）

### 習題 1 : 請做一個類似 curl 的專案程式 (可用 AI, opencode + big pickle)

用 Rust 寫的命令列工具 **kcurl**，可以發送 HTTP／HTTPS 請求，參數沿用 curl 的習慣。

- 支援指定方法（`-X`）、自訂標頭（`-H`）、傳送資料（`-d`）、顯示回應標頭（`-i`）、存檔（`-o`）、跟隨重新導向（`-L`）與逾時（`-m`）
- 回應以原始位元組串流輸出，可以下載二進位檔案；錯誤訊息走標準錯誤，並用結束碼區分連線失敗與參數錯誤
- 附 `test.sh`，會啟動本機 HTTP 伺服器自動檢查各項功能

**技術**：Rust、clap、reqwest｜**詳細說明**：[hw1/README.md](hw1/README.md)

## 第 2 週：校務系統（hw2）

### 習題 2 : 請做一個類似金門大學校務系統的專案程式 (可用 AI, opencode + big pickle)

整合三種角色的校務資訊系統，每種角色有各自的選單和資料權限。

- **學生**：加退選、課表、停修、通識初選、成績與期中預警、缺曠獎懲、教學評量與問卷
- **教師**：修課名單、登錄成績與預警、登錄缺曠獎懲、審核學生申請、管理問卷
- **管理員**：管理師生帳號、設定目前學期，以及各項作業的開放狀態

加選時會檢查開放年級、名額、重複選課和衝堂；通識初選要經教師核准才會正式加選。

**技術**：TypeScript、React 19、React Router 7（SSR）、Material UI、SQLite｜**詳細說明**：[hw2/README.md](hw2/README.md)

## 第 3 週：有價值專案（hw3）

### 習題 3 : 請想出一個有價值的專案程式，並實作出來 (可用 AI, opencode + big pickle, muse spark 1.3)

**AI 智慧餐廳帶位機器人**的桌面模擬程式。顧客用自然語言說「我們四位，希望靠窗」，AI 解析需求，系統安排座位，再由機器人帶顧客入座。

- 分桌：支援靠窗、指定桌號與多桌分配，沒有合適座位時提供替代方案或候位
- 導航：用 A\* 規劃路線，感測到障礙物或行人時會減速、停止或繞行
- 地圖共 21 桌、98 席，可以自行加入障礙物和行人測試

**技術**：Python、PySide6、Ollama｜**詳細說明**：[hw3/README.md](hw3/README.md)

## 第 4 週：git flow（se-test-example-shain/git-examples）

在 GitHub 組織裡建立母專案，實際走過兩種貢獻程式碼的方式：

1. **分支貢獻**：從 `main` 開出 [`developGitBranch`](https://github.com/se-test-example-shain/git-examples/tree/developGitBranch)，修改後合併回 `main`
2. **Fork 貢獻**：把母專案 Fork 成[子專案](https://github.com/a3668/git-examples)，新增 `fork.md` 後發 [Pull Request #1](https://github.com/se-test-example-shain/git-examples/pull/1)，再合併回母專案

README 記錄了每一步的指令與輸出，並整理 Git flow、GitHub flow、GitLab flow 的差別，以及每個指令如何在 Git 的四個區域之間移動資料。

**詳細說明**：[git-examples](https://github.com/se-test-example-shain/git-examples)

## 第 5 週：放假

## 第 6 週：Docker（hw4）

### 習題 : Docker 使用

用 Docker Compose 建置的 **AI 聊天系統**，由三個容器分工：

| 容器       | 工作                                     |
| ---------- | ---------------------------------------- |
| `nginx`    | 網頁入口與反向代理，唯一對主機開放的服務 |
| `dev-vm`   | Ubuntu 開發環境，執行 Node.js 聊天 API   |
| `postgres` | 保存對話紀錄，資料放在 volume            |

後端透過主機上的 Ollama 呼叫模型，回答以 SSE 逐段串流到網頁。可以新增、切換、改名和刪除對話，另有一個 React 展示頁介紹整套系統。

**技術**：Docker Compose、Nginx、Node.js（Express）、PostgreSQL、Ollama｜**詳細說明**：[hw4/README.md](hw4/README.md)、[Docker 學習紀錄](hw4/hw4.md)

## 第 7 週：網站測試（hw5）

### 習題 : 寫一個網站應用，要做三種測試

**MIPS 五級管線教學網站**。輸入 MIPS 組合語言後，可以逐 cycle 觀看資料路徑、控制訊號和管線時序，並看到 forwarding、stall、flush 在哪裡發生。每次模擬都會存檔，之後可以回放。

| 測試類型 | 範圍                 | 數量       | 結果     |
| -------- | -------------------- | ---------- | -------- |
| 單元測試 | 組譯器、管線模擬核心 | 42 項      | 全數通過 |
| 系統測試 | Web API 與資料儲存   | 477 項檢查 | 全數通過 |
| E2E 測試 | 無頭瀏覽器操作流程   | 37 項      | 全數通過 |

![MIPS 管線資料路徑，橘色為 forwarding 路徑](hw5/hw5-pic/5.png)

**技術**：Rust（axum）、SQLite、React 19、Playwright｜**詳細說明**：[hw5/README.md](hw5/README.md)、[測試說明](hw5/tests/README.md)

## 第 8 週：有價值專案（hw6）

### 習題 : 回到習題 3，請想出一個有價值的專案程式，並實作出來

把第 3 週的帶位機器人從 Python 桌面程式改寫成**網頁版**，用瀏覽器就能操作。保留 AI 接待、分桌、候位與避障導航，改用 SVG 繪製餐廳地圖，並以狀態機管理從接待到入座的流程。

![AI 智慧餐廳帶位機器人網頁版](hw6/hw6-pic/test.png)

**技術**：React、TypeScript、Vite、Ollama｜**詳細說明**：[hw6/README.md](hw6/README.md)

## 第 9 週：Cloudflare 網站專案（hw7）

部署在 Cloudflare Workers 的**作業系統考古題庫**，收錄第四章「程序之間的溝通及同步問題」。

- 可以依章節、題型和關鍵字找題目
- 選擇題與是非題作答後立即顯示對錯和詳解，問答題附參考答案
- 題目存在 D1 資料庫，推送到 GitHub 後自動建置部署

**線上網站**：<https://hw7.jellystudio.workers.dev/>

**技術**：React 19、React Router 7（SSR）、Tailwind CSS 4、Cloudflare Workers、D1｜**詳細說明**：[hw7/README.md](hw7/README.md)

## 第 10 週：套件發佈（hw8）

延續考古題網站的主題，做成 npm 套件 **csie-quiz**，讓別人也能用一行指令建立自己的題庫網站：

```bash
npm install -g csie-quiz
csie-quiz init my-quiz
```

產生的專案可以直接在本機執行，也能部署到 Cloudflare；換掉 `migrations/` 裡的範例題目，就是自己的題庫。

**技術**：Node.js CLI、React Router 7、Cloudflare Workers、D1｜**詳細說明**：[hw8/README.md](hw8/README.md)

## 第 11 週：整理期末作品（hw9）

期末作品是**考古題庫**，以第 9 週的網站為基礎重新設計，程式碼在 [final/](final/)。目前收錄作業系統、計算機組織和演算法三門課。

和第 9 週相比，主要新增：

- 「課程 → 章節 → 題目」三層架構，可以持續加入其他課程
- 全文搜尋，同時搜尋題目與詳解
- 題組逐題解鎖，以及可限定章節、錯題或收藏的隨機抽題
- 會員登入，保存作答紀錄、錯題本與收藏；不登入也能刷題
- 單元測試

**線上網站**：<https://final.jellystudio.workers.dev/>

**技術**：React 19、React Router 7（SSR）、Tailwind CSS 4、Cloudflare Workers、D1 + FTS5、Clerk、Vitest｜**詳細說明**：[final/README.md](final/README.md)、[hw9/README.md](hw9/README.md)

## 第 12 週：從 LLM API 到 Agent（hw10）

### 習題 : 請透過 AI 教會自己從 LLM API 到 Agent 是怎麼建構出來的

把學習過程寫成一本書**《從 LLM API 到 Agent：一步一步自己蓋出來》**。每章只加一個新概念，用來解決前一章留下的限制：

| 章  | 學到什麼                                             |
| --- | ---------------------------------------------------- |
| 1–2 | LLM API 就是 HTTP 請求；模型沒有記憶，要自己帶上對話 |
| 3–4 | 讓模型執行指令：從文字標籤到原生 tool calling        |
| 5   | Agent loop：讓模型自己決定要做幾步                   |
| 6–7 | 危險指令的核准機制；對話太長時的 context 管理        |
| 8–9 | 統一各家模型的 API 格式；多個 agent 分工與互相檢查   |
| 10  | 從範例到產品：以自己寫的 coding agent「mid3」為例    |

第 1–9 章各附一支能獨立閱讀的 Python 範例程式。

**詳細說明**：[hw10/book/README.md](hw10/book/README.md)

## 第 13 週：Lean 數學證明（hw11）

### 習題 : 請用 AI 和 minilib ，學習 lean 數學證明

閱讀 lean-minilib 的 `Logic.lean`，逐行說明三個定理的證明：

- **反證法 `by_contra`**：由排中律公理證出
- **雙重否定消去 `dne`**：直接重複使用 `by_contra`
- **Russell 悖論 `russell`**：不需要任何公理

另外在 [ImpOr.lean](hw11/ex/ImpOr.lean) 證明 `(p → q) ↔ (¬p ∨ q)`，並用 `#print axioms` 確認只有「由左推右」需要排中律。

最重要的收穫是理解「命題就是型別，證明就是程式」：Lean 的 kernel 檢查程式的型別是否符合定理，通過了才算證明完成。

**詳細說明**：[hw11/README.md](hw11/README.md)

## 每週檢驗表格

第 1–9 週請見[期中表格](mid/README.md)。

| 第幾週 | 習題內容            | 有上課且準時繳交 | 補交 | 附上請假證明                                       | 作業連結 |
| ------ | ------------------- | ---------------- | ---- | -------------------------------------------------- | -------- |
| 10     | 套件發佈            | 線上上課         |      |                                                    | [week10](https://github.com/a3668/_se/tree/main/hw8) |
| 11     | 整理期末作品        | 線上上課         |      |                                                    | [week11](https://github.com/a3668/_se/blob/main/hw9/README.md) |
| 12     | 從 LLM API 到 Agent | 線上上課         |      |                                                    | [week12](https://github.com/a3668/_se/tree/main/hw10/book) |
| 13     | Lean 數學證明       | 線上上課         |      |                                                    | [week13](https://github.com/a3668/_se/tree/main/hw11) |
| 14     | 展示作品、報告      | 線上上課         |      |                                                    | [final](https://github.com/a3668/_se/tree/main/final) |
| 15     | 展示作品、報告      | 線上上課         |      |                                                    | [final](https://github.com/a3668/_se/tree/main/final) |
