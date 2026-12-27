-- sqlite
-- 発展1 ABC分析: 業種（中分類）を件数の多い順に並べ、累計70%までをA、90%までをB、残りをCとする
-- 顧客分析でいうと: 売上の大半を占める上位の客を見つける方法
WITH 件数表 AS (
    SELECT 業種大, 業種中, COUNT(*) AS 件数 FROM 災害 GROUP BY 業種大, 業種中
),
累計表 AS (
    SELECT *, ROW_NUMBER() OVER (ORDER BY 件数 DESC, 業種大, 業種中) AS 順位,
           100.0 * SUM(件数) OVER (ORDER BY 件数 DESC, 業種大, 業種中) / SUM(件数) OVER () AS 累計
    FROM 件数表
)
SELECT 順位, 業種大, 業種中, 件数, ROUND(累計, 1) AS "累計(%)",
       CASE WHEN 累計 <= 70 THEN 'A' WHEN 累計 <= 90 THEN 'B' ELSE 'C' END AS ランク
FROM 累計表 ORDER BY 順位 LIMIT 25;
