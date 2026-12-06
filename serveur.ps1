param([string]$Root,[string]$Browser,[string]$Profile,[int]$Port=8765,[switch]$NoBrowser)
# mise a jour automatique du serveur : applique un serveur.ps1 verifie (empreinte) telecharge lors d'une session precedente
try {
  $pnew = Join-Path $Root "serveur.new.ps1"; $psha = Join-Path $Root "serveur.new.sha"; $pbak = Join-Path $Root "serveur.bak.ps1"; $pcur = Join-Path $Root "serveur.ps1"
  if ((Test-Path $pnew) -and (Test-Path $psha)) {
    $want = (Get-Content $psha -Raw).Trim().ToUpper()
    $got = (Get-FileHash -Algorithm SHA256 -Path $pnew).Hash.ToUpper()
    if ($want -eq $got -and [string]::Equals([System.IO.Path]::GetFullPath($PSCommandPath), [System.IO.Path]::GetFullPath($pcur), [System.StringComparison]::OrdinalIgnoreCase)) {
      Copy-Item -Force $pcur $pbak
      Copy-Item -Force $pnew $pcur
      Remove-Item $pnew, $psha -Force -ErrorAction SilentlyContinue
      $argl = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $pcur, "-Root", $Root, "-Port", [string]$Port)
      if ($NoBrowser) { $argl += "-NoBrowser" }
      if ($Browser) { $argl += @("-Browser", $Browser) }
      if ($Profile) { $argl += @("-Profile", $Profile) }
      $t0 = Get-Date
      $pr = Start-Process -FilePath "powershell.exe" -ArgumentList ($argl | ForEach-Object { '"' + $_ + '"' }) -WindowStyle Hidden -PassThru -Wait
      $ec = $pr.ExitCode
      if (($ec -ne 0 -and $ec -ne 2) -and (((Get-Date) - $t0).TotalSeconds -lt 10)) {
        Copy-Item -Force $pbak $pcur
        $argl[4] = $pbak
        $pr = Start-Process -FilePath "powershell.exe" -ArgumentList ($argl | ForEach-Object { '"' + $_ + '"' }) -WindowStyle Hidden -PassThru -Wait
        $ec = $pr.ExitCode
      }
      exit $ec
    }
    Remove-Item $pnew, $psha -Force -ErrorAction SilentlyContinue
  }
} catch {}
$pubXml = '<RSAKeyValue><Modulus>pGnQstGdcJGto9KhZD4keTCQvZvXeEtLc6/DCQozNp8U3rg0dX5SrCPNJKQaZyHbI0YAr3wZ0y2viJeVWPxhpfTmsgPkgZz2g+Br157Xx7qxiHsA3JU6H31yiwh0ClPrERUtmvPDu6L0FF0uhOYpg+PMZMie/iU5L+5tDSwD+Myx0FwkpvaWZG5N+Z4vvolqndxmfQNJhv/Co251lRUbZQuidukH6wctder4DY1Vs92nvvg8B4NzONfIBk4Z/kaVeA71ZmkOizg9yyBQ3HGYeTC4EjsScPjqT/Kdp9I0StZqEV3yDwD/Lc/uxH0Gp6ckNiHMdeYPUEv+Nh6nbYTnciN2W6leIictVmsUFTNnlsdPXS4MAhuUwv9mrH5SGfxyQd9xFaotryZBt21SOwK8btf1UxPlmY+UVO6I0FNvE0NnVa8L4pf0RHXLgJibN/Sb4dKrsvixwP3zyemhG9Td0QPbO134+00LJZdNjQ75KhiSlh9/bc/sq2xw+NBPtXaF</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>'
$libPin = @{ "hls.js" = "E5753B10FC65EAE35F21883E684D22C43CE66DE968D35166792585B9B8A3F1A2"; "mpegts.js" = "B83DCCBA1525AE65763B373A85A6513F0B533359292A90083B25B29977A75F90" }
$script:libChk = @{}
$expected = ""
try { $expected = (Get-Content (Join-Path $Root "empreinte.txt") -Raw).Trim().ToUpper() } catch {}
$actual = ""
try { $actual = (Get-FileHash -Algorithm SHA256 -Path (Join-Path $Root "index.html")).Hash.ToUpper() } catch {}
if ($expected -eq "" -or $actual -ne $expected) {
  Add-Type -AssemblyName PresentationFramework
  [System.Windows.MessageBox]::Show("Le fichier index.html a ete modifie : cette version n'est pas officielle et ne sera pas lancee. Redemande la version d'origine a la personne qui te l'a donnee.","IPTV") | Out-Null
  exit 2
}
$tok = [guid]::NewGuid().ToString("N")
$logFile = Join-Path $Root "iptv-log.txt"
try { if ((Test-Path $logFile) -and ((Get-Item $logFile).Length -gt 2000000)) { Remove-Item $logFile -Force } } catch {}
if (-not $Profile) { $Profile = Join-Path $env:LOCALAPPDATA "IPTV-profil" }
if (-not $NoBrowser -and (-not $Browser -or -not (Test-Path $Browser))) {
  $Browser = $null
  foreach ($c in @((Join-Path $env:ProgramFiles "Google\Chrome\Application\chrome.exe"), (Join-Path ${env:ProgramFiles(x86)} "Google\Chrome\Application\chrome.exe"), (Join-Path $env:LOCALAPPDATA "Google\Chrome\Application\chrome.exe"), (Join-Path $env:ProgramFiles "Microsoft\Edge\Application\msedge.exe"), (Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe"))) { if (Test-Path $c) { $Browser = $c; break } }
}
if (-not $NoBrowser -and -not $Browser) {
  Add-Type -AssemblyName PresentationFramework
  [System.Windows.MessageBox]::Show("Chrome ou Edge est introuvable. Installe l'un des deux, puis relance J IPTV.","J IPTV") | Out-Null
  exit 3
}
$a = @("--disable-web-security","--allow-running-insecure-content","--test-type","--no-first-run","--no-default-browser-check","--disable-session-crashed-bubble","--hide-crash-restore-bubble","--user-data-dir=`"$Profile`"","--app=http://localhost:$Port/")
try {
  $l = New-Object System.Net.HttpListener
  $l.Prefixes.Add("http://localhost:$Port/")
  $l.Start()
} catch {
  # deja lance : on remet simplement la fenetre existante au premier plan, sans ouvrir de seconde page
  if (-not $NoBrowser) { Start-Process -FilePath $Browser -ArgumentList $a | Out-Null }
  exit 0
}
$p = $null
if (-not $NoBrowser) { $p = Start-Process -FilePath $Browser -ArgumentList $a -PassThru }
$origin = "http://localhost:$Port"
function Test-Req($rq) {
  if ($rq.Headers["x-t"] -ne $tok) { return $false }
  if ($rq.Url.Host -ne "localhost") { return $false }
  $o = $rq.Headers["Origin"]
  if ($o -and $o -ne $origin) { return $false }
  $sf = $rq.Headers["Sec-Fetch-Site"]
  if ($sf -and $sf -ne "same-origin") { return $false }
  return $true
}
function Read-Body($rq, [int]$max) {
  $ms = New-Object System.IO.MemoryStream
  $buf = New-Object byte[] 8192
  $in = $rq.InputStream
  while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
    $ms.Write($buf, 0, $n)
    if ($ms.Length -gt $max) { throw "taille" }
  }
  return [System.Text.Encoding]::UTF8.GetString($ms.ToArray())
}
$ffDir = Join-Path $Root "ffmpeg"
$ffExe = Join-Path $ffDir "ffmpeg.exe"
$tdir = Join-Path $env:TEMP "jiptv-trans"
$ffSt = Join-Path $env:TEMP "jiptv-ffstatus.txt"
$script:fp = $null
function Stop-Orphans { try { if (-not (Get-Process -Name ffmpeg -ErrorAction SilentlyContinue)) { return }; Get-CimInstance Win32_Process -Filter "Name='ffmpeg.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*jiptv-trans*" } | ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue } catch {} } } catch {} }
try { Add-Type -Namespace JIptv -Name Proc -MemberDefinition '[DllImport("ntdll.dll")] public static extern int NtSuspendProcess(IntPtr h); [DllImport("ntdll.dll")] public static extern int NtResumeProcess(IntPtr h);' -ErrorAction Stop; $script:canPause = $true } catch { $script:canPause = $false }
$script:maxReq = 0; $script:tpaused = $false; $script:tTick = Get-Date
# conversion : efface les morceaux deja vus (5 min gardees) et met ffmpeg en pause quand il a plus de 3 min d'avance, pour ne pas remplir le disque
function Step-Trans {
  if (-not $script:fp -or $script:fp.HasExited -or -not (Test-Path $tdir)) { return }
  try {
    $top = -1; $segs = @(Get-ChildItem $tdir -Filter "s?????.m4s" -ErrorAction SilentlyContinue)
    foreach ($s in $segs) { $n = [int]$s.Name.Substring(1, 5); if ($n -gt $top) { $top = $n }; if ($n -lt ($script:maxReq - 150)) { Remove-Item $s.FullName -Force -ErrorAction SilentlyContinue } }
    $ahead = $top - $script:maxReq
    if ($script:canPause) {
      if (-not $script:tpaused -and $ahead -gt 90) { [void][JIptv.Proc]::NtSuspendProcess($script:fp.Handle); $script:tpaused = $true }
      elseif ($script:tpaused -and $ahead -lt 40) { [void][JIptv.Proc]::NtResumeProcess($script:fp.Handle); $script:tpaused = $false }
    }
  } catch {}
}
# Adresse finale du film : le fournisseur redirige chaque requete (environ 0,5 s a chaque fois, et un saut en fait 2 ou 3).
# On la demande une fois et on la garde 2 minutes : ouverture + saut d'environ 2,4 s a 0,85 s (mesure du 06/12/2026).
$script:rcache = @{}
function Resolve-Final([string]$u) {
  try {
    $c = $script:rcache[$u]
    if ($c -and ((Get-Date) - $c.t).TotalSeconds -lt 120) { return $c.l }
    $h = [Net.HttpWebRequest]::Create($u); $h.Method = "GET"; $h.AddRange(0, 0); $h.AllowAutoRedirect = $false; $h.Timeout = 4000; $h.UserAgent = "Lavf/61"
    $r = $null; try { $r = $h.GetResponse() } catch [Net.WebException] { $r = $_.Exception.Response }
    if (-not $r) { return $u }
    $sc = [int]$r.StatusCode; $l = [string]$r.Headers["Location"]; $r.Close()
    if ($sc -ge 300 -and $sc -lt 400 -and $l -match '^https?://[A-Za-z0-9._~:/?#@&+,;=%\-]+$') { $script:rcache[$u] = @{ l = $l; t = (Get-Date) }; return $l }
  } catch {}
  return $u
}
function Stop-Trans { try { if ($script:fp -and -not $script:fp.HasExited) { if ($script:tpaused -and $script:canPause) { [void][JIptv.Proc]::NtResumeProcess($script:fp.Handle) }; $script:fp.Kill(); [void]$script:fp.WaitForExit(1500) } } catch {}; $script:fp = $null; $script:maxReq = 0; $script:tpaused = $false; Stop-Orphans; try { if (Test-Path $tdir) { Remove-Item (Join-Path $tdir "*") -Force -ErrorAction SilentlyContinue } } catch {} }
Stop-Orphans
$instTpl = @'
$ErrorActionPreference = 'Stop'
$st = Join-Path $env:TEMP 'jiptv-ffstatus.txt'
try {
  'download' | Set-Content $st
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $ProgressPreference = 'SilentlyContinue'
  $z = Join-Path $env:TEMP 'jiptv-ffmpeg.zip'
  $x = Join-Path $env:TEMP 'jiptv-ffx'
  if (Test-Path $x) { Remove-Item $x -Recurse -Force }
  Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-lgpl.zip' -OutFile $z
  # verification d'integrite : empreinte publiee avec la meme version
  $cs = (Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/checksums.sha256').Content
  if ($cs -is [byte[]]) { $cs = [System.Text.Encoding]::ASCII.GetString($cs) }
  $want = ([regex]::Match($cs, '(?im)^([0-9a-f]{64})\s+\*?ffmpeg-master-latest-win64-lgpl\.zip\s*$')).Groups[1].Value.ToUpper()
  $got = (Get-FileHash -Algorithm SHA256 -Path $z).Hash.ToUpper()
  if (-not $want -or $want -ne $got) { Remove-Item $z -Force; throw "empreinte ffmpeg incorrecte" }
  Expand-Archive -Force -Path $z -DestinationPath $x
  $e = Get-ChildItem $x -Recurse -Filter ffmpeg.exe | Select-Object -First 1
  New-Item -ItemType Directory -Force -Path 'FFDIR' | Out-Null
  Copy-Item $e.FullName 'FFDIR\ffmpeg.exe' -Force
  Remove-Item $z -Force
  Remove-Item $x -Recurse -Force
  'ok' | Set-Content $st
} catch {
  'err' | Set-Content $st
  ($_ | Out-String) | Add-Content (Join-Path $env:TEMP 'jiptv-ffmpeg-err.txt')
}
'@
function Start-FfInstall {
  if (Test-Path $ffExe) { return }
  if (Test-Path $ffSt) { $fi = Get-Item $ffSt; if ((Get-Content $ffSt -Raw).Trim() -eq "download" -and ((Get-Date) - $fi.LastWriteTime).TotalMinutes -lt 20) { return } }
  $ip = Join-Path $env:TEMP "jiptv-ffinstall.ps1"
  [System.IO.File]::WriteAllText($ip, $instTpl.Replace("FFDIR", $ffDir), (New-Object System.Text.UTF8Encoding($false)))
  "download" | Set-Content $ffSt
  Start-Process -FilePath "powershell.exe" -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $ip + '"') -WindowStyle Hidden | Out-Null
}
$task = $l.GetContextAsync()
$last = Get-Date
while ($true) {
  if ($task.Wait(300)) {
    $ctx = $task.Result
    $last = Get-Date
    try {
      $path = $ctx.Request.Url.LocalPath
      if ($ctx.Request.HttpMethod -eq "POST" -and $path -eq "/log") {
        if (-not (Test-Req $ctx.Request) -or $ctx.Request.ContentLength64 -gt 20000) { $ctx.Response.StatusCode = 403; $ctx.Response.Close(); $task = $l.GetContextAsync(); continue }
        $body = (Read-Body $ctx.Request 20000) -replace "[\r\n]+", " "
        $body = [regex]::Replace($body, '/(live|movie|series|timeshift)/[^/\s"]+/[^/\s"]+/', '/$1/***/***/')
        $body = [regex]::Replace($body, '(?i)(username|password|user|pass|token)=[^&\s"]+', '$1=***')
        try { if ((Test-Path $logFile) -and (Get-Item $logFile).Length -gt 2000000) { [System.IO.File]::WriteAllText($logFile, "", [System.Text.Encoding]::UTF8) } } catch {}
        $line = ((Get-Date -Format "yyyy-MM-dd HH:mm:ss") + " " + $body + "`r`n")
        try { [System.IO.File]::AppendAllText($logFile, $line, [System.Text.Encoding]::UTF8) } catch { try { [System.IO.File]::AppendAllText((Join-Path $Root "iptv-log2.txt"), $line, [System.Text.Encoding]::UTF8) } catch {} }
        $ctx.Response.StatusCode = 204
      } elseif ($path -eq "/cfg") {
        $cfgFile = Join-Path $Root "reglages.json"
        $code = 403
        if (Test-Req $ctx.Request) {
          try {
            if ($ctx.Request.HttpMethod -eq "POST") {
              if ($ctx.Request.ContentLength64 -gt 3000000) { throw "taille" }
              $txt = Read-Body $ctx.Request 3000000
              $null = $txt | ConvertFrom-Json
              [System.IO.File]::WriteAllText($cfgFile, $txt, (New-Object System.Text.UTF8Encoding($false)))
              $code = 204
            } else {
              $txt = "{}"
              if (Test-Path $cfgFile) { $txt = [System.IO.File]::ReadAllText($cfgFile, [System.Text.Encoding]::UTF8) }
              $ob = [System.Text.Encoding]::UTF8.GetBytes($txt)
              $ctx.Response.ContentType = "application/json; charset=utf-8"
              $ctx.Response.ContentLength64 = $ob.Length
              $ctx.Response.OutputStream.Write($ob, 0, $ob.Length)
              $code = 200
            }
          } catch { $code = 500 }
        }
        $ctx.Response.StatusCode = $code
      } elseif ($ctx.Request.HttpMethod -eq "POST" -and $path -eq "/ext") {
        $code = 403
        if ((Test-Req $ctx.Request) -and $ctx.Request.ContentLength64 -lt 4000) {
          try {
            $rb = Read-Body $ctx.Request 4000 | ConvertFrom-Json
            $u = [string]$rb.u
            $mode = [string]$rb.m
            if ($u -notmatch '^https?://[A-Za-z0-9._~:/?#@&+,;=%\-]+$') { throw "url" }
            $chr = $null
            if ($mode -eq "chrome") {
              foreach ($c in @((Join-Path $env:ProgramFiles "Google\Chrome\Application\chrome.exe"), (Join-Path ${env:ProgramFiles(x86)} "Google\Chrome\Application\chrome.exe"), (Join-Path $env:LOCALAPPDATA "Google\Chrome\Application\chrome.exe"), (Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe"), (Join-Path $env:ProgramFiles "Microsoft\Edge\Application\msedge.exe"))) { if (Test-Path $c) { $chr = $c; break } }
              if (-not $chr) { throw "chrome" }
              $lire = "http://localhost:$Port/lire?t=$tok&u=" + [uri]::EscapeDataString($u)
              Start-Process -FilePath $chr -ArgumentList @("--autoplay-policy=no-user-gesture-required", ("--app=" + $lire))
              $out = "chrome"
            } else {
            $vlc = $null
            foreach ($c in @((Join-Path $env:ProgramFiles "VideoLAN\VLC\vlc.exe"), (Join-Path ${env:ProgramFiles(x86)} "VideoLAN\VLC\vlc.exe"))) { if (Test-Path $c) { $vlc = $c; break } }
            if ($vlc) { Start-Process -FilePath $vlc -ArgumentList ('"' + $u + '"'); $out = "vlc" }
            else { $f = Join-Path $env:TEMP "jiptv.m3u"; [System.IO.File]::WriteAllText($f, "#EXTM3U`r`n#EXTINF:-1,J IPTV`r`n" + $u + "`r`n"); Start-Process $f; $out = "default" }
            }
            $ob = [System.Text.Encoding]::UTF8.GetBytes($out)
            $ctx.Response.ContentType = "text/plain"
            $ctx.Response.ContentLength64 = $ob.Length
            $ctx.Response.OutputStream.Write($ob, 0, $ob.Length)
            $code = 200
          } catch { $code = 500 }
        }
        $ctx.Response.StatusCode = $code
      } elseif ($ctx.Request.HttpMethod -eq "POST" -and $path -eq "/maj") {
        $code = 500
        $note = ""
        if (Test-Req $ctx.Request) {
          try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $base = (Get-Content (Join-Path $Root "maj.txt") -Raw).Trim().TrimEnd("/")
            if ($base -notmatch "^https://") { throw "url" }
            $nonce = [guid]::NewGuid().ToString("N")
            $jb = (Invoke-WebRequest -UseBasicParsing -Uri ($base + "/version.json?t=" + $nonce) -TimeoutSec 30).RawContentStream.ToArray()
            $sg = (Invoke-WebRequest -UseBasicParsing -Uri ($base + "/version.sig?t=" + $nonce) -TimeoutSec 30).Content
            if ($sg -is [byte[]]) { $sg = [System.Text.Encoding]::ASCII.GetString($sg) }
            $rsa = New-Object System.Security.Cryptography.RSACryptoServiceProvider
            $rsa.FromXmlString($pubXml)
            if (-not $rsa.VerifyData($jb, "SHA256", [Convert]::FromBase64String(([string]$sg).Trim()))) { throw "signature" }
            $j = [System.Text.Encoding]::UTF8.GetString($jb) | ConvertFrom-Json
            if (-not $j.ssha) { throw "manifeste" }
            $curB = 0.0; $newB = 0.0
            try { $cm = [regex]::Match([System.IO.File]::ReadAllText((Join-Path $Root "index.html"), [System.Text.Encoding]::UTF8), 'iptv-build" content="v([0-9]+\.[0-9]+)'); if ($cm.Success) { $curB = [double]::Parse($cm.Groups[1].Value, [Globalization.CultureInfo]::InvariantCulture) } } catch {}
            $nm = [regex]::Match([string]$j.build, '^v([0-9]+\.[0-9]+)-'); if (-not $nm.Success) { throw "build" }
            $newB = [double]::Parse($nm.Groups[1].Value, [Globalization.CultureInfo]::InvariantCulture)
            if ($newB -lt $curB) { throw "retour" }
            $r = Invoke-WebRequest -UseBasicParsing -Uri ($base + "/index.html?t=" + $nonce) -TimeoutSec 60
            $bytes = $r.RawContentStream.ToArray()
            $sha = [BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)).Replace("-", "")
            if ($sha -ne ([string]$j.sha).ToUpper()) { throw "empreinte" }
            $head = [System.Text.Encoding]::UTF8.GetString($bytes, 0, [Math]::Min(400000, $bytes.Length))
            if ($bytes.Length -lt 50000 -or $head -notmatch 'name="iptv-build"') { throw "format" }
            [System.IO.File]::WriteAllBytes((Join-Path $Root "index.html.new"), $bytes)
            Move-Item -Force (Join-Path $Root "index.html.new") (Join-Path $Root "index.html")
            [System.IO.File]::WriteAllText((Join-Path $Root "empreinte.txt"), $sha)
            $note = "ok"
            try {
              if ($j.ssha) {
                $mine = (Get-FileHash -Algorithm SHA256 -Path (Join-Path $Root "serveur.ps1")).Hash.ToUpper()
                if ($mine -ne ([string]$j.ssha).ToUpper()) {
                  $sr = Invoke-WebRequest -UseBasicParsing -Uri ($base + "/serveur.ps1?t=" + $nonce) -TimeoutSec 60
                  $sb = $sr.RawContentStream.ToArray()
                  $ssum = [BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($sb)).Replace("-", "")
                  $shead = [System.Text.Encoding]::UTF8.GetString($sb, 0, [Math]::Min(300, $sb.Length))
                  if ($ssum -eq ([string]$j.ssha).ToUpper() -and $sb.Length -gt 5000 -and $shead -match "param\(") {
                    [System.IO.File]::WriteAllBytes((Join-Path $Root "serveur.new.ps1"), $sb)
                    [System.IO.File]::WriteAllText((Join-Path $Root "serveur.new.sha"), $ssum)
                    $note = "restart"
                  }
                }
              }
            } catch {}
            $code = 200
          } catch { $code = 500 }
        } else { $code = 403 }
        $ctx.Response.StatusCode = $code
        if ($code -eq 200 -and $note) { $nb = [System.Text.Encoding]::UTF8.GetBytes($note); $ctx.Response.ContentType = "text/plain"; $ctx.Response.ContentLength64 = $nb.Length; $ctx.Response.OutputStream.Write($nb, 0, $nb.Length) }
      } elseif ($ctx.Request.HttpMethod -eq "GET" -and $path -eq "/maj-base") {
        if (Test-Req $ctx.Request) {
          $mb = ""
          try { $mb = (Get-Content (Join-Path $Root "maj.txt") -Raw).Trim() } catch {}
          $bb = [System.Text.Encoding]::UTF8.GetBytes($mb)
          $ctx.Response.ContentType = "text/plain; charset=utf-8"
          $ctx.Response.ContentLength64 = $bb.Length
          $ctx.Response.OutputStream.Write($bb, 0, $bb.Length)
        } else { $ctx.Response.StatusCode = 403 }
      } elseif ($ctx.Request.HttpMethod -eq "POST" -and $path -eq "/trans") {
        $code = 403
        $outj = ""
        if (Test-Req $ctx.Request) {
          try {
            $rb = Read-Body $ctx.Request 4000 | ConvertFrom-Json
            $u = [string]$rb.u
            if ($u -notmatch '^https?://[A-Za-z0-9._~:/?#@&+,;=%\-]+$') { throw "url" }
            if (-not (Test-Path $ffExe)) {
              Start-FfInstall
              $outj = '{"s":"install"}'
            } else {
              Stop-Trans
              if (Test-Path $tdir) { Remove-Item (Join-Path $tdir "*") -Force -ErrorAction SilentlyContinue } else { New-Item -ItemType Directory -Force -Path $tdir | Out-Null }
              $ss = [int]$rb.ss
              $ssa = ""
              # -noaccurate_seek : image (copiee) et son (converti) repartent du meme point, sinon le son est decale de plusieurs secondes
              if ($ss -gt 0) { $ssa = "-ss $ss -noaccurate_seek " }
              $ai = 0
              if ($null -ne $rb.ai) { $ai = [int]$rb.ai }
              if ($ai -lt 0 -or $ai -gt 40) { $ai = 0 }
              $td2 = $tdir -replace "\\", "/"
              $u = Resolve-Final $u
              $sa = ""
              if ($null -ne $rb.sn) {
                $cnt = 0
                foreach ($q in @($rb.sn)) {
                  if ($cnt -ge 12) { break }
                  try { $qi = [int]$q } catch { continue }
                  if ($qi -ge 0 -and $qi -le 40) { $sa += " -map 0:s:$($qi)? -c:s webvtt -flush_packets 1 -f webvtt `"$td2/sub$($qi).vtt`""; $cnt++ }
                }
              }
              $fa = "-hide_banner -loglevel error -nostdin -reconnect 1 -reconnect_streamed 1 -reconnect_delay_max 5 -readrate 2 -readrate_initial_burst 90 -protocol_whitelist http,https,tcp,tls,crypto -analyzeduration 2000000 -probesize 4000000 $ssa-i `"$u`" -map 0:v:0 -map 0:a:$($ai)? -c:v copy -tag:v:0 hvc1 -c:a aac -b:a 192k -ac 2 -f hls -hls_time 2 -hls_list_size 0 -hls_playlist_type event -hls_segment_type fmp4 -hls_fmp4_init_filename init.mp4 -hls_flags independent_segments -hls_segment_filename `"$td2/s%05d.m4s`" `"$td2/index.m3u8`"$sa"
              $rp = ($tdir -replace "\\", "/") -replace ":", "\:"
              $env:FFREPORT = "file=$rp/ff.log:level=32"
              $script:fp = Start-Process -FilePath $ffExe -ArgumentList $fa -WindowStyle Hidden -PassThru
              $outj = '{"s":"ok"}'
            }
            $ob = [System.Text.Encoding]::UTF8.GetBytes($outj)
            $ctx.Response.ContentType = "application/json"
            $ctx.Response.ContentLength64 = $ob.Length
            $ctx.Response.OutputStream.Write($ob, 0, $ob.Length)
            $code = 200
          } catch { $code = 500 }
        }
        $ctx.Response.StatusCode = $code
      } elseif ($ctx.Request.HttpMethod -eq "POST" -and $path -eq "/trans-install") {
        if (Test-Req $ctx.Request) { try { Start-FfInstall; $ctx.Response.StatusCode = 204 } catch { $ctx.Response.StatusCode = 500 } } else { $ctx.Response.StatusCode = 403 }
      } elseif ($ctx.Request.HttpMethod -eq "POST" -and $path -eq "/trans-stop") {
        if (Test-Req $ctx.Request) { Stop-Trans; $ctx.Response.StatusCode = 204 } else { $ctx.Response.StatusCode = 403 }
      } elseif ($ctx.Request.HttpMethod -eq "GET" -and $path -eq "/trans-status") {
        if (Test-Req $ctx.Request) {
          $sv = "none"
          if (Test-Path $ffExe) { $sv = "ready" } elseif (Test-Path $ffSt) { $sv = (Get-Content $ffSt -Raw).Trim() }
          $ob = [System.Text.Encoding]::UTF8.GetBytes($sv)
          $ctx.Response.ContentType = "text/plain"
          $ctx.Response.ContentLength64 = $ob.Length
          $ctx.Response.OutputStream.Write($ob, 0, $ob.Length)
        } else { $ctx.Response.StatusCode = 403 }
      } elseif ($ctx.Request.HttpMethod -eq "GET" -and $ctx.Request.Url.Host -eq "localhost" -and $path -match '^/t/([0-9a-f]{32})/([A-Za-z0-9._]+)$' -and $Matches[1] -eq $tok) {
        $tf = Join-Path $tdir $Matches[2]
        if ($Matches[2] -match '^s(\d{5})\.m4s$') { $sq = [int]$Matches[1]; if ($sq -gt $script:maxReq) { $script:maxReq = $sq } }
        if (Test-Path $tf) {
          $tb = $null
          try { $fs = New-Object System.IO.FileStream($tf, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite); $ms2 = New-Object System.IO.MemoryStream; $fs.CopyTo($ms2); $fs.Close(); $tb = $ms2.ToArray() } catch {}
          if ($tb) {
            if ($tf.EndsWith(".m3u8")) { $ctx.Response.ContentType = "application/vnd.apple.mpegurl" } elseif ($tf.EndsWith(".ts")) { $ctx.Response.ContentType = "video/mp2t" } elseif ($tf.EndsWith(".m4s") -or $tf.EndsWith(".mp4")) { $ctx.Response.ContentType = "video/mp4" } else { $ctx.Response.ContentType = "text/plain; charset=utf-8" }
            $ctx.Response.Headers.Add("Cache-Control", "no-store")
            $ctx.Response.ContentLength64 = $tb.Length
            $ctx.Response.OutputStream.Write($tb, 0, $tb.Length)
          } else { $ctx.Response.StatusCode = 404 }
        } else { $ctx.Response.StatusCode = 404 }
      } elseif ($ctx.Request.HttpMethod -eq "GET" -and $ctx.Request.Url.Host -eq "localhost" -and ($path -eq "/lib/hls.js" -or $path -eq "/lib/mpegts.js")) {
        $ln = $path.Substring(5)
        $lf = Join-Path (Join-Path $Root "lib") $ln
        if ((Test-Path $lf) -and -not $script:libChk[$ln]) {
          $hh = (Get-FileHash -Algorithm SHA256 -Path $lf).Hash.ToUpper()
          if ($hh -eq $libPin[$ln]) { $script:libChk[$ln] = $true } else { Remove-Item $lf -Force -ErrorAction SilentlyContinue }
        }
        if (-not (Test-Path $lf)) {
          try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $lu = "https://cdn.jsdelivr.net/npm/mpegts.js@1.7.3/dist/mpegts.js"
            if ($ln -eq "hls.js") { $lu = "https://cdnjs.cloudflare.com/ajax/libs/hls.js/1.5.13/hls.min.js" }
            New-Item -ItemType Directory -Force -Path (Join-Path $Root "lib") | Out-Null
            $lr = Invoke-WebRequest -UseBasicParsing -Uri $lu -TimeoutSec 20
            $lbts = $lr.RawContentStream.ToArray()
            if ($lbts.Length -gt 50000 -and ([BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($lbts)).Replace("-", "") -eq $libPin[$ln])) { [System.IO.File]::WriteAllBytes($lf, $lbts); $script:libChk[$ln] = $true }
          } catch {}
        }
        if (Test-Path $lf) {
          $lb2 = [System.IO.File]::ReadAllBytes($lf)
          $ctx.Response.ContentType = "application/javascript; charset=utf-8"
          $ctx.Response.Headers.Add("Cache-Control", "max-age=86400")
          $ctx.Response.ContentLength64 = $lb2.Length
          $ctx.Response.OutputStream.Write($lb2, 0, $lb2.Length)
        } else { $ctx.Response.StatusCode = 404 }
      } elseif ($ctx.Request.HttpMethod -eq "GET" -and $path -eq "/lire" -and $ctx.Request.Url.Host -eq "localhost" -and $ctx.Request.QueryString["t"] -eq $tok) {
        $lu = [string]$ctx.Request.QueryString["u"]
        if ($lu -match '^https?://[A-Za-z0-9._~:/?#@&+,;=%\-]+$') {
          $lh = '<!doctype html><meta charset="utf-8"><title>J IPTV</title><style>html,body{margin:0;height:100%;background:#000}video{width:100%;height:100%;outline:0}</style><video src="' + [System.Net.WebUtility]::HtmlEncode($lu) + '" controls autoplay></video>'
          $lb = [System.Text.Encoding]::UTF8.GetBytes($lh)
          $ctx.Response.ContentType = "text/html; charset=utf-8"
          $ctx.Response.Headers.Add("Referrer-Policy", "no-referrer")
          $ctx.Response.ContentLength64 = $lb.Length
          $ctx.Response.OutputStream.Write($lb, 0, $lb.Length)
        } else { $ctx.Response.StatusCode = 400 }
      } elseif (($path -eq "/" -or $path -eq "/index.html") -and $ctx.Request.HttpMethod -eq "GET" -and $ctx.Request.Url.Host -eq "localhost") {
        $html = [System.IO.File]::ReadAllText((Join-Path $Root "index.html"), [System.Text.Encoding]::UTF8).Replace("__TOK__", $tok)
        $b = [System.Text.Encoding]::UTF8.GetBytes($html)
        $ctx.Response.ContentType = "text/html; charset=utf-8"
        $ctx.Response.Headers.Add("Cache-Control", "no-store")
        $ctx.Response.Headers.Add("X-Content-Type-Options", "nosniff")
        $ctx.Response.Headers.Add("X-Frame-Options", "DENY")
        $ctx.Response.Headers.Add("Referrer-Policy", "no-referrer")
        $ctx.Response.Headers.Add("Cross-Origin-Resource-Policy", "same-origin")
        $ctx.Response.Headers.Add("Content-Security-Policy", "default-src * data: blob: 'unsafe-inline'; script-src 'self' 'unsafe-inline' blob: https://cdnjs.cloudflare.com https://cdn.jsdelivr.net; worker-src blob: 'self'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'")
        $ctx.Response.ContentLength64 = $b.Length
        $ctx.Response.OutputStream.Write($b, 0, $b.Length)
      } else { $ctx.Response.StatusCode = 404 }
      $ctx.Response.Close()
    } catch {}
    $task = $l.GetContextAsync()
  }
  if (((Get-Date) - $script:tTick).TotalMilliseconds -gt 1500) { $script:tTick = Get-Date; Step-Trans }
  if ($p -and $p.HasExited -and ((Get-Date) - $last).TotalSeconds -gt 60) { break }
}
Stop-Trans
$l.Stop()
exit 0
