-- 02. 전년 같은 달 대비 로그 변화 + 시차 (DuckDB SQL) / Year-over-year log changes with lags
-- 💡 쉽게 말해: "작년 같은 달보다 몇 % 변했나"를 로그로 바꿔 둔다. 시차 k는 "환율이 k개월 먼저 움직였다"는 뜻.
-- 💡 In plain words: turn "% change vs the same month last year" into logs. Lag k means "the exchange rate moved k months earlier".

CREATE OR REPLACE VIEW yoy_long AS
WITH m AS (
  SELECT p.*, strptime(p.month || '-01', '%Y-%m-%d') AS d FROM panel p
),
lags AS (SELECT unnest(range(0, 7)) AS lag)
SELECT m.month, m.period, l.lag,
       ln(m.visitors    / v_ly.visitors)                       AS dlog_visitors,
       ln(m.japan_share / (v_ly.visitors / o_ly.outbound))     AS dlog_share,
       ln(f_k.krw_per_100jpy / f_k12.krw_per_100jpy)           AS dlog_fx
FROM m CROSS JOIN lags l
JOIN visitors v_ly ON v_ly.month = strftime(m.d - INTERVAL 12 MONTH, '%Y-%m')
LEFT JOIN outbound o_ly ON o_ly.month = strftime(m.d - INTERVAL 12 MONTH, '%Y-%m')
JOIN fx f_k   ON f_k.month   = strftime(m.d - to_months(l.lag),      '%Y-%m')
JOIN fx f_k12 ON f_k12.month = strftime(m.d - to_months(l.lag + 12), '%Y-%m')
ORDER BY l.lag, m.month;

-- 03. KPI (홈 화면 숫자) / KPIs shown on the home page
CREATE OR REPLACE VIEW kpi AS
WITH last AS (SELECT max(month) AS m FROM panel),
fx_last AS (SELECT max(month) AS m FROM fx),
yr AS (
  SELECT substr(month, 1, 4) AS y, sum(visitors) AS v, sum(outbound) AS o FROM panel GROUP BY 1
)
SELECT
  (SELECT m FROM last)                                                                  AS latest_month,
  (SELECT sum(visitors) FROM panel WHERE month LIKE '2026-%')                           AS ytd_visitors_2026,
  (SELECT sum(visitors) FROM panel, last
     WHERE month BETWEEN '2025-01' AND '2025-' || substr(last.m, 6, 2))                 AS ytd_visitors_2025_same,
  (SELECT m FROM fx_last)                                                               AS fx_month,
  (SELECT krw_per_100jpy FROM fx, fx_last WHERE fx.month = fx_last.m)                   AS fx_now,
  (SELECT avg(krw_per_100jpy) FROM fx, fx_last
     WHERE fx.month > strftime(strptime(fx_last.m || '-01', '%Y-%m-%d') - INTERVAL 60 MONTH, '%Y-%m')) AS fx_5y_avg,
  (SELECT sum(v) / sum(o) FROM yr WHERE y <= '2018')                                    AS japan_share_2015_2018,
  (SELECT sum(v) / sum(o) FROM yr WHERE y >= '2023')                                    AS japan_share_2023_latest,
  (SELECT avg(visitors_yoy) FROM panel WHERE month BETWEEN '2019-08' AND '2020-01')     AS boycott_avg_yoy,
  (SELECT min(visitors) FROM panel WHERE period = 'covid')                              AS covid_min_visitors;
