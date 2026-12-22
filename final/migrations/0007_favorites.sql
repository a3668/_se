-- 收藏:登入的使用者在題目頁或題目列表點星星收藏題目,題組整組算一個
-- 單獨的題目存 question_id,題組存 group_id,兩者剛好一個有值

CREATE TABLE favorites (
  id          INTEGER PRIMARY KEY,
  user_id     TEXT NOT NULL CHECK (user_id <> ''),   -- Clerk userId
  question_id INTEGER REFERENCES questions (id) ON DELETE CASCADE,
  group_id    INTEGER REFERENCES question_groups (id) ON DELETE CASCADE,
  created_at  TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  CHECK ((question_id IS NULL) <> (group_id IS NULL))
);

-- 同一個人對同一個項目只會有一筆;查詢時要帶上 IS NOT NULL 條件才用得到這兩個索引
CREATE UNIQUE INDEX idx_favorites_question ON favorites (user_id, question_id) WHERE question_id IS NOT NULL;
CREATE UNIQUE INDEX idx_favorites_group ON favorites (user_id, group_id) WHERE group_id IS NOT NULL;
