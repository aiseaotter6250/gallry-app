-- ① Works（作品テーブル）
CREATE TABLE IF NOT EXISTS works (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  thumbnail_url TEXT NOT NULL,
  visibility TEXT CHECK(visibility IN ('public', 'supporters_only')) NOT NULL DEFAULT 'public',
  tags TEXT, -- カンマ区切りの文字列 (例: "オリジナル,ファンアート,差分あり")
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- ② Variants（差分テーブル）
CREATE TABLE IF NOT EXISTS variants (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  work_id INTEGER NOT NULL,
  name TEXT NOT NULL, -- 例: "文字なし", "衣装差分"
  display_order INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (work_id) REFERENCES works(id) ON DELETE CASCADE
);

-- ③ ContentPages（本文・ページテーブル）
CREATE TABLE IF NOT EXISTS content_pages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  variant_id INTEGER NOT NULL,
  image_url TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  caption TEXT,
  FOREIGN KEY (variant_id) REFERENCES variants(id) ON DELETE CASCADE
);

-- ④ Notifications（お知らせテーブル）
CREATE TABLE IF NOT EXISTS notifications (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  is_public INTEGER CHECK(is_public IN (0, 1)) NOT NULL DEFAULT 1, -- 1:全員公開, 0:支援者のみ
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- ⑤ UserSessions（セッション管理テーブル）
CREATE TABLE IF NOT EXISTS user_sessions (
  session_id TEXT PRIMARY KEY, -- UUIDなどのランダムな文字列を想定
  patreon_id TEXT NOT NULL,
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- ⑥ Reactions（リアクションテーブル）
CREATE TABLE IF NOT EXISTS reactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  work_id INTEGER UNIQUE NOT NULL, -- 1作品に対して1レコードにするためUNIQUE
  count INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (work_id) REFERENCES works(id) ON DELETE CASCADE
);

-- 【パフォーマンス向上のためのインデックス設定】
CREATE INDEX IF NOT EXISTS idx_variants_work_id ON variants(work_id);
CREATE INDEX IF NOT EXISTS idx_content_pages_variant_id ON content_pages(variant_id);
CREATE INDEX IF NOT EXISTS idx_user_sessions_expires_at ON user_sessions(expires_at);