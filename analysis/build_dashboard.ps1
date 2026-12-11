# 대시보드 빌드: template.html에 월별 데이터와 분석 결과를 넣어 한/영 HTML 두 개를 만들고, 홈(index.html)도 최신 환율로 다시 만든다.
# 💡 쉽게 말해: 분석 결과(JSON)를 HTML 한 파일 안에 넣어서, 인터넷 없이도(Plotly 제외) 열리게 만든다.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object Text.UTF8Encoding $false

$panel = Import-Csv (Join-Path $root 'data/monthly_panel.csv') | ForEach-Object {
  $o = [ordered]@{ month = $_.month; period = $_.period }
  foreach ($k in 'visitors', 'outbound', 'japan_share', 'krw_per_100jpy', 'visitors_yoy', 'fx_yoy') {
    $o[$k] = if ($_.$k -eq '' -or $null -eq $_.$k) { $null } else { [double]::Parse($_.$k, [Globalization.CultureInfo]::InvariantCulture) }
  }
  [pscustomobject]$o
}
$panelJson = $panel | ConvertTo-Json -Depth 3 -Compress
$results = [IO.File]::ReadAllText((Join-Path $root 'data/results.json'), [Text.Encoding]::UTF8).Trim([char]0xFEFF)
# 일별 환율(한국은행 ECOS) 최근 90영업일 + 갱신 시각(한국 시간)
$fxCsv = Join-Path $root 'data/fx_daily_ecos.csv'
$fxDaily = if (Test-Path $fxCsv) { @(Import-Csv $fxCsv | Select-Object -Last 90 | ForEach-Object { [ordered]@{ d = $_.date; v = [double]::Parse($_.krw_per_100jpy, [Globalization.CultureInfo]::InvariantCulture) } }) } else { @() }
$fxJson = if ($fxDaily.Count) { ConvertTo-Json -InputObject $fxDaily -Compress } else { '[]' }
$updated = [DateTime]::UtcNow.AddHours(9).ToString('yyyy-MM-dd HH:mm')
$tpl = [IO.File]::ReadAllText((Join-Path $root 'dashboard/template.html'), [Text.Encoding]::UTF8)

foreach ($l in @(@{ lang = 'ko'; file = 'dashboard.ko.html'; title = '엔화가 싸지면 일본 여행은 얼마나 늘까?' },
                 @{ lang = 'en'; file = 'dashboard.html';    title = 'When the yen gets cheaper, how much does Japan travel grow?' })) {
  $html = $tpl.Replace('__LANG__', $l.lang).Replace('__TITLE__', $l.title).Replace('__PANEL__', $panelJson).Replace('__RESULTS__', $results).Replace('__FXDAILY__', $fxJson).Replace('__UPDATED__', $updated)
  [IO.File]::WriteAllText((Join-Path $root "dashboard/$($l.file)"), $html, $utf8)
  "built $($l.file) ($([math]::Round($html.Length / 1KB)) KB)"
}
# 홈 페이지: 최신 환율·KPI를 넣어 index.html 생성 (한/영 전환은 페이지 안에서)
$panelLast = ($panel | Select-Object -Last 1).month
$homeHtml = [IO.File]::ReadAllText((Join-Path $root 'dashboard/home.template.html'), [Text.Encoding]::UTF8)
$homeHtml = $homeHtml.Replace('__RESULTS__', $results).Replace('__FXDAILY__', $fxJson).Replace('__UPDATED__', $updated).Replace('__PANELLAST__', $panelLast).Replace('__PANEL__', $panelJson)
[IO.File]::WriteAllText((Join-Path $root 'dashboard/index.html'), $homeHtml, $utf8)
"built index.html ($([math]::Round($homeHtml.Length / 1KB)) KB)"
