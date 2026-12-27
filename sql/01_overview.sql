-- sqlite
-- Q01 件数と範囲（元ノート 3章・6章）
-- 顧客分析でいうと: 分析の前に「何人分・いつの記録か」を押さえる基本集計
DROP VIEW IF EXISTS Q01;
CREATE VIEW Q01 AS
SELECT '件数' AS 内訳, COUNT(*) AS 件数 FROM 災害
UNION ALL SELECT '年=' || 年,     COUNT(*) FROM 災害 GROUP BY 年
UNION ALL SELECT '月=' || 月,     COUNT(*) FROM 災害 GROUP BY 月
UNION ALL SELECT '休業=' || 休業, COUNT(*) FROM 災害 GROUP BY 休業;

SELECT * FROM Q01;
