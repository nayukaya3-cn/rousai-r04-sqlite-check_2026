-- sqlite
-- Q02 列の一覧（元ノート 3章）: 値の種類の数と、空欄の割合
DROP VIEW IF EXISTS Q02;
CREATE VIEW Q02 AS
SELECT '局' AS 列名, COUNT(DISTINCT 局) AS 種類の数, AVG(局 = '') * 100 AS 空欄の割合 FROM 災害
UNION ALL SELECT '災害発生年（西暦）', COUNT(DISTINCT 年), AVG(年 = '') * 100 FROM 災害
UNION ALL SELECT '災害発生年（元号）', COUNT(DISTINCT 元号), AVG(元号 = '') * 100 FROM 災害
UNION ALL SELECT '災害発生年（和暦）', COUNT(DISTINCT 和暦), AVG(和暦 = '') * 100 FROM 災害
UNION ALL SELECT '災害発生月', COUNT(DISTINCT 月), AVG(月 = '') * 100 FROM 災害
UNION ALL SELECT '災害発生時間（時）', COUNT(DISTINCT 時間), AVG(時間 = '') * 100 FROM 災害
UNION ALL SELECT '業種（大分類）（コード）', COUNT(DISTINCT 業種大コード), AVG(業種大コード = '') * 100 FROM 災害
UNION ALL SELECT '業種（大分類）（分類名）', COUNT(DISTINCT 業種大), AVG(業種大 = '') * 100 FROM 災害
UNION ALL SELECT '業種（中分類）（コード）', COUNT(DISTINCT 業種中コード), AVG(業種中コード = '') * 100 FROM 災害
UNION ALL SELECT '業種（中分類）（分類名）', COUNT(DISTINCT 業種中), AVG(業種中 = '') * 100 FROM 災害
UNION ALL SELECT '業種（小分類）（コード）', COUNT(DISTINCT 業種小コード), AVG(業種小コード = '') * 100 FROM 災害
UNION ALL SELECT '業種（小分類）（分類名）', COUNT(DISTINCT 業種小), AVG(業種小 = '') * 100 FROM 災害
UNION ALL SELECT '事業場規模（人）', COUNT(DISTINCT 規模), AVG(規模 = '') * 100 FROM 災害
UNION ALL SELECT '起因物（大分類）（コード）', COUNT(DISTINCT 起因物大コード), AVG(起因物大コード = '') * 100 FROM 災害
UNION ALL SELECT '起因物（大分類）（分類名）', COUNT(DISTINCT 起因物大), AVG(起因物大 = '') * 100 FROM 災害
UNION ALL SELECT '起因物（中分類）（コード）', COUNT(DISTINCT 起因物中コード), AVG(起因物中コード = '') * 100 FROM 災害
UNION ALL SELECT '起因物（中分類）（分類名）', COUNT(DISTINCT 起因物中), AVG(起因物中 = '') * 100 FROM 災害
UNION ALL SELECT '起因物（小分類）（コード）', COUNT(DISTINCT 起因物小コード), AVG(起因物小コード = '') * 100 FROM 災害
UNION ALL SELECT '起因物（小分類）（分類名）', COUNT(DISTINCT 起因物小), AVG(起因物小 = '') * 100 FROM 災害
UNION ALL SELECT '事故の型（コード）', COUNT(DISTINCT 型コード), AVG(型コード = '') * 100 FROM 災害
UNION ALL SELECT '事故の型（分類名）', COUNT(DISTINCT 型), AVG(型 = '') * 100 FROM 災害
UNION ALL SELECT '休業期間', COUNT(DISTINCT 休業), AVG(休業 = '') * 100 FROM 災害
UNION ALL SELECT '年齢（歳）', COUNT(DISTINCT 年齢), AVG(年齢 = '') * 100 FROM 災害
UNION ALL SELECT '性別', COUNT(DISTINCT 性別), AVG(性別 = '') * 100 FROM 災害
UNION ALL SELECT '経験年数', COUNT(DISTINCT 経験), AVG(経験 = '') * 100 FROM 災害
UNION ALL SELECT '在留資格', COUNT(DISTINCT 在留), AVG(在留 = '') * 100 FROM 災害
UNION ALL SELECT '概要', COUNT(DISTINCT 概要), AVG(概要 = '') * 100 FROM 災害;

SELECT 列名, 種類の数, ROUND(空欄の割合, 1) AS "空欄の割合(%)" FROM Q02;
