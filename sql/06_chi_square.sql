-- sqlite
-- Q06 規模と型の関連の強さ（元ノート 4章 問い②）: 05 を先に実行しておく
-- カイ二乗 = 総計 × ( Σ 件数^2 / (規模の計 × 型の計) - 1 )
-- Cramér の V は平方根が要る。VS Code の拡張機能に入っている SQLite には平方根の関数がないので、
-- 「x と a/x の平均をとる」をくり返すニュートン法で求める
DROP VIEW IF EXISTS Q06;
CREATE VIEW Q06 AS
WITH RECURSIVE 計算 AS (
    SELECT MAX(総計) * (SUM(1.0 * 件数 * 件数 / (1.0 * 規模の計 * 型の計)) - 1) AS カイ二乗,
           COUNT(DISTINCT 規模) AS 行数, COUNT(DISTINCT 型) AS 列数, MAX(総計) AS 総計
    FROM Q05
),
V二乗 AS (
    SELECT カイ二乗, (行数 - 1) * (列数 - 1) AS 自由度,
           カイ二乗 / (総計 * (MIN(行数, 列数) - 1)) AS a FROM 計算
),
平方根(回, x) AS (
    SELECT 0, 1.0
    UNION ALL
    SELECT 回 + 1, (x + (SELECT a FROM V二乗) / x) / 2 FROM 平方根 WHERE 回 < 30
),
期待度数 AS (
    SELECT 1.0 * r.計 * c.計 / r.総計 AS e
    FROM (SELECT DISTINCT 規模, 規模の計 AS 計, 総計 FROM Q05) AS r
    CROSS JOIN (SELECT DISTINCT 型, 型の計 AS 計 FROM Q05) AS c
)
SELECT 'カイ二乗' AS 内訳, カイ二乗 AS 値 FROM V二乗
UNION ALL SELECT '自由度', 自由度 FROM V二乗
UNION ALL SELECT 'Cramér の V', x FROM 平方根 WHERE 回 = 30
-- 自由度40で p = 0.001 になる境目は 73.402（カイ二乗分布表）
UNION ALL SELECT 'p < 0.001 か（1=はい）', CASE WHEN 自由度 = 40 THEN カイ二乗 > 73.402 END FROM V二乗
UNION ALL SELECT '期待度数5未満のセルの割合(%)', AVG(e < 5) * 100 FROM 期待度数;

SELECT 内訳, ROUND(値, 3) AS 値 FROM Q06;
