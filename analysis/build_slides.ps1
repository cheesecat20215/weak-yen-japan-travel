# 발표 슬라이드(pptx) 생성: PowerPoint COM으로 한/영 2개를 만든다. 대본은 발표자 노트에 들어간다.
# 💡 쉽게 말해: 슬라이드 = 화면 캡처 + 핵심 숫자, 말할 내용 = 노트. Google Drive에 올리면 Google Slides로 열린다.
# 실행: powershell -ExecutionPolicy Bypass -File analysis/build_slides.ps1  (먼저 docs/img 캡처가 있어야 함)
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
$img = Join-Path $root 'docs/img'
$FONT = 'Noto Sans KR'   # Google Slides에 있는 한글 글꼴
function C($hex) { $h = $hex.TrimStart('#'); [int]("0x" + $h.Substring(4,2)) * 65536 + [int]("0x" + $h.Substring(2,2)) * 256 + [int]("0x" + $h.Substring(0,2)) }
$TEAL = C '1F7A74'; $INK = C '1F2A2A'; $MUTED = C '5B6866'; $MUST = C 'D9A520'; $GOLD = C '7A5200'; $CREAM = C 'FFF3D1'; $SOFT = C 'F3F6F3'; $LINE = C 'E1E6E3'; $RED = C 'C2553D'; $WHITE = C 'FFFFFF'; $SAGE = C '7FA882'

function Box($s, $l, $t, $w, $h, $fill, $round = $true) {
  $b = $s.Shapes.AddShape($(if ($round) { 5 } else { 1 }), $l, $t, $w, $h); $b.Fill.ForeColor.RGB = $fill; $b.Line.Visible = 0
  if ($round) { $b.Adjustments.Item(1) = 0.08 }; $b.TextFrame.TextRange.Text = ''; return $b
}
function Txt($s, $text, $l, $t, $w, $h, $size, $color = $INK, $bold = $false, $align = 1) {
  $x = $s.Shapes.AddTextbox(1, $l, $t, $w, $h); $x.TextFrame.WordWrap = -1; $x.TextFrame.AutoSize = 0
  $x.TextFrame.MarginLeft = 0; $x.TextFrame.MarginRight = 0; $x.TextFrame.MarginTop = 0; $x.TextFrame.MarginBottom = 0
  $r = $x.TextFrame.TextRange; $r.Text = $text; $r.Font.Name = $FONT; $r.Font.Size = $size; $r.Font.Color.RGB = $color; $r.Font.Bold = [int]$bold; $r.ParagraphFormat.Alignment = $align
  return $x
}
function Bullets($s, $items, $l, $t, $w, $h, $size = 18, $gap = 10) {
  $x = Txt $s (($items | % { $_ }) -join "`r") $l $t $w $h $size $INK
  $x.TextFrame.TextRange.ParagraphFormat.SpaceAfter = $gap; return $x
}
function Head($s, $no, $title, $sub) {
  Box $s 0 0 960 6 $TEAL $false | Out-Null
  if ($no) { $n = Box $s 40 30 44 30 $TEAL; $n.TextFrame.TextRange.Text = $no; $n.TextFrame.TextRange.Font.Name = $FONT; $n.TextFrame.TextRange.Font.Size = 14; $n.TextFrame.TextRange.Font.Bold = 1; $n.TextFrame.TextRange.Font.Color.RGB = $WHITE }
  Txt $s $title $(if ($no) { 96 } else { 40 }) 28 820 40 26 $INK $true | Out-Null
  if ($sub) { Txt $s $sub 40 72 880 24 14 $MUTED | Out-Null }
}
function Pic($s, $name, $l, $t, $w) { $p = $s.Shapes.AddPicture((Join-Path $img $name), 0, -1, $l, $t); $r = $p.Height / $p.Width; $p.Width = $w; $p.Height = $w * $r; $p.Line.Visible = -1; $p.Line.ForeColor.RGB = $LINE; $p.Line.Weight = 1; return $p }
function Money($s, $text, $l, $t, $w, $h, $size) { $b = Box $s $l $t $w $h $CREAM; $b.Line.Visible = -1; $b.Line.ForeColor.RGB = (C 'F1D48A'); $r = $b.TextFrame.TextRange; $r.Text = $text; $r.Font.Name = $FONT; $r.Font.Size = $size; $r.Font.Bold = 1; $r.Font.Color.RGB = $GOLD; return $b }
function Notes($s, $text) { $s.NotesPage.Shapes.Placeholders.Item(2).TextFrame.TextRange.Text = $text }

$pp = New-Object -ComObject PowerPoint.Application
foreach ($lang in 'ko', 'en') {
  $K = $lang -eq 'ko'; function T($ko, $en) { if ($K) { $ko } else { $en } }
  $pres = $pp.Presentations.Add(0); $pres.PageSetup.SlideWidth = 960; $pres.PageSetup.SlideHeight = 540
  $i = 0; function New-Slide { $script:i++; return $pres.Slides.Add($script:i, 12) }

  # 1 title
  $s = New-Slide; $bg = Box $s 0 0 960 540 $TEAL $false
  Txt $s (T '그로스 데이터 분석 포트폴리오' 'GROWTH DATA ANALYSIS PORTFOLIO') 60 120 840 24 14 (C 'CFE8E5') $true | Out-Null
  Txt $s (T "엔화가 싸지면`r일본 여행은 얼마나 늘까?" "When the yen gets cheaper,`rhow much does Japan travel grow?") 60 160 840 140 40 $WHITE $true | Out-Null
  Txt $s (T '방일 한국인 × 원/엔 환율 · 2015~2026 월별 데이터 · 평일 자동 갱신' 'Korean visitors to Japan × KRW/JPY · monthly data 2015–2026 · auto-refreshed on weekdays') 60 330 840 24 16 (C 'E6F2F0') | Out-Null
  Txt $s '¥' 760 250 200 300 220 (C '3A9189') $true | Out-Null
  Notes $s (T "안녕하세요. 오늘 발표할 주제는 '엔화가 싸지면 일본 여행은 얼마나 늘까?'입니다. 요즘 '엔저라서 일본 간다'는 말을 많이 듣는데, 이게 실제로 숫자로 얼마나 되는지 직접 재 봤습니다." "Hi everyone. My topic today is 'When the yen gets cheaper, how much does Japan travel grow?' We often hear 'the yen is cheap, so let's go to Japan.' I wanted to measure how big that effect really is, in numbers.")

  # 2 conclusion
  $s = New-Slide; Head $s '' (T '결론부터' 'The conclusion first') (T '2024년 4월 이후 데이터 기준' 'Based on data since April 2024')
  Txt $s (T '엔화가 10% 싸졌을 때, 일본에 간 한국인은' 'When the yen got 10% cheaper, Korean visitors to Japan were') 40 140 880 30 22 $MUTED | Out-Null
  Txt $s '+16%' 40 180 460 150 120 $TEAL $true | Out-Null
  Txt $s (T '늘었다' 'higher') 420 270 200 40 28 $TEAL $true | Out-Null
  $c = Box $s 620 170 300 170 $SOFT; Txt $s (T '환율 탄력성' 'FX elasticity') 645 190 260 24 16 $MUTED $true | Out-Null; Txt $s '−1.40' 645 215 260 70 54 $INK $true | Out-Null
  Txt $s (T '환율 1% ↔ 방문객 1.4% 반대로' 'FX 1% ↔ visitors 1.4%, opposite way') 645 295 260 40 14 $MUTED | Out-Null
  Txt $s (T '⚠️ 함께 움직인 관계(연관)이며 인과를 증명하지 않음 · 예측이 아님' '⚠️ Association, not proof of causation · not a forecast') 40 440 880 24 14 $MUTED | Out-Null
  Notes $s (T "결론부터 말씀드리겠습니다. 2024년 4월 이후 데이터로 보면, 엔화가 10% 싸졌을 때 일본에 간 한국인은 약 16% 늘었습니다. 이 관계를 '탄력성'이라고 하는데, 값이 −1.40입니다. 환율이 1% 움직이면 방문객이 1.4% 반대로 움직였다는 뜻입니다." "Let me start with the conclusion. Since April 2024, when the yen got 10% cheaper, Korean visitors to Japan rose by about 16%. This relationship is called elasticity, and it's −1.40: a 1% move in the exchange rate went with a 1.4% move in visitors, in the opposite direction.")

  # 3 home screenshot
  $s = New-Slide; Head $s '1' (T '홈: 오늘의 엔화' 'Home: today''s yen') (T '한국은행 API에서 평일 18시마다 자동으로 받아 온다' 'Pulled automatically from the Bank of Korea API every weekday at 18:00')
  Pic $s "home-$lang.png" 40 108 620 | Out-Null
  Money $s (T '100엔 = 819원' '100 JPY = 819 KRW') 690 120 230 50 22 | Out-Null
  Bullets $s @((T '5년 평균 937원보다 12.6% 저렴' '12.6% cheaper than the 5-yr avg of 937'), (T '여행 가성비 지수 +21% (과거 패턴 기준 참고치)' 'Travel value index +21% (past-pattern reference)'), (T '사람 손 없이 매일 갱신 → 운영비 0원' 'Refreshes with no manual work → $0 to run')) 690 190 240 260 15 12 | Out-Null
  Notes $s (T "오른쪽은 오늘의 엔화입니다. 오늘 100엔은 819원으로, 5년 평균 937원보다 12.6% 쌉니다. 이 숫자는 제가 손으로 넣은 게 아니라, 한국은행 API에서 평일 저녁 6시마다 자동으로 받아 옵니다. 아래 '여행 가성비 지수 +21%'는 '과거 패턴이 그대로라면 방문객이 이만큼 많을 수 있다'는 참고치입니다. 예측은 아닙니다." "On the right is today's yen. Today 100 yen costs 819 won, 12.6% cheaper than the five-year average of 937 won. I don't type this in by hand. It's pulled automatically from the Bank of Korea API every weekday at 6 p.m. The 'travel value index +21%' is a reference: if the past pattern holds, visitors could be about that much higher. It is not a forecast.")

  # 4 KPIs
  $s = New-Slide; Head $s '1' (T '핵심 숫자 4개' 'Four key numbers') ''
  $kp = @(@((T '2026년 1~9월 방일 한국인' 'Korean visitors, Jan–Sep 2026'), (T '807만 명' '8.07M'), (T '전년 같은 기간 대비 +22.1%' '+22.1% vs same period 2025')),
         @((T '환율 탄력성 (2024.04~)' 'FX elasticity (since 2024-04)'), '−1.40', (T '엔화 10%↓ → 방문객 +16%' 'yen −10% → visitors +16%')),
         @((T '해외여행 중 일본 비중' 'Japan''s share of trips abroad'), '31.8%', (T '2015~2018년 23.8%에서 상승' 'up from 23.8% in 2015–2018')),
         @((T '지금 운영 비용' 'Running cost today'), (T '월 $0' '$0/mo'), (T 'GitHub Actions 무료 한도 안' 'within GitHub Actions'' free tier')))
  for ($j = 0; $j -lt 4; $j++) { $x = 40 + $j * 225; $b = Box $s $x 150 205 220 $(if ($j -eq 1) { (C 'E8F3F1') } else { $SOFT })
    Txt $s $kp[$j][0] ($x + 16) 170 175 40 14 $MUTED $true | Out-Null
    if ($j -eq 3) { Money $s $kp[$j][1] ($x + 16) 225 150 56 30 | Out-Null } else { Txt $s $kp[$j][1] ($x + 16) 220 180 60 40 $(if ($j -eq 1) { $TEAL } else { $INK }) $true | Out-Null }
    Txt $s $kp[$j][2] ($x + 16) 300 175 50 13 $MUTED | Out-Null }
  Notes $s (T "핵심 숫자 네 가지입니다. 올해 1~9월 일본에 간 한국인은 807만 명으로, 작년 같은 기간보다 22.1% 늘었습니다. 해외여행 중 일본 비중은 23.8%에서 31.8%로 올랐습니다. 그리고 이걸 돌리는 비용은 한 달 0원입니다." "Four key numbers. From January to September this year, 8.07 million Koreans visited Japan, up 22.1% on the same period last year. Japan's share of Korean trips abroad rose from 23.8% to 31.8%. And running all of this costs `$0 a month.")

  # 4b correlation proof
  $s = New-Slide; Head $s '1' (T '진짜 그런가? 상관계수 r = −0.78' 'Is it real? Correlation r = −0.78') (T '2024.04~2026.09 30개월 · 점 하나 = 한 달 · 전년 같은 달 대비 변화' '30 months, 2024-04 to 2026-09 · one dot = one month · changes vs the same month last year')
  Pic $s "corr-$lang.png" 40 108 880 | Out-Null
  Txt $s (T '💡 엔화가 싸진 달엔 방문객이 평균 +27.7%, 비싸진 달엔 +9.3% → 약 3배 · p < 0.001 (우연일 확률 0.1% 미만)' '💡 Cheaper-yen months: visitors +27.7% on average; pricier months: +9.3% → about 3× · p < 0.001') 40 420 880 40 15 $TEAL $true | Out-Null
  Notes $s (T "그럼 이게 진짜 관계일까요? 30개월을 한 달씩 점으로 찍었습니다. 오른쪽일수록 엔화가 작년보다 쌌던 달, 위로 갈수록 일본 간 사람이 많이 늘어난 달입니다. 점들이 오른쪽 위로 올라가죠. 상관계수가 −0.78, p값은 0.001 미만이라 우연으로 보기 어렵습니다. 쉽게 말해, 엔화가 싸진 달엔 방문객이 평균 27.7%, 비싸진 달엔 9.3% 늘어서 약 3배 차이가 났습니다." "But is this a real relationship? I plotted each of the 30 months as a dot. Further right means the yen was cheaper than a year earlier; higher means more people went to Japan. The dots rise to the right. The correlation is −0.78 and the p-value is below 0.001, so it's hard to put down to chance. In plain words: in months the yen got cheaper, visitors rose 27.7% on average; in months it got pricier, 9.3%, about a 3× gap.")

  # 5 data pipeline
  $s = New-Slide; Head $s '1' (T '데이터는 진짜 들어오나요?' 'Is the data actually flowing?') (T '💡 일별 환율은 자동, 월별 방문객 통계는 수동, 실시간·사용자 데이터는 계획' '💡 Daily FX: automated · monthly visitor stats: manual · real-time and user data: planned')
  $rows = @(@('🟢', (T '일별 환율' 'Daily FX'), (T '한국은행 ECOS API → GitHub Actions 평일 18시' 'Bank of Korea ECOS API → GitHub Actions, weekdays 18:00'), $TEAL),
            @('🟡', (T '방일 한국인 · 출국자 (월)' 'Visitors & departures (monthly)'), (T '일본 e-Stat · 관광지식정보시스템, 발표 2~3개월 지연 → 수동' 'Japan e-Stat · Tourism Knowledge Info System; published 2–3 months late → manual'), $MUST),
            @('⚪', (T '실시간 환율 · 사용자 데이터' 'Real-time FX · user data'), (T '서비스 단계(v2)에서 추가' 'Added in the service stage (v2)'), (C '8A9592')))
  for ($j = 0; $j -lt 3; $j++) { $y = 120 + $j * 56; Box $s 40 $y 440 48 $SOFT | Out-Null; Txt $s "$($rows[$j][0])  $($rows[$j][1])" 54 ($y + 6) 420 20 15 $INK $true | Out-Null; Txt $s $rows[$j][2] 82 ($y + 27) 390 20 11 $MUTED | Out-Null }
  $steps = @((T '받기' 'Fetch'), (T '검증' 'Validate'), (T '저장' 'Store'), (T '가공' 'Process'), (T '화면' 'Publish'))
  $desc = @((T 'ECOS API 요청, 마지막 날짜 3일 전부터' 'ECOS API, from 3 days before the last date'), (T '빈 값 제거, 같은 날짜 덮어쓰기 (멱등)' 'drop blanks, overwrite same dates (idempotent)'), (T 'CSV에 합쳐 커밋 = 백업' 'merge into CSV, commit = backup'), (T '전년 같은 달 대비 → 회귀로 탄력성' 'YoY changes → regression for elasticity'), (T 'HTML 대시보드·홈 다시 빌드' 'rebuild the HTML dashboard and home'))
  for ($j = 0; $j -lt 5; $j++) { $y = 120 + $j * 62; $n = Box $s 510 $y 34 34 $TEAL; $n.TextFrame.TextRange.Text = "$($j+1)"; $n.TextFrame.TextRange.Font.Name = $FONT; $n.TextFrame.TextRange.Font.Bold = 1; $n.TextFrame.TextRange.Font.Size = 14
    Txt $s $steps[$j] 556 ($y + 2) 360 22 17 $INK $true | Out-Null; Txt $s $desc[$j] 556 ($y + 26) 380 22 13 $MUTED | Out-Null }
  Txt $s (T '⚠️ 지금은 ECOS 테스트 키로 수집 중 → 정식 인증키 등록이 다음 할 일' '⚠️ Currently on the ECOS test key → registering a real key is next') 40 300 440 60 13 $GOLD | Out-Null
  Notes $s (T "그리고 솔직하게 정리했습니다. 일별 환율은 자동, 월별 방문객 통계는 수동입니다. 일본 정부 통계가 2~3개월 늦게 나와서, 자동화해도 얻는 게 적기 때문입니다. 데이터는 받기, 검증, 저장, 가공, 화면 다섯 단계로 처리합니다. 같은 날짜는 덮어쓰기 때문에 몇 번 돌려도 결과가 같게 만들었습니다. 그럼 이 숫자가 어디서 나왔는지 대시보드로 보겠습니다." "And to be honest about it: daily FX is automated; monthly visitor stats are updated by hand. Japan's statistics come out two to three months late, so automating them adds little. The data goes through five steps: fetch, validate, store, process, publish. Same dates are overwritten, so it gives the same result however many times it runs. Now let's see where these numbers come from, on the dashboard.")

  # 6 dashboard
  $s = New-Slide; Head $s '2' (T '대시보드: 왜 그런가' 'Dashboard: why it happens') (T '추이 → 산점도 → 시차 → 가성비 슬라이더 → 인사이트' 'Trend → scatter → lag → value slider → insights')
  Pic $s "dash-$lang.png" 40 108 700 | Out-Null
  Bullets $s @((T '막대 = 방일 한국인' 'Bars = visitors'), (T '노란 선 = 100엔당 원화' 'Yellow line = KRW per 100 JPY'), (T '진한 청록 = 분석 구간 (2024.04~)' 'Dark teal = analysis window (2024-04~)')) 760 120 170 200 14 10 | Out-Null
  Notes $s (T "막대는 일본에 간 한국인, 노란 선은 100엔당 원화입니다. 진한 청록 막대가 분석 구간입니다. 위에 큰 추이, 아래에 산점도·시차·가성비 슬라이더가 있습니다." "Bars are Korean visitors to Japan; the yellow line is won per 100 yen. The dark teal bars are the analysis window. The big trend is on top; below are the scatter, lag chart and value slider.")

  # 7 why 2024
  $s = New-Slide; Head $s '2' (T '왜 2024년 4월부터 분석했나' 'Why the analysis starts in April 2024') (T '환율보다 큰 충격이 두 번 있었다' 'Two shocks were bigger than the exchange rate')
  $sh = @(@('2019', (T '노재팬' '"No Japan" boycott'), (T '6개월 평균 −62%' '6-month avg −62%')), @('2020', (T '코로나 입국 제한' 'COVID entry ban'), (T '최저 월 10명' 'low of 10 a month')), @('2024.04~', (T '정상 수요로 복귀' 'Back to normal demand'), (T '→ 환율 효과만 볼 수 있는 구간' '→ the window where FX effects show')))
  for ($j = 0; $j -lt 3; $j++) { $x = 40 + $j * 300; Box $s $x 140 280 170 $(if ($j -eq 2) { (C 'E8F3F1') } else { $SOFT }) | Out-Null
    Txt $s $sh[$j][0] ($x + 20) 160 240 40 30 $(if ($j -eq 2) { $TEAL } else { $RED }) $true | Out-Null; Txt $s $sh[$j][1] ($x + 20) 210 240 30 20 $INK $true | Out-Null; Txt $s $sh[$j][2] ($x + 20) 250 240 40 15 $MUTED | Out-Null }
  Txt $s (T '💡 계절 효과는 "작년 같은 달 대비" 변화로 뺐다 (여름엔 원래 많이 간다)' '💡 Seasonality removed by comparing with the same month last year (summer is always busy)') 40 350 880 30 16 $INK | Out-Null
  Txt $s (T '산점도: 2024년 이후 점들이 오른쪽 아래로 → 기울기 −1.40, R² 0.61 (30개월)' 'Scatter: post-2024 dots slope down to the right → slope −1.40, R² 0.61 (30 months)') 40 390 880 30 16 $TEAL $true | Out-Null
  Notes $s (T "보시면 환율보다 큰 충격이 두 번 있었습니다. 2019년 노재팬, 2020년 코로나 입국 제한입니다. 그래서 전체 기간을 그냥 분석하면 환율 효과가 이 충격에 묻힙니다. 그래서 저는 분석 구간을 2024년 4월 이후로 나눴습니다. 산점도의 점 하나가 한 달입니다. 가로는 작년 같은 달보다 환율이 얼마나 변했나, 세로는 방문객이 얼마나 변했나입니다. 작년 같은 달과 비교한 이유는 계절 효과를 빼기 위해서입니다. 2024년 이후 점들은 오른쪽 아래로 기울어 있고, 기울기가 −1.40, 설명력 R²는 0.61입니다." "You can see two shocks bigger than the exchange rate: the 2019 'No Japan' boycott and the 2020 COVID entry ban. Analyse the whole period and those shocks drown out the FX effect, so I split out the period from April 2024 onward. In the scatter plot each dot is a month: the x-axis is how much the rate changed versus the same month last year, the y-axis how much visitors changed. Comparing with the same month last year removes seasonality. The post-2024 dots slope down to the right: slope −1.40, R² 0.61.")

  # 8 lag
  $s = New-Slide; Head $s '2' (T '언제 반응하나: 같은 달이 가장 크다' 'When do people react? Strongest in the same month') (T '환율이 바뀐 뒤 몇 개월 후의 반응 크기 (탄력성 절댓값)' 'Response size by months after the FX change (absolute elasticity)')
  $lag = 1.40, 1.24, 1.11, 1.03, 0.93, 0.82, 0.60
  for ($j = 0; $j -lt 7; $j++) { $hh = $lag[$j] / 1.4 * 260; $x = 70 + $j * 80; $b = Box $s $x (400 - $hh) 56 $hh $(if ($j -eq 0) { $TEAL } else { (C 'C9DFDB') }) $false
    Txt $s ('{0:0.00}' -f $lag[$j]) $x (376 - $hh) 56 20 14 $INK $true 2 | Out-Null; Txt $s "$j" $x 408 56 20 14 $MUTED $false 2 | Out-Null }
  Txt $s (T '개월 후' 'months later') 70 432 560 20 13 $MUTED $false 2 | Out-Null
  $c = Box $s 660 150 260 200 (C 'E8F3F1'); Txt $s (T '그래서' 'So') 680 170 220 24 15 $MUTED $true | Out-Null
  Txt $s (T "엔저가 보이면`r바로 프로모션" "When the yen drops,`rpromote right away") 680 200 220 80 24 $TEAL $true | Out-Null
  Txt $s (T '6개월 뒤엔 반응이 절반 이하 (0.60)' 'By month 6, less than half (0.60)') 680 290 220 40 13 $MUTED | Out-Null
  Notes $s (T "그럼 환율이 바뀌고 언제 반응할까요? 같은 달의 반응이 1.40으로 가장 크고, 6개월 뒤엔 0.60으로 절반 아래로 떨어집니다. 그래서 마케팅 관점에서는 '엔저가 보이면 바로 프로모션'이 맞다는 결론입니다. 한 가지 주의할 점은, 이건 함께 움직인 관계이지 인과를 증명한 건 아닙니다. 유류할증료나 저가항공 좌석 수 같은 요인도 섞여 있습니다. 분석은 여기까지입니다. 그럼 '이걸로 서비스를 만들면 통할까?' 냉정하게 따져 봤습니다." "So when do people react? The response is strongest in the same month, at 1.40, and by six months later it's 0.60, less than half. From a marketing point of view: when the yen drops, run the promotion right away. One caveat: this is association, not proof of causation; fuel surcharges and low-cost carrier seats are mixed in too. That's the analysis. Next I asked a hard question: would a service built on this survive the market?")

  # 9 competition screenshot
  $s = New-Slide; Head $s '3' (T '경쟁 분석: 시장에서 통할까?' 'Competition: would it survive the market?') (T '결론: 사업으로는 아직 약하고, 포트폴리오로는 강하다' 'Verdict: still weak as a business, strong as a portfolio')
  $p = Pic $s "comp-top-$lang.png" 40 108 880
  if ($p.Height -gt 410) { $r = 410 / $p.Height; $p.Height = 410; $p.Left = (960 - $p.Width) / 2 }
  Notes $s (T "결론은 '사업으로는 아직 약하고, 포트폴리오로는 강하다'입니다. 제가 생각한 서비스는 '엔화가 얼마 아래로 떨어지면 알려 주는 앱'이었습니다. 그런데 찾아보니 토스·카카오뱅크는 목표 환율 알림을, 트래블월렛은 목표 환율이 되면 자동 충전을 무료로, 환전까지 한 번에 해 줍니다. 무료 환전 여행 카드인 트래블로그는 가입자가 1,000만 명이 넘습니다. 항공권 가격 알림은 구글 항공권, 스카이스캐너가 무료로 합니다. 즉 아이디어의 조각 하나하나는 이미 누군가 무료로 하고 있었습니다." "The verdict: as a business it's still weak; as a portfolio it's strong. My idea was an app that alerts you when the yen drops below a certain level. But Toss and KakaoBank offer target-rate alerts, and Travel Wallet tops up automatically at a target rate, all for free, with exchange built in. Hana Travelog, a free-exchange travel card, has over 10 million subscribers. Google Flights and Skyscanner send free price alerts. Every piece of the idea already exists for free somewhere.")

  # 10 positioning + verdicts
  $s = New-Slide; Head $s '3' (T '빈자리는 어디? → 총 여행비 지수' 'Where''s the gap? → a total trip cost index') (T '은행 앱은 환율만, 구글은 가격만 본다. 둘 다 보는 칸이 비어 있다' 'Banks cover only FX; Google only prices. Nobody covers both')
  $v = @(@((T 'B2C 환율 알림' 'B2C FX alerts'), (T '낮음' 'Low'), $RED, (T '무료 + 환전까지 해 주는 대형 앱' 'Free, exchange-included giants')), @((T '제휴 예약 수익' 'Affiliate revenue'), (T '낮음' 'Low'), $RED, (T '예약 1건 몇천 원 → 규모 필요' 'A few thousand won per booking')), @((T 'B2B 리포트' 'B2B reports'), (T '무료면 중간' 'Medium*'), $MUST, (T '항공사는 자체 데이터가 더 좋다' '*as a free report; airlines have better data')), @((T '포트폴리오 가치' 'Portfolio value'), (T '높음' 'High'), $TEAL, (T '수집→분석→KPI→경쟁→판단' 'Pipeline → analysis → KPIs → verdict')))
  for ($j = 0; $j -lt 4; $j++) { $x = 40 + $j * 225; Box $s $x 120 205 150 $SOFT | Out-Null; Txt $s $v[$j][0] ($x + 16) 136 180 22 14 $MUTED $true | Out-Null; Txt $s $v[$j][1] ($x + 16) 162 180 40 26 $v[$j][2] $true | Out-Null; Txt $s $v[$j][3] ($x + 16) 214 175 50 13 $MUTED | Out-Null }
  $g = Box $s 40 300 880 110 (C 'E8F3F1'); Txt $s (T '🎯 방향: 환율 + 항공권 + 숙소 = "지금 일본 가기 좋은가?" 총 여행비 지수' '🎯 Direction: FX + flights + hotels = a "Is now a good time for Japan?" total trip cost index') 64 322 840 30 19 $TEAL $true | Out-Null
  Txt $s (T '은행·OTA가 하나의 기능으로 따라 할 수 있어 좁은 기회 → 앱보다 수요 검증이 먼저' 'Narrow: a bank or OTA could copy it as one feature → validate demand before building an app') 64 362 840 30 15 $MUTED | Out-Null
  Notes $s (T "그래서 경쟁사를 두 축에 놓아 봤습니다. 세로는 환율을 보느냐, 가로는 항공·숙소 가격을 보느냐입니다. 은행 앱은 환율만, 구글은 가격만 봅니다. 둘 다 보는 칸이 비어 있습니다. 그래서 방향을 '환율 + 항공 + 숙소를 합친 총 여행비 지수'로 좁혔습니다. 평가로 보면 B2C 알림과 제휴 수익은 낮음, B2B는 무료 리포트라면 중간, 포트폴리오 가치는 높음입니다." "So I placed competitors on two axes: does it cover FX, and does it cover flight and hotel prices? Banks cover only FX; Google covers only prices. The quadrant covering both is empty, so I narrowed the direction to a total trip cost index: FX plus flights plus hotels. In ratings: B2C alerts and affiliate revenue are low, B2B is medium as a free report, and portfolio value is high.")

  # 11 money + feasibility
  $s = New-Slide; Head $s '3' (T '실행 가능성과 돈 계산' 'Feasibility and the money math') (T '기술보다 사업자 요건과 규모가 먼저 막힌다' 'Business rules and scale block you before the tech does')
  Txt $s (T '💰 제휴 수익 계산' '💰 Affiliate revenue math') 40 120 420 26 18 $INK $true | Out-Null
  Money $s (T '숙소 15만 원 × 5% = 약 7,500원 / 예약' '₩150,000 × 5% = ~₩7,500 / booking') 40 160 420 44 17 | Out-Null
  Money $s (T '월 100만 원 → 예약 약 133건' '₩1M a month → ~133 bookings') 40 214 420 44 17 | Out-Null
  Money $s (T '전환 1~2% → 클릭 월 6,700~13,300회' 'At 1–2% → 6,700–13,300 clicks a month') 40 268 420 44 17 | Out-Null
  Txt $s (T '알림톡 건당 6.5~13원 → 1만 명 주 1회 = 월 26만~52만 원' 'AlimTalk ₩6.5–13 each → 10k users weekly ≈ ₩260k–520k/mo') 40 330 420 40 14 $GOLD $true | Out-Null
  Txt $s (T '🛠️ 혼자 실행 가능한가' '🛠️ Can a solo builder ship it?') 500 120 420 26 18 $INK $true | Out-Null
  Bullets $s @((T '✅ 웹 대시보드 + 이메일·웹 푸시: 바로 가능' '✅ Web dashboard + email/web push: doable now'), (T '⚠️ 카카오 알림톡: 사업자 등록 필요' '⚠️ KakaoTalk AlimTalk: needs a business registration'), (T '⚠️ 개인정보 동의 · 광고 표시 · 투자 조언 아님 고지' '⚠️ Privacy consent · ad disclosure · not-investment-advice notice'), (T '❌ B2B 유료 판매: 실적 없는 1인에겐 매우 어려움' '❌ Paid B2B: very hard with no track record')) 500 160 420 240 15 14 | Out-Null
  Notes $s (T "혼자서 바로 할 수 있는 건 웹 대시보드와 이메일·웹 푸시입니다. 카카오 알림톡은 사업자 등록이 필요하고, 개인정보 동의, 광고 표시, '투자 조언 아님' 고지도 필요합니다. 돈도 계산해 봤습니다. 숙소 예약 1건 수수료가 약 7,500원이라, 한 달에 100만 원을 벌려면 예약 133건, 클릭은 6,700~13,300번이 필요합니다. 사용자 0명에서 시작하면 쉽지 않은 숫자입니다." "What I can ship alone right now is a web dashboard with email and web-push alerts. KakaoTalk AlimTalk needs a business registration, plus privacy consent, ad disclosure and a 'not investment advice' notice. I also ran the numbers. One hotel booking earns about ₩7,500, so earning ₩1 million a month takes 133 bookings, or 6,700 to 13,300 clicks. Starting from zero users, that's a tall order.")

  # 12 five fixes + cost roadmap
  $s = New-Slide; Head $s '3' (T '다음 할 일: 보완할 5가지' 'Next: five fixes') (T '단계별 월 비용: 지금 $0 → v2 $20~30 → v3 $60~100' 'Monthly cost by stage: today $0 → v2 $20–30 → v3 $60–100')
  $f = @((T '총 여행비 지수 만들기 (환율 + 항공 + 숙소)' 'Build the total trip cost index (FX + flights + hotels)'), (T '알림 기준을 "최근 5년 중 가장 싼 20%"로 + 백테스트' 'Percentile thresholds ("cheapest 20% of 5 years") + backtest'), (T '계절·유류할증료 통제로 모델을 더 튼튼하게' 'Sturdier model: control for season and fuel surcharges'), (T '사업자 없이 되는 채널부터 (웹 푸시·이메일)' 'Channels needing no business registration first'), (T '앱 전에 랜딩 페이지로 100명 모아 수요 검증' 'Validate demand with a landing page and 100 sign-ups first'))
  for ($j = 0; $j -lt 5; $j++) { $y = 120 + $j * 58; $n = Box $s 40 $y 40 40 $TEAL; $n.TextFrame.TextRange.Text = "$($j+1)"; $n.TextFrame.TextRange.Font.Name = $FONT; $n.TextFrame.TextRange.Font.Bold = 1; $n.TextFrame.TextRange.Font.Size = 16
    Txt $s $f[$j] 96 ($y + 8) 520 30 18 $INK | Out-Null }
  $cs = @(@('v1', (T '월 $0' '$0/mo')), @('v1.5', (T '월 $0' '$0/mo')), @('v2', (T '월 $20~30' '$20–30/mo')), @('v3', (T '월 $60~100' '$60–100/mo')))
  for ($j = 0; $j -lt 4; $j++) { $y = 120 + $j * 70; Txt $s $cs[$j][0] 660 ($y + 14) 60 24 16 $MUTED $true | Out-Null; Money $s $cs[$j][1] 720 ($y + 6) 200 44 18 | Out-Null }
  Notes $s (T "그래서 다음 할 일은 다섯 가지입니다. 첫째, 총 여행비 지수 만들기. 둘째, 알림 기준을 '800원' 같은 고정값 대신 '최근 5년 중 가장 싼 20%'처럼 바꾸고 백테스트. 셋째, 계절·유류할증료 등을 통제해 모델을 더 튼튼하게. 넷째, 사업자 없이 되는 채널부터. 다섯째, 앱을 만들기 전에 랜딩 페이지로 100명 모아 수요 검증입니다. 비용은 지금 0원에서, DB 1대면 월 20~30달러, 장애 대비까지 하면 월 60~100달러입니다." "So the next steps are five: build the total trip cost index; replace fixed thresholds like '800 won' with 'the cheapest 20% of the last five years' and backtest them; strengthen the model by controlling for season and fuel surcharges; start with channels that need no business registration; and validate demand with a landing page and 100 sign-ups before building an app. Cost goes from `$0 today to `$20–30 a month with one database, and `$60–100 with full resilience.")

  # 13 closing
  $s = New-Slide; $bg = Box $s 0 0 960 540 $TEAL $false
  Txt $s (T '정리' 'Wrap-up') 60 70 840 30 18 (C 'CFE8E5') $true | Out-Null
  $w = @(@('What', (T '엔화가 10% 싸지면 일본 여행은 약 16% 늘었다' 'When the yen got 10% cheaper, Japan trips rose about 16%')), @('Why', (T '같은 달에 가장 크게 반응하고, 6개월이면 절반 아래로' 'The response peaks in the same month and halves within six months')), @('So what', (T '무료 경쟁자가 강하다 → 총 여행비 지수 + 수요 검증부터' 'Strong free competitors → total trip cost index + demand validation first')))
  for ($j = 0; $j -lt 3; $j++) { $y = 120 + $j * 76; Txt $s $w[$j][0] 60 $y 160 30 20 $MUST $true | Out-Null; Txt $s $w[$j][1] 220 $y 680 60 22 $WHITE $true | Out-Null }
  Txt $s (T '이 모든 게 평일마다 자동으로, 한 달 $0으로 돌아갑니다. 감사합니다.' 'All of this runs automatically every weekday for $0 a month. Thank you.') 60 380 840 40 22 (C 'E6F2F0') | Out-Null
  Notes $s (T "정리하겠습니다. 엔화가 10% 싸지면 일본 여행은 약 16% 늘었습니다. 같은 달에 가장 크게 반응하고, 6개월이면 효과가 절반 아래로 줄었습니다. 서비스로는 이미 강한 무료 경쟁자가 있어서, 총 여행비 지수와 수요 검증부터 하겠습니다. 이 모든 건 한 달 0원으로 평일마다 자동으로 돌아가고 있습니다. 감사합니다." "To wrap up: when the yen got 10% cheaper, Japan trips rose about 16%. The response peaks in the same month and falls below half within six months. Strong free competitors already exist, so I'll start with a total trip cost index and demand validation. And all of this runs automatically every weekday for `$0 a month. Thank you.")

  # 14 appendix
  $s = New-Slide; Head $s '+' (T '부록: 서비스가 되면 (아키텍처)' 'Appendix: as a service (architecture)') (T '질문용 · 받기 → 쓰기 → 읽기 → 백업, 월 $20~100' 'For Q&A · ingest → write → read → back up, $20–100/mo')
  Pic $s "arch-full-$lang.png" 40 108 880 | Out-Null
  Notes $s (T "[질문 대비] 비용은 지금 0원, 서비스로 키우면 DB 1대 기준 월 20~30달러, 장애 대비까지 하면 월 60~100달러입니다. 앱은 DB에 직접 붙지 않고 API로만 읽고, 쓰기는 프라이머리 한 곳에만 합니다." "[For Q&A] `$0 today; as a service, one database is `$20–30 a month, and `$60–100 with full resilience. Apps never touch the DB directly; they read through the API, and only the primary takes writes.")

  $name = if ($K) { '발표_슬라이드_엔저여행.pptx' } else { 'presentation_weak-yen_en.pptx' }
  $path = Join-Path $root "docs/$name"; if (Test-Path $path) { Remove-Item $path }
  $pres.SaveAs($path, 24)
  $prev = Join-Path $env:TEMP "slides-$lang"; New-Item -ItemType Directory -Force $prev | Out-Null
  foreach ($n in 1..$pres.Slides.Count) { $pres.Slides.Item($n).Export((Join-Path $prev "s$n.png"), 'PNG', 1280, 720) }
  "saved $name ($($pres.Slides.Count) slides)"
  $pres.Close()
}
$pp.Quit()
foreach ($p in $postFix) { Clear-OfficeAuthor $p }
