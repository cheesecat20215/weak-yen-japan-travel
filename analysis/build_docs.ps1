# 문서(docx) 생성: 발표 대본(md) + 기술 해설(learn.html 문서 모드)을 Word로 저장한다. Google Drive에 올리면 Google Docs로 열린다.
# 💡 쉽게 말해: 마크다운/HTML → Word 파일. 그림은 파일 안에 넣어(임베드) 어디서 열어도 보인다.
# 필요: Word, Microsoft Edge, 로컬 서버(8765 포트), docs/img 캡처
# -ScriptOnly: 발표 대본 docx만 다시 만든다 (로컬 서버 없이 실행 가능)
param([switch]$ScriptOnly)
$ErrorActionPreference = 'Stop'
# 공개 저장소에 올리므로 Office 파일 작성자(계정 이름)를 프로젝트 이름으로 바꾼다
function Clear-OfficeAuthor([string]$path) {
  Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
  $z = [IO.Compression.ZipFile]::Open($path, 'Update'); $e = $z.GetEntry('docProps/core.xml')
  $r = New-Object IO.StreamReader($e.Open()); $x = $r.ReadToEnd(); $r.Close()
  $x = [regex]::Replace($x, '<dc:creator>.*?</dc:creator>', '<dc:creator>Weak-yen Japan travel</dc:creator>')
  $x = [regex]::Replace($x, '<cp:lastModifiedBy>.*?</cp:lastModifiedBy>', '<cp:lastModifiedBy>Weak-yen Japan travel</cp:lastModifiedBy>')
  $e.Delete(); $n = $z.CreateEntry('docProps/core.xml'); $w = New-Object IO.StreamWriter($n.Open(), (New-Object Text.UTF8Encoding $false)); $w.Write($x); $w.Close(); $z.Dispose()
}$postFix = @()
$root = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path $env:TEMP 'weakyen-docs'; New-Item -ItemType Directory -Force $tmp | Out-Null
$imgAbs = (Join-Path $root 'docs/img').Replace('\', '/')
$CSS = "<style>body{font-family:'Noto Sans KR','Malgun Gothic',sans-serif;font-size:11pt;line-height:1.5;color:#1F2A2A} h1{color:#1F7A74;font-size:22pt} h2{color:#1F7A74;font-size:16pt;border-bottom:1px solid #E1E6E3} h3{font-size:13pt} h4{font-size:12pt;color:#7A5200} .q{background:#F3F6F3;border-left:4px solid #1F7A74;padding:6px 10px;margin:4px 0} td,th{font-size:10pt;vertical-align:top} code{font-family:Consolas;background:#F3F6F3}</style>"

function Inline($s) {
  $s = [Net.WebUtility]::HtmlEncode($s)
  $s = [regex]::Replace($s, '\*\*(.+?)\*\*', '<b>$1</b>')
  $s = [regex]::Replace($s, '`([^`]+)`', '<code>$1</code>')
  $s = [regex]::Replace($s, '\[([^\]]+)\]\(([^)]+)\)', '$1')
  return $s
}
function Md2Html($md, $images) {
  $out = New-Object Text.StringBuilder; $inTable = $false; $list = ''
  foreach ($raw in ($md -split "`r?`n")) {
    $q = $raw.StartsWith('>'); $line = if ($q) { $raw.TrimStart('>').TrimStart() } else { $raw }
    if ($inTable -and -not $line.StartsWith('|')) { [void]$out.Append('</table>'); $inTable = $false }
    if ($list -and -not ($line -match '^(- |\d+\. )')) { [void]$out.Append("</$list>"); $list = '' }
    if ($line -match '^\|') {
      if ($line -match '^\|[\s\-:|]+\|$') { continue }
      $cells = $line.Trim('|').Split('|') | % { Inline $_.Trim() }
      if (-not $inTable) { [void]$out.Append('<table border="1" cellpadding="6" style="border-collapse:collapse;width:100%"><tr>' + (($cells | % { "<th style='background:#F3F6F3'>$_</th>" }) -join '') + '</tr>'); $inTable = $true }
      else { [void]$out.Append('<tr>' + (($cells | % { "<td>$_</td>" }) -join '') + '</tr>') }
      continue
    }
    if ($line -match '^(#{1,4}) (.+)$') { $n = $Matches[1].Length; $txt = $Matches[2]; [void]$out.Append("<h$n>$(Inline $txt)</h$n>")
      foreach ($k in $images.Keys) { if ($txt.StartsWith($k)) { [void]$out.Append("<p><img src='$($images[$k])' style='width:16.5cm'></p>") } }; continue }
    if ($line -eq '---') { [void]$out.Append('<hr>'); continue }
    if ($line -match '^- \[ \] (.+)$') { $line = "- ☐ $($Matches[1])" }
    if ($line -match '^(- |(\d+)\. )(.+)$') { $tag = if ($Matches[2]) { 'ol' } else { 'ul' }; if ($list -ne $tag) { if ($list) { [void]$out.Append("</$list>") }; [void]$out.Append("<$tag>"); $list = $tag }; [void]$out.Append("<li>$(Inline $Matches[3])</li>"); continue }
    if ($line.Trim() -eq '') { continue }
    if ($q) { [void]$out.Append("<p class='q'>$(Inline $line)</p>") } else { [void]$out.Append("<p>$(Inline $line)</p>") }
  }
  if ($inTable) { [void]$out.Append('</table>') }; if ($list) { [void]$out.Append("</$list>") }
  return $out.ToString()
}

$jobs = @()
foreach ($l in 'ko', 'en') {
  # 1) 발표 대본
  $md = [IO.File]::ReadAllText((Join-Path $root $(if ($l -eq 'ko') { 'docs/PRESENTATION.ko.md' } else { 'docs/PRESENTATION.md' })), [Text.Encoding]::UTF8)
  $imgs = [ordered]@{ '1. ' = "file:///$imgAbs/home-$l.png"; '2. ' = "file:///$imgAbs/dash-$l.png"; '3. ' = "file:///$imgAbs/comp-top-$l.png" }
  $html = "<html><head><meta charset='utf-8'>$CSS</head><body>$(Md2Html $md $imgs)</body></html>"
  $p = Join-Path $tmp "script-$l.html"; [IO.File]::WriteAllText($p, $html, (New-Object Text.UTF8Encoding $true))
  $jobs += @{ html = $p; out = Join-Path $root $(if ($l -eq 'ko') { 'docs/발표_대본_엔저여행.docx' } else { 'docs/presentation_script_en.docx' }) }
  if ($ScriptOnly) { continue }
  # 2) 기술 해설 (learn.html 문서 모드를 Edge로 렌더링해 DOM을 받는다)
  $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
  $dumpFile = Join-Path $tmp "dump-$l.html"
  cmd /c "`"$edge`" --headless=new --disable-gpu --user-data-dir=`"$env:TEMP\edge-shot-profile`" --virtual-time-budget=4000 --dump-dom `"http://localhost:8765/learn.html?lang=$l&doc=1`" > `"$dumpFile`" 2>nul"
  $dom = ''; for ($try = 0; $try -lt 40 -and -not $dom.Contains('</html>'); $try++) { try { $dom = [IO.File]::ReadAllText($dumpFile, [Text.Encoding]::UTF8) } catch { }; if (-not $dom.Contains('</html>')) { Start-Sleep -Milliseconds 500 } }   # Edge 하위 프로세스가 파일을 잠깐 잡고 있어 재시도
  $body = [regex]::Match($dom, '<div id="doc">[\s\S]*</div>').Value
  if (-not $body) { throw "learn doc render failed ($l)" }
  $body = $body.Replace('../docs/img/', "file:///$imgAbs/")
  $p2 = Join-Path $tmp "tech-$l.html"; [IO.File]::WriteAllText($p2, "<html><head><meta charset='utf-8'>$CSS</head><body>$body</body></html>", (New-Object Text.UTF8Encoding $true))
  $jobs += @{ html = $p2; out = Join-Path $root $(if ($l -eq 'ko') { 'docs/기술_해설_엔저여행.docx' } else { 'docs/tech_explained_en.docx' }) }
}

$w = New-Object -ComObject Word.Application; $w.Visible = $false; $w.DisplayAlerts = 0
foreach ($j in $jobs) {
  $d = $w.Documents.Open([string]$j.html, $false, $false, $false, '', '', $false, '', '', 7, 65001)   # 7 = 웹 페이지, 65001 = UTF-8
  for ($i = $d.InlineShapes.Count; $i -ge 1; $i--) { $sh = $d.InlineShapes.Item($i); if ($sh.Type -eq 4) { $sh.LinkFormat.SavePictureWithDocument = $true; $sh.LinkFormat.BreakLink() } }   # 4 = 연결된 그림 → 파일 안에 넣기
  if (Test-Path $j.out) { Remove-Item $j.out }
  $postFix += [string]$j.out; $d.SaveAs2([string]$j.out, 16); $d.Close(0)   # 0 = 저장 안 하고 닫기 (인자 없이 닫으면 보이지 않는 저장 확인 창에서 멈춤)
  [Console]::Out.Flush(); "saved $(Split-Path $j.out -Leaf) ($([math]::Round((Get-Item $j.out).Length / 1KB)) KB)"
}
$w.Quit()
foreach ($p in $postFix) { Clear-OfficeAuthor $p }
