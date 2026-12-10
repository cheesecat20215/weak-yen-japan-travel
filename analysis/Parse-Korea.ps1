param([string]$Dir)
# Extract the 韓国 row from each downloaded e-Stat table: first two numeric cells.
# all-table: 総数 (all foreign entrants) and うち再入国者; new-table: 総数 (新規入国).
Add-Type -AssemblyName System.IO.Compression.FileSystem
function Get-KoreaRow([string]$Path) {
  $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
  try {
    $e = $zip.GetEntry('xl/sharedStrings.xml'); $r = New-Object System.IO.StreamReader($e.Open()); [xml]$x = $r.ReadToEnd(); $r.Close()
    $ss = @(foreach ($si in $x.sst.si) { (($si.SelectNodes('.//*[local-name()="t"]') | % { $_.InnerText }) -join '') })
    $k = [array]::IndexOf($ss, ($ss | ? { $_ -match '^\s*韓\s*国' } | select -First 1))
    $sheet = $zip.Entries | ? { $_.FullName -like 'xl/worksheets/sheet*.xml' } | sort FullName | select -First 1
    $r = New-Object System.IO.StreamReader($sheet.Open()); [xml]$x = $r.ReadToEnd(); $r.Close()
    # header columns: first cell whose text starts with 総...数, and first containing 再入国
    $colTot = $null; $colRe = $null
    foreach ($row in $x.worksheet.sheetData.row) {
      foreach ($c in $row.c) {
        if ($c.t -ne 's') { continue }
        $s = $ss[[int]$c.v]; $col = $c.r -replace '\d', ''
        if (-not $colTot -and $s -match '^\s*総\s*数') { $colTot = $col }
        if (-not $colRe -and $s -match '再入国') { $colRe = $col }
      }
      if (@($row.c | ? { $_.t -eq 's' -and [int]$_.v -eq $k }).Count -gt 0) {
        $tot = ($row.c | ? { ($_.r -replace '\d', '') -eq $colTot }).v
        $re = if ($colRe) { ($row.c | ? { ($_.r -replace '\d', '') -eq $colRe }).v } else { $null }
        return @([int64]$tot, $(if ($re -ne $null) { [int64]$re } else { $null }))
      }
    }
  } finally { $zip.Dispose() }
}
$idx = Import-Csv (Join-Path $Dir 'estat_file_index.csv')
$out = foreach ($g in ($idx | group month | sort Name)) {
  $a = $g.Group | ? kind -eq 'all' | select -First 1
  $n = $g.Group | ? kind -eq 'new' | select -First 1
  $va = if ($a) { Get-KoreaRow $a.file }
  $vn = if ($n) { (Get-KoreaRow $n.file)[0] }
  [pscustomobject]@{
    month = $g.Name
    kr_entrants_total = $va[0]
    kr_reentrants = $va[1]
    kr_new_entrants_calc = if ($va) { $va[0] - $va[1] } else { $null }
    kr_new_entrants_table = $vn
    table_all = $a.table; statInfId_all = $a.statInfId; table_new = $n.table; statInfId_new = $n.statInfId
  }
}
$out | Export-Csv (Join-Path $Dir 'korea_entrants_japan_monthly_estat.csv') -NoTypeInformation -Encoding UTF8
$out | ft month, kr_entrants_total, kr_reentrants, kr_new_entrants_calc, kr_new_entrants_table -AutoSize | Out-String -Width 200
