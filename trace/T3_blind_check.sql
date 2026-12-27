-- sqlite
-- T3 抜き取り検査: 検証した項目から10個を無作為に選ぶ
-- 判定はわざと表示しない。2つの値と「許される差」を見て、一致か不一致かを自分で決める
-- 実行するたびに違う10個が出る。先に sql フォルダの 01〜20 を実行しておく
SELECT k.番号, k.元ノートのセル, k.内訳, k.指標, k.期待値 AS 元ノートの値, ROUND(k.SQLの値, 4) AS SQLの値,
       ROUND(ABS(k.SQLの値 - k.期待値), 4) AS 差,
       CASE e.小数桁 WHEN 3 THEN 0.0005 WHEN 2 THEN 0.005 WHEN 1 THEN 0.05
                     ELSE CASE WHEN k.内訳 LIKE '%(%)%' THEN 0.5 ELSE 0 END END AS 許される差
FROM 検証結果 AS k
JOIN 読込情報 AS y
JOIN 期待値 AS e ON e.データ = y.データ AND e.番号 = k.番号 AND e.内訳 = k.内訳 AND e.指標 = k.指標
WHERE k.番号 <> 'Q07'
ORDER BY RANDOM() LIMIT 10;
