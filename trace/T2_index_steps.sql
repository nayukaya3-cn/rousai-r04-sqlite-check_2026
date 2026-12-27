-- sqlite
-- T2 計算をたどる: 特化係数（食料品製造業の「はさまれ、巻き込まれ」）
-- 4つの件数から順に計算する。電卓で同じ値になるかを確かめる
-- 別の型で試すときは、'はさまれ、巻き込まれ' を書きかえる
WITH 見る型 AS (SELECT 'はさまれ、巻き込まれ' AS 型),
数 AS (
    SELECT SUM(業種中 = '食料品製造業' AND 災害.型 = 見る型.型) AS a,
           SUM(業種中 = '食料品製造業')                         AS b,
           SUM(災害.型 = 見る型.型)                             AS c,
           COUNT(*)                                             AS d
    FROM 災害 CROSS JOIN 見る型
)
SELECT 1 AS 手順, 'a 食料品製造業で、その型の件数' AS 内容, '数える' AS 計算式, a AS 値 FROM 数
UNION ALL SELECT 2, 'b 食料品製造業の件数', '数える', b FROM 数
UNION ALL SELECT 3, 'c 全業種で、その型の件数', '数える', c FROM 数
UNION ALL SELECT 4, 'd 全業種の件数', '数える', d FROM 数
UNION ALL SELECT 5, '食料品製造業での割合(%)', a || ' ÷ ' || b || ' × 100', ROUND(100.0 * a / b, 4) FROM 数
UNION ALL SELECT 6, '全業種での割合(%)', c || ' ÷ ' || d || ' × 100', ROUND(100.0 * c / d, 4) FROM 数
UNION ALL SELECT 7, '特化係数', '手順5 ÷ 手順6', ROUND((1.0 * a / b) / (1.0 * c / d), 4) FROM 数;
