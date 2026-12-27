-- sqlite
-- 整合性の検証: 元のノート（Python）の保存出力と、SQLの結果を1項目ずつ突き合わせる
-- 01〜10 を先に実行しておく（python check.py なら全部まとめて実行する）
--
-- 判定の決め方
--   件数など整数の項目: 完全に同じなら「一致」
--   割合など小数の項目: 元ノートは丸めた値しか残っていないので、
--     丸める前のSQLの値との差が、丸めの幅の半分（小数1桁なら0.05）以内なら「一致」
--   片方にしかない項目があれば「不一致」
DROP TABLE IF EXISTS SQLの値;
CREATE TABLE SQLの値 AS
WITH 集めた値(番号, 内訳, 指標, 値) AS (
    SELECT 'Q01', 内訳, '件数', 件数 FROM Q01
    UNION ALL SELECT 'Q02', 列名, '種類の数', 種類の数 FROM Q02
    UNION ALL SELECT 'Q02', 列名, '空欄の割合(%)', 空欄の割合 FROM Q02
    UNION ALL SELECT 'Q03', 型, '件数', 件数 FROM Q03
    UNION ALL SELECT 'Q03', 型, '割合(%)', 割合 FROM Q03
    UNION ALL SELECT 'Q03', 型, '全業種の割合(%)', 全業種の割合 FROM Q03
    UNION ALL SELECT 'Q03', 型, '特化係数', 特化係数 FROM Q03
    UNION ALL SELECT 'Q03', '食料品製造業 合計', '件数', SUM(業種中 = '食料品製造業') FROM 災害
    UNION ALL SELECT 'Q03', '食料品製造業 合計', '全体に占める割合(%)', AVG(業種中 = '食料品製造業') * 100 FROM 災害
    UNION ALL SELECT 'Q04', 業種小 || ' × ' || 型, '件数', 件数 FROM Q04
    UNION ALL SELECT 'Q05', 規模 || ' × ' || 型, '規模内の割合(%)', 100.0 * 件数 / 規模の計 FROM Q05
    UNION ALL SELECT DISTINCT 'Q05', 規模 || ' × 計', '件数', 規模の計 FROM Q05
    UNION ALL SELECT 'Q06', 内訳, '値', 値 FROM Q06
    -- Q07 は逆向きの検算なので、挟めたときだけ保存値を「確かめられた値」として置く
    UNION ALL SELECT 'Q07', 型, 指標, CASE WHEN 目標 BETWEEN 幅の下での確率 AND 幅の上での確率 THEN 保存された端 END FROM Q07
    UNION ALL SELECT 'Q08', 組み合わせ, '1件だけの件数', 一件だけの件数 FROM Q08
    UNION ALL SELECT 'Q08', 組み合わせ, '1件だけの割合(%)', 一件だけの割合 FROM Q08
    UNION ALL SELECT 'Q08', 組み合わせ, '4件以下の割合(%)', 四件以下の割合 FROM Q08
    UNION ALL SELECT 'Q08', '会社名・氏名・住所などの列', '列の数', COUNT(*) FROM 列名
        WHERE 元の見出し LIKE '%会社%' OR 元の見出し LIKE '%企業%' OR 元の見出し LIKE '%事業場名%' OR 元の見出し LIKE '%事業所名%'
           OR 元の見出し LIKE '%氏名%' OR 元の見出し LIKE '%名前%' OR 元の見出し LIKE '%住所%' OR 元の見出し LIKE '%電話%'
    UNION ALL SELECT 'Q09', 内訳, '件数', 件数 FROM Q09
    UNION ALL SELECT 'Q09', 内訳, '割合(%)', 割合 FROM Q09 WHERE 内訳 IN ('地名', '道路名', '施設名', '日付・時刻')
    UNION ALL SELECT 'Q10', 内訳, 指標, 値 FROM Q10
)
SELECT * FROM 集めた値;

DROP TABLE IF EXISTS 検証結果;
CREATE TABLE 検証結果 AS
WITH 期待 AS (
    SELECT e.* FROM 期待値 AS e JOIN 読込情報 ON 読込情報.データ = e.データ
)
SELECT 期待.番号, 期待.元ノートのセル, 期待.内訳, 期待.指標, 期待.期待値, s.値 AS SQLの値,
       CASE WHEN s.値 IS NULL THEN '不一致'
            WHEN 期待.小数桁 = 0 AND 期待.指標 NOT LIKE '%(%)%' AND 期待.内訳 NOT LIKE '%(%)%' AND s.値 = 期待.期待値 THEN '一致'
            WHEN (期待.小数桁 > 0 OR 期待.内訳 LIKE '%(%)%')
                 AND ABS(s.値 - 期待.期待値) <= CASE 期待.小数桁 WHEN 0 THEN 0.5 WHEN 1 THEN 0.05 WHEN 2 THEN 0.005 ELSE 0.0005 END + 1e-9 THEN '一致'
            ELSE '不一致' END AS 判定
FROM 期待 LEFT JOIN SQLの値 AS s ON s.番号 = 期待.番号 AND s.内訳 = 期待.内訳 AND s.指標 = 期待.指標
UNION ALL
SELECT s.番号, NULL, s.内訳, s.指標, NULL, s.値, '不一致'
FROM SQLの値 AS s LEFT JOIN 期待 ON s.番号 = 期待.番号 AND s.内訳 = 期待.内訳 AND s.指標 = 期待.指標
WHERE 期待.番号 IS NULL;

-- 番号ごとのまとめ
SELECT 番号, COUNT(*) AS 項目数, SUM(判定 = '一致') AS 一致, SUM(判定 = '不一致') AS 不一致
FROM 検証結果 GROUP BY 番号 ORDER BY 番号;

-- 不一致の中身（0行なら、すべて一致）
SELECT * FROM 検証結果 WHERE 判定 = '不一致' LIMIT 50;

-- 全体の判定
SELECT 読込情報.データ, 読込情報.件数 AS データの件数, COUNT(*) AS 項目数, SUM(判定 = '一致') AS 一致,
       CASE WHEN SUM(判定 = '不一致') = 0 THEN '再現できた' ELSE '再現できない項目がある' END AS 結論
FROM 検証結果 CROSS JOIN 読込情報;
