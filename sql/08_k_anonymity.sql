-- sqlite
-- Q08 個人が特定されるおそれ（元ノート 5章）
-- 列を組み合わせたとき、同じ組み合わせの行が n 件。n = 1 なら、その組み合わせでただ1件
-- 顧客分析でいうと: 顧客層を細かく分けすぎると、1人の客が見えてしまう
DROP VIEW IF EXISTS Q08;
CREATE VIEW Q08 AS
SELECT '局 × 業種小' AS 組み合わせ, SUM(n = 1) AS 一件だけの件数, 100.0 * SUM(n = 1) / SUM(n) AS 一件だけの割合, 100.0 * SUM(CASE WHEN n <= 4 THEN n ELSE 0 END) / SUM(n) AS 四件以下の割合
    FROM (SELECT COUNT(*) AS n FROM 災害 GROUP BY 局, 業種小)
UNION ALL
SELECT '局 × 業種小 × 規模', SUM(n = 1), 100.0 * SUM(n = 1) / SUM(n), 100.0 * SUM(CASE WHEN n <= 4 THEN n ELSE 0 END) / SUM(n)
    FROM (SELECT COUNT(*) AS n FROM 災害 GROUP BY 局, 業種小, 規模)
UNION ALL
SELECT '局 × 業種小 × 規模 × 年齢 × 性別', SUM(n = 1), 100.0 * SUM(n = 1) / SUM(n), 100.0 * SUM(CASE WHEN n <= 4 THEN n ELSE 0 END) / SUM(n)
    FROM (SELECT COUNT(*) AS n FROM 災害 GROUP BY 局, 業種小, 規模, 年齢, 性別)
UNION ALL
SELECT '局 × 業種小 × 規模 × 年齢 × 性別 × 経験 × 在留', SUM(n = 1), 100.0 * SUM(n = 1) / SUM(n), 100.0 * SUM(CASE WHEN n <= 4 THEN n ELSE 0 END) / SUM(n)
    FROM (SELECT COUNT(*) AS n FROM 災害 GROUP BY 局, 業種小, 規模, 年齢, 性別, 経験, 在留)
UNION ALL
SELECT '局 × 業種小 × 規模 × 年齢 × 性別 × 経験 × 在留 × 月 × 時間', SUM(n = 1), 100.0 * SUM(n = 1) / SUM(n), 100.0 * SUM(CASE WHEN n <= 4 THEN n ELSE 0 END) / SUM(n)
    FROM (SELECT COUNT(*) AS n FROM 災害 GROUP BY 局, 業種小, 規模, 年齢, 性別, 経験, 在留, 月, 時間);

SELECT 組み合わせ, 一件だけの件数, ROUND(一件だけの割合, 1) AS "1件だけの割合(%)", ROUND(四件以下の割合, 1) AS "4件以下の割合(%)" FROM Q08;

-- 会社名・氏名・住所などの列（0行なら、ない）
SELECT 元の見出し FROM 列名
WHERE 元の見出し LIKE '%会社%' OR 元の見出し LIKE '%企業%' OR 元の見出し LIKE '%事業場名%' OR 元の見出し LIKE '%事業所名%'
   OR 元の見出し LIKE '%氏名%' OR 元の見出し LIKE '%名前%' OR 元の見出し LIKE '%住所%' OR 元の見出し LIKE '%電話%';
