-- 01. 월별 패널 만들기 (DuckDB SQL) / Build the monthly panel (DuckDB SQL)
-- 💡 쉽게 말해: 원본 CSV 3개(환율·방일 한국인·출국자)를 "월"을 키로 붙여서 분석용 표 한 장을 만든다.
-- 💡 In plain words: join three raw CSVs (FX, Korean visitors to Japan, outbound departures) on month into one analysis table.
-- 입력 경로는 Python에서 {raw} 자리에 채워 넣는다. / Python fills in {raw}.

-- ① 100엔당 원화 = (원/달러) ÷ (엔/달러) × 100   |   KRW per 100 JPY = (KRW/USD) / (JPY/USD) * 100
CREATE OR REPLACE VIEW fx AS
SELECT strftime(k.observation_date, '%Y-%m')                     AS month,
       CAST(k.EXKOUS AS DOUBLE) / CAST(j.EXJPUS AS DOUBLE) * 100  AS krw_per_100jpy
FROM read_csv('{raw}/EXKOUS.csv', nullstr = '.') AS k
JOIN read_csv('{raw}/EXJPUS.csv', nullstr = '.') AS j USING (observation_date)
WHERE k.EXKOUS IS NOT NULL AND j.EXJPUS IS NOT NULL;

-- ② 방일 한국인(신규 입국자) / Korean new entrants to Japan
CREATE OR REPLACE VIEW visitors AS
SELECT month, CAST(kr_new_entrants_calc AS DOUBLE) AS visitors
FROM read_csv('{raw}/korea_entrants_japan_monthly_estat.csv', all_varchar = true);

-- ③ 한국인 출국자 / Korean outbound departures
CREATE OR REPLACE VIEW outbound AS
SELECT month, CAST(kr_outbound_departures AS DOUBLE) AS outbound
FROM read_csv('{raw}/korea_outbound_departures_monthly.csv', all_varchar = true);

-- ④ 패널: 기간 라벨 + 일본 점유율 + 전년 같은 달 대비 변화
--    Panel: period label + Japan share + change vs the same month last year
CREATE OR REPLACE VIEW panel AS
WITH base AS (
  SELECT v.month,
         CASE WHEN v.month <= '2019-06' THEN 'normal_pre'   -- 정상 (노재팬 이전) / normal, pre-boycott
              WHEN v.month <= '2020-02' THEN 'boycott'      -- 노재팬 / "No Japan" boycott
              WHEN v.month <= '2022-09' THEN 'covid'        -- 코로나 입국 제한 / COVID entry ban
              WHEN v.month <= '2023-03' THEN 'reopen'       -- 무비자 재개 직후 / reopening
              ELSE 'normal_post' END                        AS period,
         v.visitors, o.outbound,
         v.visitors / o.outbound                            AS japan_share,
         f.krw_per_100jpy,
         strftime(strptime(v.month || '-01', '%Y-%m-%d') - INTERVAL 12 MONTH, '%Y-%m') AS month_ly
  FROM visitors v
  LEFT JOIN outbound o USING (month)
  LEFT JOIN fx       f USING (month)
)
SELECT b.month, b.period, b.visitors, b.outbound, b.japan_share, b.krw_per_100jpy,
       b.visitors / NULLIF(ly.visitors, 0) - 1        AS visitors_yoy,
       b.krw_per_100jpy / fl.krw_per_100jpy - 1       AS fx_yoy
FROM base b
LEFT JOIN visitors ly ON ly.month = b.month_ly
LEFT JOIN fx       fl ON fl.month = b.month_ly
ORDER BY b.month;
