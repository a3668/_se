-- 作答紀錄:登入的使用者每送出一次選擇題或是非題就記一筆
-- 帳號由 Clerk 管理,這裡不建 users 表,user_id 直接存 Clerk 的 userId

CREATE TABLE attempts (
  id          INTEGER PRIMARY KEY,
  user_id     TEXT NOT NULL CHECK (user_id <> ''),   -- Clerk userId,例如 user_2abc...
  question_id INTEGER NOT NULL REFERENCES questions (id) ON DELETE CASCADE,
  -- 使用者選的選項代號,排序後串成字串,例如 'AC'、'T'
  selected    TEXT NOT NULL CHECK (selected <> '' AND selected NOT GLOB '*[^A-Z0-9]*'),
  is_correct  INTEGER NOT NULL CHECK (is_correct IN (0, 1)),
  created_at  TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

-- 作答紀錄頁:依使用者查詢,由新到舊排序
CREATE INDEX idx_attempts_user_time ON attempts (user_id, created_at DESC);
