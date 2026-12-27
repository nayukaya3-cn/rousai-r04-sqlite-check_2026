-- sqlite
-- 発展2 リフト値の高い組み合わせ: 業種（中分類）× 事故の型
-- 顧客分析でいうと: この客層には、この商品が特に売れる、を探す方法
-- 件数が少ないと値がぶれるので、100件以上の組み合わせに限る
WITH 組 AS (
    SELECT 業種大, 業種中, 型, COUNT(*) AS 件数,
           SUM(COUNT(*)) OVER (PARTITION BY 業種大, 業種中) AS 業種の計,
           SUM(COUNT(*)) OVER (PARTITION BY 型) AS 型の計,
           SUM(COUNT(*)) OVER () AS 総計
    FROM 災害 GROUP BY 業種大, 業種中, 型
)
SELECT 業種大, 業種中, 型, 件数, ROUND(100.0 * 件数 / 業種の計, 1) AS "業種内の割合(%)",
       ROUND(1.0 * 件数 * 総計 / (1.0 * 業種の計 * 型の計), 2) AS リフト値
FROM 組 WHERE 件数 >= 100 ORDER BY 1.0 * 件数 * 総計 / (1.0 * 業種の計 * 型の計) DESC LIMIT 15;
