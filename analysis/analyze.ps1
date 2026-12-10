# 엔저 → 일본 여행 수요 분석 (PowerShell 5.1, 외부 패키지 없음)
# 입력: data/raw/*.csv  출력: data/monthly_panel.csv, data/results.json
# 💡 쉽게 말해: 환율·방문객·출국자를 월 기준으로 붙이고(조인), 로그-로그 회귀로 "환율 1% → 방문객 몇 %"를 계산한다.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$raw  = Join-Path $root 'data\raw'
$inv  = [Globalization.CultureInfo]::InvariantCulture

# ---------- 1. 데이터 읽기 ----------
function Read-Fred($name) {
  $h = @{}
  Import-Csv (Join-Path $raw "$name.csv") | ForEach-Object {
    $v = $_.$name
    if ($v -and $v -ne '.') { $h[$_.observation_date.Substring(0,7)] = [double]::Parse($v, $inv) }
  }
  $h
}
$krwUsd = Read-Fred 'EXKOUS'
$jpyUsd = Read-Fred 'EXJPUS'
$fx = @{}   # 100엔당 원화
foreach ($m in $krwUsd.Keys) { if ($jpyUsd.ContainsKey($m)) { $fx[$m] = $krwUsd[$m] / $jpyUsd[$m] * 100 } }

$vis = @{}
Import-Csv (Join-Path $raw 'korea_entrants_japan_monthly_estat.csv') | ForEach-Object { $vis[$_.month] = [double]$_.kr_new_entrants_calc }
$out = @{}
Import-Csv (Join-Path $raw 'korea_outbound_departures_monthly.csv') | ForEach-Object { $out[$_.month] = [double]$_.kr_outbound_departures }

function Add-Months([string]$ym, [int]$k) {
  $d = [datetime]::ParseExact("$ym-01", 'yyyy-MM-dd', $inv).AddMonths($k); $d.ToString('yyyy-MM')
}
function Get-Period([string]$m) {
  if ($m -le '2019-06') { 'normal_pre' }
  elseif ($m -le '2020-02') { 'boycott' }
  elseif ($m -le '2022-09') { 'covid' }
  elseif ($m -le '2023-03') { 'reopen' }
  else { 'normal_post' }
}

# ---------- 2. 월별 패널 ----------
$months = $vis.Keys | Sort-Object
$panel = foreach ($m in $months) {
  $prev = Add-Months $m -12
  [pscustomobject]@{
    month          = $m
    period         = Get-Period $m
    visitors       = $vis[$m]
    outbound       = $out[$m]
    japan_share    = if ($out[$m]) { $vis[$m] / $out[$m] } else { $null }
    krw_per_100jpy = [math]::Round($fx[$m], 2)
    visitors_yoy   = if ($vis.ContainsKey($prev) -and $vis[$prev] -gt 0) { $vis[$m] / $vis[$prev] - 1 } else { $null }
    fx_yoy         = if ($fx.ContainsKey($prev)) { $fx[$m] / $fx[$prev] - 1 } else { $null }
  }
}
$panel | Export-Csv (Join-Path $root 'data\monthly_panel.csv') -NoTypeInformation -Encoding UTF8

# ---------- 3. 최소제곱법 (OLS) ----------
function Invoke-Ols([double[][]]$X, [double[]]$y) {
  $n = $y.Length; $p = $X[0].Length
  $A = @(); for ($q = 0; $q -lt $p; $q++) { $A += , (New-Object double[] (2 * $p)) }
  for ($i = 0; $i -lt $p; $i++) {
    for ($j = 0; $j -lt $p; $j++) { $s = 0.0; for ($r = 0; $r -lt $n; $r++) { $s += $X[$r][$i] * $X[$r][$j] }; $A[$i][$j] = $s }
    $A[$i][($p + $i)] = 1.0
  }
  for ($c = 0; $c -lt $p; $c++) {   # 가우스-조던 소거로 (X'X)^-1
    $piv = $c; for ($r = $c + 1; $r -lt $p; $r++) { if ([math]::Abs($A[$r][$c]) -gt [math]::Abs($A[$piv][$c])) { $piv = $r } }
    if ($piv -ne $c) { for ($k = 0; $k -lt 2 * $p; $k++) { $t = $A[$c][$k]; $A[$c][$k] = $A[$piv][$k]; $A[$piv][$k] = $t } }
    $d = $A[$c][$c]; for ($k = 0; $k -lt 2 * $p; $k++) { $A[$c][$k] /= $d }
    for ($r = 0; $r -lt $p; $r++) { if ($r -ne $c) { $f = $A[$r][$c]; if ($f -ne 0) { for ($k = 0; $k -lt 2 * $p; $k++) { $A[$r][$k] -= $f * $A[$c][$k] } } } }
  }
  $xty = New-Object double[] $p
  for ($i = 0; $i -lt $p; $i++) { $s = 0.0; for ($r = 0; $r -lt $n; $r++) { $s += $X[$r][$i] * $y[$r] }; $xty[$i] = $s }
  $b = New-Object double[] $p
  for ($i = 0; $i -lt $p; $i++) { $s = 0.0; for ($j = 0; $j -lt $p; $j++) { $s += $A[$i][($p + $j)] * $xty[$j] }; $b[$i] = $s }
  $ybar = ($y | Measure-Object -Average).Average; $sse = 0.0; $sst = 0.0
  for ($r = 0; $r -lt $n; $r++) { $fit = 0.0; for ($i = 0; $i -lt $p; $i++) { $fit += $X[$r][$i] * $b[$i] }; $sse += [math]::Pow($y[$r] - $fit, 2); $sst += [math]::Pow($y[$r] - $ybar, 2) }
  $s2 = $sse / ($n - $p)
  $se = for ($i = 0; $i -lt $p; $i++) { [math]::Sqrt($A[$i][($p + $i)] * $s2) }
  [pscustomobject]@{ b = $b; se = [double[]]$se; r2 = 1 - $sse / $sst; n = $n }
}

# 정상 기간만 사용 (충격 구간 제외)
$normal = $panel | Where-Object { $_.period -in 'normal_pre', 'normal_post' }

function New-Design($rows, [int]$lag, [string]$target, [switch]$Trend) {
  $X = @(); $y = @()
  foreach ($r in $rows) {
    $fm = Add-Months $r.month (-$lag)
    if (-not $fx.ContainsKey($fm)) { continue }
    $row = New-Object System.Collections.Generic.List[double]
    $row.Add(1.0); $row.Add([math]::Log($fx[$fm]))
    $row.Add($(if ($r.period -eq 'normal_post') { 1.0 } else { 0.0 }))
    $mo = [int]$r.month.Substring(5, 2); for ($k = 2; $k -le 12; $k++) { $row.Add($(if ($mo -eq $k) { 1.0 } else { 0.0 })) }
    if ($Trend) {   # 기간별 선형 추세 (LCC 성장 등 환율과 무관한 흐름)
      $t = ([datetime]::ParseExact("$($r.month)-01", 'yyyy-MM-dd', $inv) - [datetime]'2015-01-01').Days / 365.25
      $row.Add($(if ($r.period -eq 'normal_pre') { $t } else { 0.0 })); $row.Add($(if ($r.period -eq 'normal_post') { $t } else { 0.0 }))
    }
    $X += , $row.ToArray()
    $y += $(if ($target -eq 'share') { [math]::Log($r.japan_share) } else { [math]::Log($r.visitors) })
  }
  , @($X, [double[]]$y)
}

$models = [ordered]@{}
foreach ($spec in @(
    @{ key = 'visitors_season';       target = 'visitors'; trend = $false },
    @{ key = 'visitors_season_trend'; target = 'visitors'; trend = $true },
    @{ key = 'share_season';          target = 'share';    trend = $false },
    @{ key = 'share_season_trend';    target = 'share';    trend = $true })) {
  $d = New-Design $normal 0 $spec.target -Trend:$spec.trend
  $res = Invoke-Ols $d[0] $d[1]
  $models[$spec.key] = [ordered]@{ elasticity = [math]::Round($res.b[1], 3); se = [math]::Round($res.se[1], 3); r2 = [math]::Round($res.r2, 3); n = $res.n }
}

# 시차: 환율이 k개월 먼저 움직였을 때 (방문객, 계절+기간 더미)
$lags = foreach ($k in 0..6) {
  $d = New-Design $normal $k 'visitors'; $res = Invoke-Ols $d[0] $d[1]
  $d2 = New-Design $normal $k 'share'; $res2 = Invoke-Ols $d2[0] $d2[1]
  [ordered]@{ lag = $k; elasticity = [math]::Round($res.b[1], 3); se = [math]::Round($res.se[1], 3); r2 = [math]::Round($res.r2, 3); share_elasticity = [math]::Round($res2.b[1], 3); share_r2 = [math]::Round($res2.r2, 3) }
}

# 환율 구간별 일본 점유율 (정상 기간)
$bands = foreach ($b in @(@{ name = 'lt900'; lo = 0; hi = 900 }, @{ name = '900to1000'; lo = 900; hi = 1000 }, @{ name = 'ge1000'; lo = 1000; hi = 99999 })) {
  $g = $normal | Where-Object { $_.krw_per_100jpy -ge $b.lo -and $_.krw_per_100jpy -lt $b.hi }
  [ordered]@{ band = $b.name; months = @($g).Count
    avg_share = [math]::Round((($g | Measure-Object japan_share -Average).Average), 4)
    avg_visitors = [math]::Round((($g | Measure-Object visitors -Average).Average)) }
}

# 충격 크기
function Get-AvgYoy($from, $to) { (($panel | Where-Object { $_.month -ge $from -and $_.month -le $to -and $_.visitors_yoy -ne $null }) | Measure-Object visitors_yoy -Average).Average }
$v2019 = @{}; $panel | Where-Object { $_.month -like '2019-*' } | ForEach-Object { $v2019[$_.month.Substring(5)] = $_.visitors }
$v2018 = @{}; $panel | Where-Object { $_.month -like '2018-*' } | ForEach-Object { $v2018[$_.month.Substring(5)] = $_.visitors }
$recover = $panel | Where-Object { $_.month -ge '2022-10' -and $_.visitors -ge $v2018[$_.month.Substring(5)] } | Select-Object -First 1
$covidLow = $panel | Where-Object { $_.period -eq 'covid' } | Sort-Object visitors | Select-Object -First 1
$shocks = [ordered]@{
  boycott_avg_yoy   = [math]::Round((Get-AvgYoy '2019-08' '2020-01'), 3)
  covid_min_month   = $covidLow.month; covid_min_visitors = $covidLow.visitors
  recovered_to_2018 = $recover.month
}

# 연간 합계
$annual = $panel | Group-Object { $_.month.Substring(0, 4) } | ForEach-Object {
  [ordered]@{ year = $_.Name; visitors = ($_.Group | Measure-Object visitors -Sum).Sum
    outbound = ($_.Group | Measure-Object outbound -Sum).Sum
    avg_fx = [math]::Round((($_.Group | Measure-Object krw_per_100jpy -Average).Average), 1); months = $_.Count }
}

# KPI
$last = $panel[-1]
$fxMonths = $fx.Keys | Sort-Object; $fxLast = $fxMonths[-1]
$fx5 = ($fxMonths | Where-Object { $_ -gt (Add-Months $fxLast -60) } | ForEach-Object { $fx[$_] } | Measure-Object -Average).Average
$kpi = [ordered]@{
  latest_month = $last.month; latest_visitors = $last.visitors; latest_yoy = [math]::Round($last.visitors_yoy, 4)
  fx_month = $fxLast; fx_now = [math]::Round($fx[$fxLast], 1); fx_5y_avg = [math]::Round($fx5, 1)
  fx_vs_5y = [math]::Round($fx[$fxLast] / $fx5 - 1, 4)
  ytd_visitors_2026 = ($panel | Where-Object { $_.month -like '2026-*' } | Measure-Object visitors -Sum).Sum
  ytd_visitors_2025_same = ($panel | Where-Object { $_.month -ge '2025-01' -and $_.month -le ('2025-' + $last.month.Substring(5)) } | Measure-Object visitors -Sum).Sum
}

# ---------- 4. 전년 동월 대비(YoY) 로그 차분 모델 — 메인 결과 ----------
# 💡 쉽게 말해: "작년 같은 달보다 환율이 몇 % 변했을 때, 방문객은 작년 같은 달보다 몇 % 변했나"의 기울기.
#    같은 달끼리 비교하니 계절성이 사라지고, 기간마다 다른 수준(LCC 붐·코로나 이후 구조 변화)도 상쇄된다.
$vm = @{}; $sm = @{}; foreach ($r in $panel) { $vm[$r.month] = $r.visitors; $sm[$r.month] = $r.japan_share }
function Get-Slope([double[]]$x, [double[]]$y) {
  $n = $x.Length; $mx = ($x | Measure-Object -Average).Average; $my = ($y | Measure-Object -Average).Average
  $sxy = 0.0; $sxx = 0.0; for ($i = 0; $i -lt $n; $i++) { $sxy += ($x[$i] - $mx) * ($y[$i] - $my); $sxx += [math]::Pow($x[$i] - $mx, 2) }
  $b = $sxy / $sxx; $sse = 0.0; $sst = 0.0
  for ($i = 0; $i -lt $n; $i++) { $sse += [math]::Pow($y[$i] - $my - $b * ($x[$i] - $mx), 2); $sst += [math]::Pow($y[$i] - $my, 2) }
  [ordered]@{ elasticity = [math]::Round($b, 3); se = [math]::Round([math]::Sqrt($sse / ($n - 2) / $sxx), 3); r2 = [math]::Round(1 - $sse / $sst, 3); n = $n }
}
function Get-YoyModel($from, $to, [int]$lag, [string]$target) {
  $ms = $panel | Where-Object { $_.month -ge $from -and $_.month -le $to } | ForEach-Object month
  $x = [double[]]($ms | ForEach-Object { [math]::Log($fx[(Add-Months $_ (-$lag))] / $fx[(Add-Months $_ (-12 - $lag))]) })
  $src = if ($target -eq 'share') { $sm } else { $vm }
  $y = [double[]]($ms | ForEach-Object { [math]::Log($src[$_] / $src[(Add-Months $_ -12)]) })
  Get-Slope $x $y
}
# pre: 2016-01~2019-06 (전년도 2015~2018도 정상), post: 2024-04~ (전년 비교 대상이 2023-04 이후 정상 기간)
$yoy = [ordered]@{
  pre  = [ordered]@{ window = '2016-01~2019-06'; lags = @(foreach ($k in 0..6) { $m = Get-YoyModel '2016-01' '2019-06' $k 'visitors'; $m.lag = $k; $m }) }
  post = [ordered]@{ window = "2024-04~$($panel[-1].month)"; lags = @(foreach ($k in 0..6) { $m = Get-YoyModel '2024-04' $panel[-1].month $k 'visitors'; $m.lag = $k; $m }) }
  post_share       = Get-YoyModel '2024-04' $panel[-1].month 0 'share'
  post_2025_only   = Get-YoyModel '2025-01' $panel[-1].month 0 'visitors'
}
# ---------- 5. 상관관계 검증 — "엔화가 싸지면 여행객이 진짜 늘었나?" ----------
# 💡 쉽게 말해: 상관계수 r은 두 숫자가 같이 움직이는 정도(−1~+1). 환율(원/100엔)이 내려갈 때 방문객이 오르면 r은 음수.
#    p값은 "사실 아무 관계도 없는데 우연히 이만큼 나올 확률". 0.05보다 작으면 우연으로 보기 어렵다.
function Get-TwoSidedP([double]$tv, [int]$df) {   # t분포 양측 p값 = |t| 바깥 넓이 ÷ 전체 넓이 (심프슨 수치 적분, 0~400)
  $area = New-Object double[] 2; $lims = @([math]::Abs($tv), 0.0)
  for ($k = 0; $k -lt 2; $k++) { $lo = $lims[$k]; $hi = 400.0; $m = 4000; $h = ($hi - $lo) / $m; $s = 0.0
    for ($i = 0; $i -le $m; $i++) { $xv = $lo + $i * $h; $w = if ($i -eq 0 -or $i -eq $m) { 1 } elseif ($i % 2 -eq 1) { 4 } else { 2 }; $s += $w * [math]::Pow(1 + $xv * $xv / $df, - ($df + 1) / 2.0) }
    $area[$k] = $s * $h / 3 }
  $area[0] / $area[1]
}
function Get-Corr($from, $to) {
  $ms = @($panel | Where-Object { $_.month -ge $from -and $_.month -le $to } | ForEach-Object month)
  $x = [double[]]($ms | ForEach-Object { [math]::Log($fx[$_] / $fx[(Add-Months $_ -12)]) }); $y = [double[]]($ms | ForEach-Object { [math]::Log($vm[$_] / $vm[(Add-Months $_ -12)]) })
  $n = $x.Length; $mx = ($x | Measure-Object -Average).Average; $my = ($y | Measure-Object -Average).Average; $sxy = 0.0; $sxx = 0.0; $syy = 0.0
  for ($i = 0; $i -lt $n; $i++) { $sxy += ($x[$i] - $mx) * ($y[$i] - $my); $sxx += [math]::Pow($x[$i] - $mx, 2); $syy += [math]::Pow($y[$i] - $my, 2) }
  $r = $sxy / [math]::Sqrt($sxx * $syy); $tv = $r * [math]::Sqrt(($n - 2) / (1 - $r * $r))
  # 엔화가 작년보다 싸진 달 vs 비싸진 달의 방문객 변화 평균 (단순 비교)
  $cheap = @(); $dear = @(); for ($i = 0; $i -lt $n; $i++) { if ($x[$i] -lt 0) { $cheap += [math]::Exp($y[$i]) - 1 } else { $dear += [math]::Exp($y[$i]) - 1 } }
  [ordered]@{ window = "$from~$to"; r = [math]::Round($r, 3); t = [math]::Round($tv, 2); p = [math]::Round((Get-TwoSidedP $tv ($n - 2)), 8); n = $n
    cheaper_months = $cheap.Count; cheaper_avg_visitors_yoy = $(if ($cheap.Count) { [math]::Round(($cheap | Measure-Object -Average).Average, 4) } else { $null })
    pricier_months = $dear.Count; pricier_avg_visitors_yoy = $(if ($dear.Count) { [math]::Round(($dear | Measure-Object -Average).Average, 4) } else { $null })
    series = @(for ($i = 0; $i -lt $n; $i++) { [ordered]@{ m = $ms[$i]; fx = [math]::Round([math]::Exp($x[$i]) - 1, 4); v = [math]::Round([math]::Exp($y[$i]) - 1, 4) } }) }   # 화면용: 월, 환율 변화, 방문객 변화 (전년 같은 달 대비)
}
$corr = [ordered]@{ post = Get-Corr '2024-04' $panel[-1].month; pre = Get-Corr '2016-01' '2019-06' }
$e = $yoy.post.lags[0].elasticity
$kpi.headline_elasticity = $e
$kpi.visitors_change_per_10pct_cheaper = [math]::Round([math]::Pow(0.9, $e) - 1, 4)
$kpi.value_index_implied_change = [math]::Round([math]::Exp($e * [math]::Log($fx[$fxLast] / $fx5)) - 1, 4)
$pre = $annual | Where-Object { $_.year -le '2018' }; $now = $annual | Where-Object { $_.year -ge '2023' }
$kpi.japan_share_2015_2018 = [math]::Round(($pre | ForEach-Object { $_.visitors } | Measure-Object -Sum).Sum / ($pre | ForEach-Object { $_.outbound } | Measure-Object -Sum).Sum, 4)
$kpi.japan_share_2023_latest = [math]::Round(($now | ForEach-Object { $_.visitors } | Measure-Object -Sum).Sum / ($now | ForEach-Object { $_.outbound } | Measure-Object -Sum).Sum, 4)

$result = [ordered]@{ generated = (Get-Date -Format 'yyyy-MM-dd'); kpi = $kpi; yoy = $yoy; corr = $corr; level_models_reference = $models; level_lags_reference = $lags; bands = $bands; shocks = $shocks; annual = $annual }
$result | ConvertTo-Json -Depth 6 | Out-File (Join-Path $root 'data\results.json') -Encoding utf8
$result | ConvertTo-Json -Depth 6
