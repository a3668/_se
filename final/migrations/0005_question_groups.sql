-- 題組:多個子題共用同一段題幹(含圖),作答時一個題組算一題,子題依 position 逐題解鎖

CREATE TABLE question_groups (
  id         INTEGER PRIMARY KEY,
  chapter_id INTEGER NOT NULL REFERENCES chapters (id) ON DELETE CASCADE,
  number     INTEGER NOT NULL,          -- 題號;子題沿用同一個題號
  content    TEXT NOT NULL,             -- 共用題幹 Markdown
  UNIQUE (chapter_id, number)
);

-- 不屬於題組的題目 group_id 為 NULL;子題的 position 從 1 開始
ALTER TABLE questions ADD COLUMN group_id INTEGER REFERENCES question_groups (id) ON DELETE CASCADE;
ALTER TABLE questions ADD COLUMN position INTEGER;

CREATE INDEX idx_questions_group ON questions (group_id, position);

-- 題組題幹的全文索引,搜尋時題幹命中就列出整個題組
CREATE VIRTUAL TABLE question_groups_fts USING fts5 (
  content,
  content = 'question_groups',
  content_rowid = 'id',
  tokenize = 'trigram'
);

CREATE TRIGGER question_groups_fts_insert AFTER INSERT ON question_groups BEGIN
  INSERT INTO question_groups_fts (rowid, content) VALUES (new.id, new.content);
END;

CREATE TRIGGER question_groups_fts_delete AFTER DELETE ON question_groups BEGIN
  INSERT INTO question_groups_fts (question_groups_fts, rowid, content)
  VALUES ('delete', old.id, old.content);
END;

CREATE TRIGGER question_groups_fts_update AFTER UPDATE ON question_groups BEGIN
  INSERT INTO question_groups_fts (question_groups_fts, rowid, content)
  VALUES ('delete', old.id, old.content);
  INSERT INTO question_groups_fts (rowid, content) VALUES (new.id, new.content);
END;
