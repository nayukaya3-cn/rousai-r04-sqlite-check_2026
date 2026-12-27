-- sqlite
-- Q05 事業場の規模で事故の型は違うか（元ノート 4章 問い②）
-- 顧客分析でいうと: 顧客層ごとの購入内訳。規模ごとに横の合計が100%
-- 注意: 労働者数で割っていないので「起きやすさ」の比較ではない
DROP VIEW IF EXISTS Q05;
CREATE VIEW Q05 AS
WITH 上位 AS (
    SELECT 型 FROM 災害 GROUP BY 型 ORDER BY COUNT(*) DESC, 型 LIMIT 8
),
まとめ AS (
    SELECT 規模, CASE WHEN 型 IN (SELECT 型 FROM 上位) THEN 型 ELSE 'その他の型' END AS 型
    FROM 災害
)
SELECT 規模, 型, COUNT(*) AS 件数,
       SUM(COUNT(*)) OVER (PARTITION BY 規模) AS 規模の計,
       SUM(COUNT(*)) OVER (PARTITION BY 型)   AS 型の計,
       SUM(COUNT(*)) OVER ()                  AS 総計
FROM まとめ GROUP BY 規模, 型;

SELECT 規模, MAX(規模の計) AS 件数,
       ROUND(SUM(CASE WHEN 型 = '転倒' THEN 100.0 * 件数 / 規模の計 END), 1)                   AS 転倒,
       ROUND(SUM(CASE WHEN 型 = '動作の反動、無理な動作' THEN 100.0 * 件数 / 規模の計 END), 1) AS 動作の反動,
       ROUND(SUM(CASE WHEN 型 = '墜落、転落' THEN 100.0 * 件数 / 規模の計 END), 1)             AS 墜落転落,
       ROUND(SUM(CASE WHEN 型 = 'はさまれ、巻き込まれ' THEN 100.0 * 件数 / 規模の計 END), 1)   AS はさまれ巻き込まれ,
       ROUND(SUM(CASE WHEN 型 = '切れ、こすれ' THEN 100.0 * 件数 / 規模の計 END), 1)           AS 切れこすれ,
       ROUND(SUM(CASE WHEN 型 = '激突' THEN 100.0 * 件数 / 規模の計 END), 1)                   AS 激突,
       ROUND(SUM(CASE WHEN 型 = '交通事故（道路）' THEN 100.0 * 件数 / 規模の計 END), 1)       AS 交通事故道路,
       ROUND(SUM(CASE WHEN 型 = '飛来、落下' THEN 100.0 * 件数 / 規模の計 END), 1)             AS 飛来落下,
       ROUND(SUM(CASE WHEN 型 = 'その他の型' THEN 100.0 * 件数 / 規模の計 END), 1)             AS その他の型
FROM Q05 GROUP BY 規模
ORDER BY CASE 規模 WHEN '~9' THEN 1 WHEN '10~29' THEN 2 WHEN '30~49' THEN 3
                   WHEN '50~99' THEN 4 WHEN '100~299' THEN 5 ELSE 6 END;
