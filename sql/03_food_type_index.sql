-- sqlite
-- Q03 食料品製造業では、どんな型の事故が多いか（元ノート 4章 問い①）
-- 顧客分析でいうと: ある顧客層が、全体と比べて何を特に多く買うか（特化係数 = リフト値）
DROP VIEW IF EXISTS Q03;
CREATE VIEW Q03 AS
WITH 全体 AS (
    SELECT 型, COUNT(*) AS n, SUM(COUNT(*)) OVER () AS 計 FROM 災害 GROUP BY 型
),
食品 AS (
    SELECT 型, COUNT(*) AS n, SUM(COUNT(*)) OVER () AS 計
    FROM 災害 WHERE 業種中 = '食料品製造業' GROUP BY 型
)
SELECT 食品.型,
       食品.n                      AS 件数,
       食品.計                     AS 食品の計,
       100.0 * 食品.n / 食品.計    AS 割合,
       100.0 * 全体.n / 全体.計    AS 全業種の割合,
       (1.0 * 食品.n / 食品.計) / (1.0 * 全体.n / 全体.計) AS 特化係数
FROM 食品 JOIN 全体 ON 全体.型 = 食品.型;

SELECT 型, 件数, ROUND(割合, 1) AS "割合(%)", ROUND(全業種の割合, 1) AS "全業種の割合(%)", ROUND(特化係数, 2) AS 特化係数
FROM Q03 ORDER BY 件数 DESC;
