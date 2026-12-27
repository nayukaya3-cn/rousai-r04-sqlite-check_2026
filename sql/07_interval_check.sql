-- sqlite
-- Q07 95%信用区間の検算（元ノート 4章 問い①）: 03 を先に実行しておく
-- 元ノートは scipy の関数でベータ分布 Beta(n+1, N-n+1) の2.5%点と97.5%点を出した。
-- SQLite にはその関数がないので、逆向きに確かめる。
--   ベータ分布で x 以下になる確率 = 「N+1回中 n+1回以上当たる」二項分布の確率（当たる確率は x）
-- 保存された端の値（小数1桁に丸めた値）の幅の両端でこの確率を足し算で求め、
-- 間に 2.5%（下限）や 97.5%（上限）が挟まっていれば、端の値は正しい。
DROP VIEW IF EXISTS Q07;
CREATE VIEW Q07 AS
WITH RECURSIVE 点 AS (
    SELECT e.内訳 AS 型, e.指標, e.期待値, s.側,
           (e.期待値 + s.側 * 0.05) / 100 AS x,
           Q03.食品の計 + 1 AS M, Q03.件数 + 1 AS n1,
           CASE WHEN e.指標 LIKE '%下限%' THEN 0.025 ELSE 0.975 END AS 目標
    FROM 期待値 AS e
    JOIN 読込情報 ON 読込情報.データ = e.データ
    JOIN Q03 ON Q03.型 = e.内訳
    CROSS JOIN (SELECT -1 AS 側 UNION ALL SELECT 1) AS s
    WHERE e.番号 = 'Q07'
),
-- 二項分布の山の頂上を1として、上へ下へ1つずつ比をかけて広げる（桁あふれを防ぐため）
上(型, 指標, 側, x, M, k, t) AS (
    SELECT 型, 指標, 側, x, M, CAST(M * x AS INTEGER), 1.0 FROM 点 WHERE x > 0
    UNION ALL
    SELECT 型, 指標, 側, x, M, k + 1, t * (M - k) / (k + 1) * x / (1 - x) FROM 上 WHERE k < M AND t > 1e-15
),
下(型, 指標, 側, x, M, k, t) AS (
    SELECT 型, 指標, 側, x, M, CAST(M * x AS INTEGER), 1.0 FROM 点 WHERE x > 0
    UNION ALL
    SELECT 型, 指標, 側, x, M, k - 1, t * k / (M - k + 1) * (1 - x) / x FROM 下 WHERE k > 0 AND t > 1e-15
),
山 AS (
    SELECT 型, 指標, 側, k, t FROM 上
    UNION ALL
    SELECT 型, 指標, 側, k, t FROM 下 WHERE k < CAST(M * x AS INTEGER)
),
確率 AS (
    SELECT 点.型, 点.指標, 点.期待値, 点.目標, 点.側,
           COALESCE(SUM(CASE WHEN 山.k >= 点.n1 THEN 山.t END) / SUM(山.t), 0) AS p
    FROM 点 LEFT JOIN 山 ON 山.型 = 点.型 AND 山.指標 = 点.指標 AND 山.側 = 点.側
    GROUP BY 点.型, 点.指標, 点.期待値, 点.目標, 点.側
)
SELECT 型, 指標, 期待値 AS 保存された端, 目標,
       MAX(CASE WHEN 側 = -1 THEN p END) AS 幅の下での確率,
       MAX(CASE WHEN 側 =  1 THEN p END) AS 幅の上での確率
FROM 確率 GROUP BY 型, 指標, 期待値, 目標;

SELECT 型, 指標, 保存された端, ROUND(幅の下での確率, 4) AS 幅の下での確率, 目標, ROUND(幅の上での確率, 4) AS 幅の上での確率,
       CASE WHEN 目標 BETWEEN 幅の下での確率 AND 幅の上での確率 THEN '正しい' ELSE '合わない' END AS 判定
FROM Q07;
