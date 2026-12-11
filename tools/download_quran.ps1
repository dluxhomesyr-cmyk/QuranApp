# Downloads the Quran (Uthmani text, word by word, with page and line numbers)
# from the Quran.com API into assets\quran\chapters\NNN.json
# Run from the project folder:
#   powershell -ExecutionPolicy Bypass -File tools\download_quran.ps1
# Safe to re-run: chapters already downloaded are skipped.

param([string]$OutDir = "assets\quran\chapters")

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Official ayah counts per surah (Hafs). Total must be 6236.
$expected = @(
  7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,
  112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,
  54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,
  14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,
  29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,
  11,8,3,9,5,4,7,3,6,3,5,4,5,6
)

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)

$totalVerses = 0
$totalWords = 0

for ($c = 1; $c -le 114; $c++) {
  $file = Join-Path $OutDir ("{0:D3}.json" -f $c)

  if (Test-Path $file) {
    $existing = Get-Content -Raw -Encoding UTF8 $file | ConvertFrom-Json
    if (@($existing).Count -eq $expected[$c - 1]) {
      $wc = 0
      foreach ($v in $existing) { $wc += @($v.w).Count }
      $totalVerses += @($existing).Count
      $totalWords += $wc
      Write-Host ("Surah {0,3}: already downloaded ({1} verses)" -f $c, @($existing).Count)
      continue
    }
  }

  $verses = @()
  $page = 1
  do {
    $url = "https://api.quran.com/api/v4/verses/by_chapter/${c}?words=true&word_fields=text_uthmani,line_number,page_number&per_page=50&page=${page}"
    $resp = $null
    for ($try = 1; ($try -le 5) -and (-not $resp); $try++) {
      try { $resp = Invoke-RestMethod -Uri $url -TimeoutSec 60 }
      catch { Start-Sleep -Seconds (2 * $try) }
    }
    if (-not $resp) { throw "Failed to download surah $c (page $page)" }
    $verses += $resp.verses
    $next = $resp.pagination.next_page
    $page = $next
    Start-Sleep -Milliseconds 300
  } while ($next)

  if ($verses.Count -ne $expected[$c - 1]) {
    throw ("Surah {0}: expected {1} verses but got {2}" -f $c, $expected[$c - 1], $verses.Count)
  }

  $out = foreach ($v in $verses) {
    $words = foreach ($w in $v.words) {
      [pscustomobject]@{
        i = $w.position
        t = $w.text_uthmani
        l = $w.line_number
        p = $w.page_number
        y = $w.char_type_name
      }
    }
    [pscustomobject]@{
      k = $v.verse_key
      n = $v.verse_number
      p = $v.page_number
      j = $v.juz_number
      h = $v.hizb_number
      w = @($words)
    }
  }

  $json = ConvertTo-Json -InputObject @($out) -Depth 6 -Compress
  [System.IO.File]::WriteAllText($file, $json, $utf8)

  $wordCount = 0
  foreach ($v in $out) { $wordCount += @($v.w).Count }
  $totalVerses += $verses.Count
  $totalWords += $wordCount
  Write-Host ("Surah {0,3}: {1} verses, {2} tokens" -f $c, $verses.Count, $wordCount)
}

$manifest = [pscustomobject]@{
  source      = "api.quran.com v4 (text_uthmani, line_number, page_number)"
  downloaded  = (Get-Date).ToString("yyyy-MM-dd")
  totalVerses = $totalVerses
  totalTokens = $totalWords
}
$manifestPath = Join-Path (Split-Path $OutDir -Parent) "manifest.json"
[System.IO.File]::WriteAllText($manifestPath, (ConvertTo-Json -InputObject $manifest), $utf8)

Write-Host ""
Write-Host "TOTAL verses: $totalVerses (expected 6236)"
Write-Host "TOTAL tokens: $totalWords"
if ($totalVerses -eq 6236) { Write-Host "OK: verse count matches." -ForegroundColor Green }
else { Write-Host "WARNING: verse count does not match 6236." -ForegroundColor Red }
