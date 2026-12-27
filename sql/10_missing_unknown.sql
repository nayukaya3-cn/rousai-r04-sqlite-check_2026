-- sqlite
-- Q10 在留資格の記入と、空欄・分類不能の割合（元ノート 5章・6章）
DROP VIEW IF EXISTS Q10;
CREATE VIEW Q10 AS
SELECT '在留資格の記入あり' AS 内訳, '件数' AS 指標, SUM(在留 <> '') AS 値 FROM 災害
UNION ALL SELECT '在留資格の記入あり', '割合(%)', AVG(在留 <> '') * 100 FROM 災害
UNION ALL SELECT * FROM (
    SELECT '在留資格=' || 在留, '件数', COUNT(*) FROM 災害 WHERE 在留 <> '' GROUP BY 在留 ORDER BY COUNT(*) DESC, 在留 LIMIT 5)
UNION ALL SELECT '業種（小分類）', '空欄(%)', AVG(業種小 = '') * 100 FROM 災害
UNION ALL SELECT '業種（小分類）', '分類不能・不明(%)', AVG(業種小 LIKE '%分類不能%' OR 業種小 LIKE '%不明%') * 100 FROM 災害
UNION ALL SELECT '起因物（大分類）', '空欄(%)', AVG(起因物大 = '') * 100 FROM 災害
UNION ALL SELECT '起因物（大分類）', '分類不能・不明(%)', AVG(起因物大 LIKE '%分類不能%' OR 起因物大 LIKE '%不明%') * 100 FROM 災害
UNION ALL SELECT '事故の型', '空欄(%)', AVG(型 = '') * 100 FROM 災害
UNION ALL SELECT '事故の型', '分類不能・不明(%)', AVG(型 LIKE '%分類不能%' OR 型 LIKE '%不明%') * 100 FROM 災害
UNION ALL SELECT '概要', '空欄(%)', AVG(概要 = '') * 100 FROM 災害
UNION ALL SELECT '概要', '分類不能・不明(%)', AVG(概要 LIKE '%分類不能%' OR 概要 LIKE '%不明%') * 100 FROM 災害
UNION ALL SELECT '在留資格', '空欄(%)', AVG(在留 = '') * 100 FROM 災害
UNION ALL SELECT '在留資格', '分類不能・不明(%)', AVG(在留 LIKE '%分類不能%' OR 在留 LIKE '%不明%') * 100 FROM 災害
UNION ALL SELECT '経験年数', '空欄(%)', AVG(経験 = '') * 100 FROM 災害
UNION ALL SELECT '経験年数', '分類不能・不明(%)', AVG(経験 LIKE '%分類不能%' OR 経験 LIKE '%不明%') * 100 FROM 災害
UNION ALL SELECT DISTINCT '食料品製造業の中分類コード', '値', CAST(業種中コード AS INTEGER) FROM 災害 WHERE 業種中 = '食料品製造業';

SELECT 内訳, 指標, ROUND(値, 1) AS 値 FROM Q10;
