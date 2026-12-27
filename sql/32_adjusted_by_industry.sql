-- sqlite
-- 発展3 業種の構成をそろえて比べる（直接標準化）
-- 問い②で「小さい事業場ほど墜落、転落の割合が高い」と出た。
-- 小さい事業場に墜落の多い建設業が多いだけかもしれないので、
-- 業種（大分類）ごとの割合を、全体の業種構成の重みで平均し直して比べる。
-- 注意: 業種以外の違いは残るので、これだけで「規模が原因」とは言えない
WITH 層 AS (
    SELECT 規模, 業種大, COUNT(*) AS n, AVG(型 = '墜落、転落') AS 割合 FROM 災害 GROUP BY 規模, 業種大
),
重み AS (
    SELECT 業種大, COUNT(*) AS w FROM 災害 GROUP BY 業種大
)
SELECT 規模, SUM(n) AS 件数,
       ROUND(100.0 * SUM(CASE WHEN 層.業種大 = '建設業' THEN n ELSE 0 END) / SUM(n), 1) AS "建設業の割合(%)",
       ROUND(100.0 * SUM(n * 割合) / SUM(n), 1) AS "墜落のそのままの割合(%)",
       ROUND(100.0 * SUM(w * 割合) / SUM(w), 1) AS "業種をそろえた割合(%)",
       COUNT(*) AS 業種の数
FROM 層 JOIN 重み ON 重み.業種大 = 層.業種大
GROUP BY 規模
ORDER BY CASE 規模 WHEN '~9' THEN 1 WHEN '10~29' THEN 2 WHEN '30~49' THEN 3
                   WHEN '50~99' THEN 4 WHEN '100~299' THEN 5 ELSE 6 END;
