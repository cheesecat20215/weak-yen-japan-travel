param([string]$Out)
# Crawl e-Stat 出入国管理統計 monthly listings (2015-01..latest) and download tables NN-MM-02 and NN-MM-02-2.
$base = 'https://www.e-stat.go.jp/stat-search/files?page=1&layout=datalist&cycle=1&toukei=00250011&tstat=000001012480&tclass1=000001012481&tclass2val=0'
$t = Get-Content (Join-Path $Out 'm1.html') -Raw -Encoding UTF8
$ym = [regex]::Matches($t, 'year=(\d+)&(amp;)?month=(\d+)') | % { [pscustomobject]@{y = [int]$_.Groups[1].Value / 10; m = $_.Groups[3].Value } } |
  sort y, m -Unique | ? { $_.y -ge 2015 }
New-Item -ItemType Directory -Force (Join-Path $Out 'html'), (Join-Path $Out 'xlsx') | Out-Null
$index = @()
foreach ($e in $ym) {
  $mm = '{0:D2}' -f [int]$e.m.Substring(6, 2)
  $key = "$($e.y)-$mm"
  $hf = Join-Path $Out "html\$key.html"
  if (-not (Test-Path $hf)) { curl.exe -s -L -A 'Mozilla/5.0' "$base&year=$($e.y)0&month=$($e.m)&result_back=1" -o $hf }
  $h = (Get-Content $hf -Raw -Encoding UTF8) -replace '\s+', ' '
  foreach ($p in ($h -split '表番号&nbsp;')[1..99]) {
    if (-not $p) { continue }
    $no = [regex]::Match($p, '\d\d-\d\d-[\w-]+').Value
    if ($no -notmatch '-02(-2)?$') { continue }
    $m = [regex]::Match($p, 'statInfId=(\d+)&(amp;)?fileKind=(\d)')
    if (-not $m.Success) { continue }
    $tag = if ($no -like '*-02-2') { 'new' } else { 'all' }
    $f = Join-Path $Out "xlsx\${key}_$tag.xlsx"
    if (-not (Test-Path $f)) { curl.exe -s -L -A 'Mozilla/5.0' "https://www.e-stat.go.jp/stat-search/file-download?statInfId=$($m.Groups[1].Value)&fileKind=$($m.Groups[3].Value)" -o $f }
    $index += [pscustomobject]@{ month = $key; table = $no; kind = $tag; statInfId = $m.Groups[1].Value; fileKind = $m.Groups[3].Value; file = $f }
  }
}
$index | Export-Csv (Join-Path $Out 'estat_file_index.csv') -NoTypeInformation -Encoding UTF8
"months: $($ym.Count); files: $($index.Count)"
