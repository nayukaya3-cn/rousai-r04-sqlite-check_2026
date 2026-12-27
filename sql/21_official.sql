-- sqlite
-- 厚生労働省が公表した令和4年の件数との照合（全件データのときだけ意味がある）
-- 元のノートともSQLとも別の出どころなので、データの読み込み漏れに気づける
DROP VIEW IF EXISTS Q21;
CREATE VIEW Q21 AS
WITH データの値(項目, 件数) AS (
    SELECT '休業4日以上の死傷者数', COUNT(*) FROM 災害
    UNION ALL SELECT 型, COUNT(*) FROM 災害 WHERE 型 IN ('転倒', '動作の反動、無理な動作', '墜落、転落', '切れ、こすれ') GROUP BY 型
    UNION ALL SELECT '食料品製造業', COUNT(*) FROM 災害 WHERE 業種中 = '食料品製造業'
    UNION ALL SELECT '建設業の' || 型, COUNT(*) FROM 災害 WHERE 業種大 = '建設業' AND 型 IN ('墜落、転落', 'はさまれ、巻き込まれ') GROUP BY 型
    UNION ALL SELECT '60歳以上', COUNT(*) FROM 災害 WHERE 年齢 IN ('60~64', '65~69', '70~74', '75~')
    UNION ALL SELECT '外国人労働者（在留資格の記入あり）', COUNT(*) FROM 災害 WHERE 在留 <> ''
    UNION ALL SELECT '死亡者数', COUNT(*) FROM 災害 WHERE 休業 = '死亡'
)
SELECT k.項目, CAST(k.公式の件数 AS INTEGER) AS 公式の件数, d.件数 AS データの件数,
       d.件数 - CAST(k.公式の件数 AS INTEGER) AS 差, k.出典
FROM 公式発表 AS k JOIN データの値 AS d ON d.項目 = k.項目;

SELECT * FROM Q21;
