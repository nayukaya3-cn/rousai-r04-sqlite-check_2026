-- sqlite
-- Q04 食料品製造業の小分類 × 事故の型（元ノート 4章）
-- 顧客分析でいうと: 顧客層をさらに細かく分けたクロス集計
DROP VIEW IF EXISTS Q04;
CREATE VIEW Q04 AS
WITH 上位 AS (
    SELECT 型 FROM 災害 WHERE 業種中 = '食料品製造業'
    GROUP BY 型 ORDER BY COUNT(*) DESC, 型 LIMIT 6
),
まとめ AS (
    SELECT 業種小, CASE WHEN 型 IN (SELECT 型 FROM 上位) THEN 型 ELSE 'その他の型' END AS 型
    FROM 災害 WHERE 業種中 = '食料品製造業'
),
列 AS (SELECT DISTINCT 型 FROM まとめ),
行 AS (SELECT DISTINCT 業種小 FROM まとめ)
SELECT 行.業種小, 列.型,
       (SELECT COUNT(*) FROM まとめ WHERE まとめ.業種小 = 行.業種小 AND まとめ.型 = 列.型) AS 件数
FROM 行 CROSS JOIN 列
UNION ALL
SELECT 業種小, '計', COUNT(*) FROM まとめ GROUP BY 業種小;

SELECT 業種小,
       SUM(CASE WHEN 型 = '計' THEN 件数 END)                     AS 計,
       SUM(CASE WHEN 型 = '転倒' THEN 件数 END)                   AS 転倒,
       SUM(CASE WHEN 型 = 'はさまれ、巻き込まれ' THEN 件数 END)   AS はさまれ巻き込まれ,
       SUM(CASE WHEN 型 = '切れ、こすれ' THEN 件数 END)           AS 切れこすれ,
       SUM(CASE WHEN 型 = '動作の反動、無理な動作' THEN 件数 END) AS 動作の反動,
       SUM(CASE WHEN 型 = '墜落、転落' THEN 件数 END)             AS 墜落転落,
       SUM(CASE WHEN 型 = '激突' THEN 件数 END)                   AS 激突,
       SUM(CASE WHEN 型 = 'その他の型' THEN 件数 END)             AS その他の型
FROM Q04 GROUP BY 業種小 ORDER BY 計 DESC;
