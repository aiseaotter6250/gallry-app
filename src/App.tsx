import { useEffect, useState } from "react";

// APIから返ってくる作品（Work）の型定義
interface Work {
  id: number;
  title: string;
  description: string | null;
  thumbnail_url: string;
  visibility: "public" | "supporters_only";
  tags: string | null;
  created_at: string;
}

function App() {
  const [works, setWorks] = useState<Work[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  // 画面が読み込まれた時にAPIを叩く
  useEffect(() => {
    fetch("/api/works")
      .then((res) => {
        if (!res.ok) {
          throw new Error("APIの呼び出しに失敗しました");
        }
        return res.json() as Promise<Work[]>;
      })
      .then((data: Work[]) => {
        setWorks(data);
        setLoading(false);
      })
      .catch((err) => {
        setError(err.message);
        setLoading(false);
      });
  }, []);

  return (
    <div style={{ padding: "20px", fontFamily: "sans-serif" }}>
      <h1>ギャラリーアプリ（テスト画面）</h1>
      <hr />

      {loading && <p>データを読み込み中...</p>}
      {error && <p style={{ color: "red" }}>エラー: {error}</p>}

      {!loading && !error && works.length === 0 && (
        <div>
          <p>🎉 APIとの接続に成功しました！</p>
          <p style={{ color: "#666" }}>
            現在、データベース（D1）の <code>works</code>{" "}
            テーブルが空っぽのため、データ数は 0 件です（正しく <code>[]</code>{" "}
            が返ってきています）。
          </p>
        </div>
      )}

      <div
        style={{
          display: "grid",
          gridTemplateColumns: "repeat(auto-fill, minmax(200px, 1fr))",
          gap: "16px",
          marginTop: "20px",
        }}
      >
        {works.map((work) => (
          <div
            key={work.id}
            style={{
              border: "1px solid #ccc",
              padding: "10px",
              borderRadius: "8px",
            }}
          >
            <img
              src={work.thumbnail_url}
              alt={work.title}
              style={{ width: "100%", height: "auto", borderRadius: "4px" }}
            />
            <h3>{work.title}</h3>
            <p>{work.description}</p>
            <span
              style={{
                fontSize: "12px",
                background: "#eee",
                padding: "2px 6px",
                borderRadius: "4px",
              }}
            >
              {work.visibility}
            </span>
          </div>
        ))}
      </div>
    </div>
  );
}

export default App;
