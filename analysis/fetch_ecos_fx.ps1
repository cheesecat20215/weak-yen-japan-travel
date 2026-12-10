# 한국은행 ECOS에서 원/100엔 일별 환율(매매기준율)을 받아 data/fx_daily_ecos.csv에 이어 붙인다.
# 💡 쉽게 말해: "어제까지 받은 날짜 다음부터 오늘까지"만 새로 받아서 붙인다(증분 수집). GitHub Actions가 매일 실행한다.
#
# 인증키: 환경변수 ECOS_API_KEY (GitHub Secrets). 없으면 ECOS 공개 테스트 키 'sample'(요청당 10건 제한)로 동작한다.
# 통계표 731Y001(주요국 통화의 대원화환율) · 항목 0000002(원/일본엔 100엔)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$csv = Join-Path $root 'data/fx_daily_ecos.csv'
$key = $env:ECOS_API_KEY
if ([string]::IsNullOrWhiteSpace($key)) { $key = 'sample'; Write-Host '::warning::ECOS_API_KEY가 없어 테스트 키(sample, 요청당 10건)로 수집합니다.' }

$kst = [DateTime]::UtcNow.AddHours(9).Date
$data = [ordered]@{}
if (Test-Path $csv) { Import-Csv $csv | ForEach-Object { $data[$_.date] = [double]$_.krw_per_100jpy } }

# 시작일: 처음이면 120일 전부터, 아니면 마지막 날짜 3일 전부터(정정 값 반영)
$start = if ($data.Count -eq 0) { $kst.AddDays(-120) } else { ([datetime]($data.Keys | Sort-Object | Select-Object -Last 1)).AddDays(-3) }
$step = if ($key -eq 'sample') { 12 } else { 400 }; $max = if ($key -eq 'sample') { 10 } else { 1000 }   # sample 키는 10건 제한 → 12일(영업일 ≤10) 단위로 나눠 요청
$added = 0

for ($s = $start; $s -le $kst; $s = $s.AddDays($step + 1)) {
  $e = $s.AddDays($step); if ($e -gt $kst) { $e = $kst }
  $url = "https://ecos.bok.or.kr/api/StatisticSearch/$key/json/kr/1/$max/731Y001/D/$($s.ToString('yyyyMMdd'))/$($e.ToString('yyyyMMdd'))/0000002"
  $r = Invoke-RestMethod $url -TimeoutSec 60
  if ($r.RESULT) {  # 데이터 없음(주말·휴일만 있는 구간) 등
    if ($r.RESULT.CODE -ne 'INFO-200') { throw "ECOS 오류 $($r.RESULT.CODE): $($r.RESULT.MESSAGE)" }
    continue
  }
  foreach ($row in $r.StatisticSearch.row) {
    $d = '{0}-{1}-{2}' -f $row.TIME.Substring(0, 4), $row.TIME.Substring(4, 2), $row.TIME.Substring(6, 2)
    if (-not $data.Contains($d)) { $added++ }
    $data[$d] = [double]$row.DATA_VALUE
  }
}

$rows = $data.Keys | Sort-Object | ForEach-Object { [pscustomobject]@{ date = $_; krw_per_100jpy = $data[$_] } }
# Windows PowerShell 5와 리눅스 pwsh 7에서 같은 파일이 나오도록 BOM 없는 UTF-8 + LF로 저장
[IO.File]::WriteAllText($csv, ((($rows | ConvertTo-Csv -NoTypeInformation) -join "`n") + "`n"), (New-Object Text.UTF8Encoding $false))
Write-Host "ECOS 원/100엔: 새로 $added 일 추가, 총 $($rows.Count) 일, 최신 $($rows[-1].date) = $($rows[-1].krw_per_100jpy)"
