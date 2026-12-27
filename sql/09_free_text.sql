-- sqlite
-- Q09 概要の文章に、場所や固有名詞が出てくるか（元ノート 5章）
-- 元ノートは正規表現で探した。ここでは SQLite の GLOB と LIKE で同じ条件を書く
DROP VIEW IF EXISTS Q09;
CREATE VIEW Q09 AS
SELECT '概要の記入あり' AS 内訳, SUM(概要 <> '') AS 件数, AVG(概要 <> '') * 100 AS 割合 FROM 災害
UNION ALL
SELECT '地名', SUM(a), AVG(a) * 100 FROM (
    SELECT 概要 GLOB '*[一-龥][市町村県][^場民街役営道立外内長況中]*' OR 概要 GLOB '*[一-龥][市町村県]' AS a FROM 災害)
UNION ALL
SELECT '道路名', SUM(a), AVG(a) * 100 FROM (
    SELECT 概要 LIKE '%国道%' OR 概要 LIKE '%県道%' OR 概要 LIKE '%市道%' OR 概要 LIKE '%高速道路%'
        OR 概要 LIKE '%自動車道%' OR 概要 LIKE '%インターチェンジ%' AS a FROM 災害)
UNION ALL
SELECT '施設名', SUM(a), AVG(a) * 100 FROM (
    SELECT 概要 GLOB '*[一-龥ァ-ヶ]駅*' OR 概要 GLOB '*[一-龥ァ-ヶ]学校*' OR 概要 GLOB '*[一-龥ァ-ヶ]神社*'
        OR 概要 GLOB '*[一-龥ァ-ヶ]寺院*' OR 概要 GLOB '*[一-龥ァ-ヶ]公園*' OR 概要 GLOB '*[一-龥ァ-ヶ]球場*'
        OR 概要 GLOB '*[一-龥ァ-ヶ]空港*' AS a FROM 災害)
UNION ALL
SELECT '日付・時刻', SUM(a), AVG(a) * 100 FROM (
    SELECT 概要 GLOB '*[0-9０-９]月[0-9０-９]日*' OR 概要 GLOB '*[0-9０-９]月[0-9０-９][0-9０-９]日*'
        OR 概要 GLOB '*[0-9０-９]時[0-9０-９]分*' OR 概要 GLOB '*[0-9０-９]時[0-9０-９][0-9０-９]分*' AS a FROM 災害)
UNION ALL
SELECT '局×業種小で1件だけ・概要あり', SUM(あり), NULL FROM (
    SELECT MAX(概要 <> '') AS あり FROM 災害 GROUP BY 局, 業種小 HAVING COUNT(*) = 1);

SELECT 内訳, 件数, ROUND(割合, 1) AS "割合(%)" FROM Q09;
