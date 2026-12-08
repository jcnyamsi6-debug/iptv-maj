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
# appli PC (v16.2) : installe la fenetre integree (main.js v2 : vrai plein ecran, boutons integres). Copie verifiee par empreinte, prise en compte au prochain lancement.
try {
  $mjSha = '60715A9331460CEC67AA8E8A765CAA845413D2424FBDF55F402B21003DDA357E'
  $mjB64 = 'Y29uc3QgeyBhcHAsIEJyb3dzZXJXaW5kb3csIE1lbnUsIHNoZWxsLCBzZXNzaW9uLCBzY3JlZW4gfSA9IHJlcXVpcmUoJ2VsZWN0cm9uJyk7CmNvbnN0IHsgc3Bhd24gfSA9IHJlcXVpcmUoJ2NoaWxkX3Byb2Nlc3MnKTsKY29uc3QgcGF0aCA9IHJlcXVpcmUoJ3BhdGgnKSwgZnMgPSByZXF1aXJlKCdmcycpLCBodHRwID0gcmVxdWlyZSgnaHR0cCcpOwpjb25zdCBQT1JUID0gODc2NTsKLy8gdjIgOiB2cmFpIHBsZWluIGVjcmFuIGF1IGxhbmNlbWVudCwgcGx1cyBkZSBiYXJyZSBkZSBmZW5ldHJlIFdpbmRvd3MgKGJvdXRvbnMgaW50ZWdyZXMgYSBsJ2FwcGxpKQpjb25zdCBXSU5WID0gMjsKZnVuY3Rpb24gc3RGaWxlKCkgeyByZXR1cm4gcGF0aC5qb2luKGFwcC5nZXRQYXRoKCd1c2VyRGF0YScpLCAnZmVuZXRyZS5qc29uJyk7IH0KZnVuY3Rpb24gcmVhZFN0KCkgeyB0cnkgeyByZXR1cm4gSlNPTi5wYXJzZShmcy5yZWFkRmlsZVN5bmMoc3RGaWxlKCksICd1dGY4JykpIHx8IHt9OyB9IGNhdGNoIChlKSB7IHJldHVybiB7fTsgfSB9CmZ1bmN0aW9uIHNhdmVTdChvKSB7IHRyeSB7IGZzLndyaXRlRmlsZVN5bmMoc3RGaWxlKCksIEpTT04uc3RyaW5naWZ5KG8pKTsgfSBjYXRjaCAoZSkge30gfQphcHAuc2V0QXBwVXNlck1vZGVsSWQoJ0ogSVBUVicpOwphcHAuY29tbWFuZExpbmUuYXBwZW5kU3dpdGNoKCdhdXRvcGxheS1wb2xpY3knLCAnbm8tdXNlci1nZXN0dXJlLXJlcXVpcmVkJyk7CmFwcC5jb21tYW5kTGluZS5hcHBlbmRTd2l0Y2goJ2lnbm9yZS1ncHUtYmxvY2tsaXN0Jyk7CmFwcC5jb21tYW5kTGluZS5hcHBlbmRTd2l0Y2goJ2VuYWJsZS1ncHUtcmFzdGVyaXphdGlvbicpOwphcHAuY29tbWFuZExpbmUuYXBwZW5kU3dpdGNoKCdlbmFibGUtemVyby1jb3B5Jyk7CmFwcC5jb21tYW5kTGluZS5hcHBlbmRTd2l0Y2goJ2Rpc2FibGUtZmVhdHVyZXMnLCAnQ2FsY3VsYXRlTmF0aXZlV2luT2NjbHVzaW9uJyk7CmFwcC5jb21tYW5kTGluZS5hcHBlbmRTd2l0Y2goJ2VuYWJsZS1mZWF0dXJlcycsICdQbGF0Zm9ybUhFVkNEZWNvZGVyU3VwcG9ydCcpOwppZiAoIWFwcC5yZXF1ZXN0U2luZ2xlSW5zdGFuY2VMb2NrKCkpIHsgYXBwLmV4aXQoMCk7IH0KbGV0IHJvb3QgPSAnJzsKdHJ5IHsgcm9vdCA9IGZzLnJlYWRGaWxlU3luYyhwYXRoLmpvaW4oX19kaXJuYW1lLCAncmFjaW5lLnR4dCcpLCAndXRmOCcpLnRyaW0oKTsgfSBjYXRjaCAoZSkge30KbGV0IHNydiA9IG51bGwsIHdpbiA9IG51bGw7CmZ1bmN0aW9uIHBpbmcoY2IpIHsgY29uc3QgciA9IGh0dHAuZ2V0KHsgaG9zdDogJ2xvY2FsaG9zdCcsIHBvcnQ6IFBPUlQsIHBhdGg6ICcvJywgdGltZW91dDogMTUwMCB9LCByZXMgPT4geyByZXMucmVzdW1lKCk7IGNiKHJlcy5zdGF0dXNDb2RlID09PSAyMDApOyB9KTsgci5vbignZXJyb3InLCAoKSA9PiBjYihmYWxzZSkpOyByLm9uKCd0aW1lb3V0JywgKCkgPT4geyByLmRlc3Ryb3koKTsgY2IoZmFsc2UpOyB9KTsgfQpmdW5jdGlvbiBzdGFydFNlcnZlcigpIHsKICBjb25zdCBwcyA9IHBhdGguam9pbihyb290LCAnc2VydmV1ci5wczEnKTsKICBzcnYgPSBzcGF3bigncG93ZXJzaGVsbC5leGUnLCBbJy1Ob1Byb2ZpbGUnLCAnLUV4ZWN1dGlvblBvbGljeScsICdCeXBhc3MnLCAnLVdpbmRvd1N0eWxlJywgJ0hpZGRlbicsICctRmlsZScsIHBzLCAnLVJvb3QnLCByb290LCAnLU5vQnJvd3NlciddLCB7IHdpbmRvd3NIaWRlOiB0cnVlLCBzdGRpbzogJ2lnbm9yZScgfSk7CiAgc3J2Lm9uKCdleGl0JywgKCkgPT4geyBzcnYgPSBudWxsOyB9KTsKfQpmdW5jdGlvbiB3YWl0U2VydmVyKG4sIGNiKSB7IHBpbmcob2sgPT4geyBpZiAob2spIHJldHVybiBjYih0cnVlKTsgaWYgKG4gPD0gMCkgcmV0dXJuIGNiKGZhbHNlKTsgc2V0VGltZW91dCgoKSA9PiB3YWl0U2VydmVyKG4gLSAxLCBjYiksIDQwMCk7IH0pOyB9CmZ1bmN0aW9uIGNyZWF0ZVdpbmRvdygpIHsKICBjb25zdCB3YSA9IHNjcmVlbi5nZXRQcmltYXJ5RGlzcGxheSgpLndvcmtBcmVhOwogIHdpbiA9IG5ldyBCcm93c2VyV2luZG93KHsKICAgIHg6IHdhLnggKyBNYXRoLm1heCgwLCBNYXRoLnJvdW5kKCh3YS53aWR0aCAtIE1hdGgubWluKHdhLndpZHRoLCAxMzY2KSkgLyAyKSksIHk6IHdhLnkgKyBNYXRoLm1heCgwLCBNYXRoLnJvdW5kKCh3YS5oZWlnaHQgLSBNYXRoLm1pbih3YS5oZWlnaHQsIDgyMCkpIC8gMikpLCB3aWR0aDogTWF0aC5taW4od2Eud2lkdGgsIDEzNjYpLCBoZWlnaHQ6IE1hdGgubWluKHdhLmhlaWdodCwgODIwKSwgbWluV2lkdGg6IDkwMCwgbWluSGVpZ2h0OiA2MDAsIHNob3c6IGZhbHNlLCBiYWNrZ3JvdW5kQ29sb3I6ICcjMGIwZDEyJywgdGl0bGU6ICdKIElQVFYnLCBmcmFtZTogZmFsc2UsIHRoaWNrRnJhbWU6IHRydWUsCiAgICBpY29uOiBwYXRoLmpvaW4ocm9vdCwgJ2ppcHR2LmljbycpLCBhdXRvSGlkZU1lbnVCYXI6IHRydWUsCiAgICB3ZWJQcmVmZXJlbmNlczogeyB3ZWJTZWN1cml0eTogZmFsc2UsIGFsbG93UnVubmluZ0luc2VjdXJlQ29udGVudDogdHJ1ZSwgYmFja2dyb3VuZFRocm90dGxpbmc6IGZhbHNlLCBzcGVsbGNoZWNrOiBmYWxzZSwgbm9kZUludGVncmF0aW9uOiBmYWxzZSwgY29udGV4dElzb2xhdGlvbjogdHJ1ZSwgc2FuZGJveDogdHJ1ZSwgd2Vidmlld1RhZzogZmFsc2UsIGVuYWJsZUJsaW5rRmVhdHVyZXM6ICcnIH0KICB9KTsKICBNZW51LnNldEFwcGxpY2F0aW9uTWVudShudWxsKTsKICBjb25zdCBzdDAgPSByZWFkU3QoKSwgZnVsbDAgPSBzdDAuZnVsbCAhPT0gZmFsc2U7CiAgd2luLm9uY2UoJ3JlYWR5LXRvLXNob3cnLCAoKSA9PiB7IHdpbi5tYXhpbWl6ZSgpOyBpZiAoZnVsbDApIHdpbi5zZXRGdWxsU2NyZWVuKHRydWUpOyB3aW4uc2hvdygpOyB9KTsKICBjb25zdCB0ZWxsID0gKCkgPT4geyBpZiAoIXdpbikgcmV0dXJuOyBjb25zdCBmID0gd2luLmlzRnVsbFNjcmVlbigpLCBteCA9IHdpbi5pc01heGltaXplZCgpOyB3aW4ud2ViQ29udGVudHMuZXhlY3V0ZUphdmFTY3JpcHQoJ3dpbmRvdy5fX2p3JiZ3aW5kb3cuX19qdygnICsgKGYgPyAxIDogMCkgKyAnLCcgKyAobXggPyAxIDogMCkgKyAnKScsIGZhbHNlKS5jYXRjaCgoKSA9PiB7fSk7IH07CiAgd2luLm9uKCdlbnRlci1mdWxsLXNjcmVlbicsICgpID0+IHsgc2F2ZVN0KHsgZnVsbDogdHJ1ZSB9KTsgdGVsbCgpOyB9KTsKICB3aW4ub24oJ2xlYXZlLWZ1bGwtc2NyZWVuJywgKCkgPT4geyBpZiAoIXdpbi5fX3F1aXQpIHNhdmVTdCh7IGZ1bGw6IGZhbHNlIH0pOyB0ZWxsKCk7IH0pOwogIHdpbi5vbignbWF4aW1pemUnLCB0ZWxsKTsgd2luLm9uKCd1bm1heGltaXplJywgdGVsbCk7CiAgd2luLndlYkNvbnRlbnRzLm9uKCdkaWQtZmluaXNoLWxvYWQnLCB0ZWxsKTsKICB3aW4ud2ViQ29udGVudHMuc2V0VXNlckFnZW50KHdpbi53ZWJDb250ZW50cy5nZXRVc2VyQWdlbnQoKSArICcgamlwdHYtd2luLycgKyBXSU5WKTsKICAvLyBGMTEgOiBwbGVpbiBlY3JhbiAvIGZlbmV0cmUKICB3aW4ud2ViQ29udGVudHMub24oJ2JlZm9yZS1pbnB1dC1ldmVudCcsIChlLCBpKSA9PiB7IGlmIChpLnR5cGUgPT09ICdrZXlEb3duJyAmJiBpLmtleSA9PT0gJ0YxMScpIHsgZS5wcmV2ZW50RGVmYXVsdCgpOyB3aW4uc2V0RnVsbFNjcmVlbighd2luLmlzRnVsbFNjcmVlbigpKTsgfSB9KTsKICAvLyBib3V0b25zIGludGVncmVzIGEgbGEgcGFnZSA6IGh0dHA6Ly9sb2NhbGhvc3Q6ODc2NS9fX3dpbi88YWN0aW9uPiAoamFtYWlzIGVudm95ZSBhdSBzZXJ2ZXVyKQogIHdpbi53ZWJDb250ZW50cy5zZXNzaW9uLndlYlJlcXVlc3Qub25CZWZvcmVSZXF1ZXN0KHsgdXJsczogWydodHRwOi8vbG9jYWxob3N0OicgKyBQT1JUICsgJy9fX3dpbi8qJ10gfSwgKGQsIGNiKSA9PiB7CiAgICBjYih7IGNhbmNlbDogdHJ1ZSB9KTsKICAgIGlmICghd2luIHx8IGQud2ViQ29udGVudHNJZCAhPT0gd2luLndlYkNvbnRlbnRzLmlkKSByZXR1cm47CiAgICBjb25zdCBhID0gZC51cmwuc3BsaXQoJy9fX3dpbi8nKVsxXSB8fCAnJzsKICAgIGlmIChhID09PSAncGxlaW4nKSB3aW4uc2V0RnVsbFNjcmVlbighd2luLmlzRnVsbFNjcmVlbigpKTsKICAgIGVsc2UgaWYgKGEgPT09ICdyZWR1aXJlJykgd2luLm1pbmltaXplKCk7CiAgICBlbHNlIGlmIChhID09PSAnYWdyYW5kaXInKSB7IGlmICh3aW4uaXNGdWxsU2NyZWVuKCkpIHdpbi5zZXRGdWxsU2NyZWVuKGZhbHNlKTsgZWxzZSBpZiAod2luLmlzTWF4aW1pemVkKCkpIHdpbi51bm1heGltaXplKCk7IGVsc2Ugd2luLm1heGltaXplKCk7IH0KICAgIGVsc2UgaWYgKGEgPT09ICdmZXJtZXInKSB7IHdpbi5fX3F1aXQgPSAxOyB3aW4uY2xvc2UoKTsgfQogIH0pOwogIHdpbi53ZWJDb250ZW50cy5zZXRXaW5kb3dPcGVuSGFuZGxlcigoeyB1cmwgfSkgPT4geyBpZiAoL15odHRwcz86Ly50ZXN0KHVybCkgJiYgIS9sb2NhbGhvc3Q6ODc2NS8udGVzdCh1cmwpKSBzaGVsbC5vcGVuRXh0ZXJuYWwodXJsKTsgcmV0dXJuIHsgYWN0aW9uOiAnZGVueScgfTsgfSk7CiAgd2luLndlYkNvbnRlbnRzLm9uKCd3aWxsLW5hdmlnYXRlJywgKGUsIHVybCkgPT4geyBpZiAoIS9eaHR0cDpcL1wvbG9jYWxob3N0Ojg3NjVcLy8udGVzdCh1cmwpKSB7IGUucHJldmVudERlZmF1bHQoKTsgaWYgKC9eaHR0cHM/Oi8udGVzdCh1cmwpKSBzaGVsbC5vcGVuRXh0ZXJuYWwodXJsKTsgfSB9KTsKICB3aW4ub24oJ3BhZ2UtdGl0bGUtdXBkYXRlZCcsIGUgPT4gZS5wcmV2ZW50RGVmYXVsdCgpKTsKICB3aW4ub24oJ2Nsb3NlZCcsICgpID0+IHsgd2luID0gbnVsbDsgfSk7CiAgbGV0IGljbyA9ICcnOyB0cnkgeyBpY28gPSBmcy5yZWFkRmlsZVN5bmMocGF0aC5qb2luKHJvb3QsICdqaXB0di5pY28nKSkudG9TdHJpbmcoJ2Jhc2U2NCcpOyB9IGNhdGNoIChlKSB7fQogIGNvbnN0IFNQTCA9ICc8IWRvY3R5cGUgaHRtbD48aHRtbD48aGVhZD48bWV0YSBjaGFyc2V0PSJ1dGYtOCI+PHN0eWxlPmh0bWwsYm9keXttYXJnaW46MDtoZWlnaHQ6MTAwJTtvdmVyZmxvdzpoaWRkZW47YmFja2dyb3VuZDojMGIwZDEyfScKICAgICsgJ2JvZHl7ZGlzcGxheTpmbGV4O2ZsZXgtZGlyZWN0aW9uOmNvbHVtbjthbGlnbi1pdGVtczpjZW50ZXI7anVzdGlmeS1jb250ZW50OmNlbnRlcjtnYXA6MTZweDtiYWNrZ3JvdW5kOnJhZGlhbC1ncmFkaWVudChlbGxpcHNlIGF0IDUwJSA0NCUsIzFiMjA0MCAwJSwjMGIwZDEyIDY0JSk7Zm9udC1mYW1pbHk6IlNlZ29lIFVJIixzeXN0ZW0tdWksc2Fucy1zZXJpZjstd2Via2l0LWFwcC1yZWdpb246ZHJhZzt1c2VyLXNlbGVjdDpub25lfScKICAgICsgJ2JvZHk6OmJlZm9yZXtjb250ZW50OiIiO3Bvc2l0aW9uOmFic29sdXRlO2xlZnQ6NTAlO3RvcDo1MCU7d2lkdGg6NTYwcHg7aGVpZ2h0OjU2MHB4O21hcmdpbjotMzMwcHggMCAwIC0yODBweDtib3JkZXItcmFkaXVzOjUwJTtiYWNrZ3JvdW5kOnJhZGlhbC1ncmFkaWVudChjaXJjbGUscmdiYSgxMjQsMTA4LDI1NSwuMzIpLHJnYmEoNzksMTk1LDI1NSwuMDcpIDQ2JSx0cmFuc3BhcmVudCA3MCUpO2FuaW1hdGlvbjpoIDEuNXMgY3ViaWMtYmV6aWVyKC4xNiwxLC4zLDEpIGJvdGh9JwogICAgKyAnLmx7cG9zaXRpb246cmVsYXRpdmU7d2lkdGg6MTMycHg7aGVpZ2h0OjEzMnB4O2JvcmRlci1yYWRpdXM6MzBweDtvdmVyZmxvdzpoaWRkZW47Ym94LXNoYWRvdzowIDI2cHggNzBweCByZ2JhKDAsMCwwLC41NSksMCAwIDAgMXB4IHJnYmEoMjU1LDI1NSwyNTUsLjA3KTthbmltYXRpb246aSAuOTVzIGN1YmljLWJlemllciguMTYsMSwuMywxKSBib3RofS5sIGltZ3t3aWR0aDoxMDAlO2hlaWdodDoxMDAlO2Rpc3BsYXk6YmxvY2t9JwogICAgKyAnLnN7cG9zaXRpb246YWJzb2x1dGU7aW5zZXQ6MDtiYWNrZ3JvdW5kOmxpbmVhci1ncmFkaWVudCgxMTVkZWcsdHJhbnNwYXJlbnQgMzAlLHJnYmEoMjU1LDI1NSwyNTUsLjUpIDUwJSx0cmFuc3BhcmVudCA3MCUpO3RyYW5zZm9ybTp0cmFuc2xhdGVYKC0xMzAlKTthbmltYXRpb246dyAxLjFzIGN1YmljLWJlemllciguNCwwLC4yLDEpIC42cyBib3RofScKICAgICsgJ2J7cG9zaXRpb246cmVsYXRpdmU7bWFyZ2luLXRvcDo4cHg7Zm9udDo4MDAgNDBweC8xICJTZWdvZSBVSSIsc3lzdGVtLXVpLHNhbnMtc2VyaWY7bGV0dGVyLXNwYWNpbmc6LjA0ZW07YmFja2dyb3VuZDpsaW5lYXItZ3JhZGllbnQoOTBkZWcsIzhiN2JmZiwjNGZjM2ZmKTstd2Via2l0LWJhY2tncm91bmQtY2xpcDp0ZXh0O2JhY2tncm91bmQtY2xpcDp0ZXh0O2NvbG9yOnRyYW5zcGFyZW50O2FuaW1hdGlvbjp0IC44NXMgY3ViaWMtYmV6aWVyKC4xNiwxLC4zLDEpIC4zMnMgYm90aH0nCiAgICArICdlbXtwb3NpdGlvbjpyZWxhdGl2ZTtmb250OjYwMCAxM3B4LzEgIlNlZ29lIFVJIixzeXN0ZW0tdWksc2Fucy1zZXJpZjtsZXR0ZXItc3BhY2luZzouMzRlbTt0ZXh0LXRyYW5zZm9ybTp1cHBlcmNhc2U7Y29sb3I6cmdiYSgyNTUsMjU1LDI1NSwuNSk7Zm9udC1zdHlsZTpub3JtYWw7YW5pbWF0aW9uOmYgLjhzIGVhc2UgLjYycyBib3RofScKICAgICsgJ2l7cG9zaXRpb246cmVsYXRpdmU7d2lkdGg6MTYwcHg7aGVpZ2h0OjNweDttYXJnaW4tdG9wOjE4cHg7Ym9yZGVyLXJhZGl1czozcHg7YmFja2dyb3VuZDpyZ2JhKDI1NSwyNTUsMjU1LC4xMik7b3ZlcmZsb3c6aGlkZGVuO2FuaW1hdGlvbjpmIC42cyBlYXNlIC44cyBib3RofWk6OmFmdGVye2NvbnRlbnQ6IiI7cG9zaXRpb246YWJzb2x1dGU7dG9wOjA7Ym90dG9tOjA7d2lkdGg6NDAlO2JhY2tncm91bmQ6bGluZWFyLWdyYWRpZW50KDkwZGVnLCM4YjdiZmYsIzRmYzNmZik7Ym9yZGVyLXJhZGl1czozcHg7YW5pbWF0aW9uOnAgMS4xcyBlYXNlLWluLW91dCBpbmZpbml0ZX0nCiAgICArICdAa2V5ZnJhbWVzIGl7MCV7b3BhY2l0eTowO3RyYW5zZm9ybTpzY2FsZSguNTUpIHRyYW5zbGF0ZVkoMTJweCl9NjAle29wYWNpdHk6MX0xMDAle29wYWNpdHk6MTt0cmFuc2Zvcm06bm9uZX19QGtleWZyYW1lcyBoe2Zyb217b3BhY2l0eTowO3RyYW5zZm9ybTpzY2FsZSguNCl9dG97b3BhY2l0eToxO3RyYW5zZm9ybTpub25lfX1Aa2V5ZnJhbWVzIHd7dG97dHJhbnNmb3JtOnRyYW5zbGF0ZVgoMTMwJSl9fScKICAgICsgJ0BrZXlmcmFtZXMgdHtmcm9te29wYWNpdHk6MDt0cmFuc2Zvcm06dHJhbnNsYXRlWSgxOHB4KX10b3tvcGFjaXR5OjE7dHJhbnNmb3JtOm5vbmV9fUBrZXlmcmFtZXMgZntmcm9te29wYWNpdHk6MDt0cmFuc2Zvcm06dHJhbnNsYXRlWSg4cHgpfXRve29wYWNpdHk6MTt0cmFuc2Zvcm06bm9uZX19QGtleWZyYW1lcyBwezAle2xlZnQ6LTQwJX0xMDAle2xlZnQ6MTAwJX19JwogICAgKyAnQG1lZGlhIChwcmVmZXJzLXJlZHVjZWQtbW90aW9uOnJlZHVjZSl7Kixib2R5OjpiZWZvcmV7YW5pbWF0aW9uOm5vbmUhaW1wb3J0YW50fX08L3N0eWxlPjwvaGVhZD48Ym9keT48ZGl2IGNsYXNzPSJsIj48aW1nIHNyYz0iZGF0YTppbWFnZS94LWljb247YmFzZTY0LCcgKyBpY28gKyAnIj48c3BhbiBjbGFzcz0icyI+PC9zcGFuPjwvZGl2PjxiPkogSVBUVjwvYj48ZW0+RmlsbXMgwrcgU8OpcmllcyDCtyBUw6lsw6k8L2VtPjxpPjwvaT48L2JvZHk+PC9odG1sPic7CiAgY29uc3QgdDAgPSBEYXRlLm5vdygpOwogIHdpbi5sb2FkVVJMKCdkYXRhOnRleHQvaHRtbDtjaGFyc2V0PXV0Zi04LCcgKyBlbmNvZGVVUklDb21wb25lbnQoU1BMKSk7CiAgd2FpdFNlcnZlcig0MCwgb2sgPT4gewogICAgaWYgKCF3aW4pIHJldHVybjsKICAgIC8vIGxhaXNzZXIgbCdhbmltYXRpb24gZCdvdXZlcnR1cmUgc2UgdGVybWluZXIgKDEsMyBzKSBhdmFudCBkJ2FmZmljaGVyIGwnYXBwbGkKICAgIGlmIChvaykgc2V0VGltZW91dCgoKSA9PiB7IGlmICh3aW4pIHdpbi5sb2FkVVJMKCdodHRwOi8vbG9jYWxob3N0OicgKyBQT1JUICsgJy8nKTsgfSwgTWF0aC5tYXgoMCwgMTMwMCAtIChEYXRlLm5vdygpIC0gdDApKSk7CiAgICBlbHNlIHdpbi5sb2FkVVJMKCdkYXRhOnRleHQvaHRtbDtjaGFyc2V0PXV0Zi04LCcgKyBlbmNvZGVVUklDb21wb25lbnQoJzxib2R5IHN0eWxlPSJtYXJnaW46MDtiYWNrZ3JvdW5kOiMwZTEwMTY7Y29sb3I6I2ZmZjtmb250OjE2cHggU2Vnb2UgVUk7cGFkZGluZzo0MHB4Ij5JbXBvc3NpYmxlIGRlIGTDqW1hcnJlciBKIElQVFYgKGxlIHNlcnZldXIgbG9jYWwgbmUgcsOpcG9uZCBwYXMpLiBWw6lyaWZpZSBxdWUgbGUgZG9zc2llciBpcHR2LXBjIGVzdCB0b3Vqb3VycyDDoCBzYSBwbGFjZSA6ICcgKyByb290LnJlcGxhY2UoLzwvZywgJycpICsgJzwvYm9keT4nKSk7CiAgfSk7Cn0KYXBwLm9uKCdzZWNvbmQtaW5zdGFuY2UnLCAoKSA9PiB7IGlmICh3aW4pIHsgaWYgKHdpbi5pc01pbmltaXplZCgpKSB3aW4ucmVzdG9yZSgpOyB3aW4uZm9jdXMoKTsgfSB9KTsKYXBwLndoZW5SZWFkeSgpLnRoZW4oKCkgPT4gewogIHNlc3Npb24uZGVmYXVsdFNlc3Npb24uc2V0UGVybWlzc2lvblJlcXVlc3RIYW5kbGVyKCh3YywgcGVybSwgY2IpID0+IGNiKC9eaHR0cDpcL1wvbG9jYWxob3N0Ojg3NjVcLy8udGVzdCh3Yy5nZXRVUkwoKSkgJiYgWydmdWxsc2NyZWVuJywgJ25vdGlmaWNhdGlvbnMnLCAnY2xpcGJvYXJkLXNhbml0aXplZC13cml0ZSddLmluY2x1ZGVzKHBlcm0pKSk7CiAgYXBwLm9uKCd3ZWItY29udGVudHMtY3JlYXRlZCcsIChlLCBjKSA9PiB7IGMub24oJ3dpbGwtYXR0YWNoLXdlYnZpZXcnLCBldiA9PiBldi5wcmV2ZW50RGVmYXVsdCgpKTsgfSk7CiAgcGluZyh1cCA9PiB7IGlmICghdXApIHN0YXJ0U2VydmVyKCk7IGNyZWF0ZVdpbmRvdygpOyB9KTsKfSk7CmFwcC5vbignd2luZG93LWFsbC1jbG9zZWQnLCAoKSA9PiB7IGFwcC5xdWl0KCk7IH0pOwphcHAub24oJ3F1aXQnLCAoKSA9PiB7IHRyeSB7IGlmIChzcnYpIHNwYXduKCd0YXNra2lsbCcsIFsnL3BpZCcsIFN0cmluZyhzcnYucGlkKSwgJy90JywgJy9mJ10sIHsgd2luZG93c0hpZGU6IHRydWUgfSk7IH0gY2F0Y2ggKGUpIHt9IH0pOwo='
  foreach ($mjp in @((Join-Path $Root "app\main.js"), (Join-Path $Root "app\dist\J IPTV-win32-x64\resources\app\main.js"))) {
    if (Test-Path -LiteralPath (Split-Path -Parent $mjp)) {
      $mjc = $null; if (Test-Path -LiteralPath $mjp) { $mjc = (Get-FileHash -Algorithm SHA256 -LiteralPath $mjp).Hash.ToUpper() }
      if ($mjc -ne $mjSha) {
        [System.IO.File]::WriteAllBytes($mjp + ".new", [Convert]::FromBase64String($mjB64))
        if ((Get-FileHash -Algorithm SHA256 -LiteralPath ($mjp + ".new")).Hash.ToUpper() -eq $mjSha) { Move-Item -Force -LiteralPath ($mjp + ".new") -Destination $mjp } else { Remove-Item -LiteralPath ($mjp + ".new") -Force -ErrorAction SilentlyContinue }
      }
    }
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
