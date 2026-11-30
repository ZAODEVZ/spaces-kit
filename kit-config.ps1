# Shared helpers: which mic and which headphones this PC uses. Saved in kit.json next to the scripts.
$KitDir = $PSScriptRoot
$KitCfgPath = Join-Path $KitDir 'kit.json'

function Get-KitEndpoints([string]$kind) {
  # kind = 'Microphone' (inputs) or 'Speakers' (outputs). Voicemeeter's own virtual devices are left out.
  $all = Get-PnpDevice -Class AudioEndpoint -PresentOnly | Where-Object { $_.Status -eq 'OK' -and $_.FriendlyName -notmatch 'Voicemeeter|VB-Audio' }
  if ($kind -eq 'Microphone') { $all | Where-Object { $_.FriendlyName -match '^(Microphone|Line|Mic|Headset Microphone|Input)' } }
  else { $all | Where-Object { $_.FriendlyName -match '^(Speakers|Headphones|Headset Earphone|Line Out|Realtek|Digital|Output)' } }
}

function Select-KitEndpoint([string]$kind, [string]$question) {
  $list = @(Get-KitEndpoints $kind)
  if ($list.Count -eq 0) { $list = @(Get-PnpDevice -Class AudioEndpoint -PresentOnly | Where-Object { $_.Status -eq 'OK' -and $_.FriendlyName -notmatch 'Voicemeeter|VB-Audio' }) }
  Write-Host ''; Write-Host $question -ForegroundColor Cyan
  for ($i = 0; $i -lt $list.Count; $i++) { Write-Host ("  {0}. {1}" -f ($i + 1), $list[$i].FriendlyName) }
  do { $n = Read-Host 'Type the number' } until ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $list.Count)
  $list[[int]$n - 1].FriendlyName
}

function Get-KitConfig {
  $cfg = @{ mic = ''; out = ''; duck = 20; duckOn = $true; x = -1; y = 40 }
  try { $j = Get-Content $KitCfgPath -Raw | ConvertFrom-Json; foreach ($k in @($cfg.Keys)) { if ($null -ne $j.$k) { $cfg[$k] = $j.$k } } } catch {}
  $cfg
}

function Save-KitConfig($cfg) { try { $cfg | ConvertTo-Json | Set-Content $KitCfgPath -Encoding utf8 } catch {} }

function Get-KitEndpointId([string]$name) {
  $d = Get-PnpDevice -Class AudioEndpoint -PresentOnly | Where-Object { $_.Status -eq 'OK' -and $_.FriendlyName -eq $name } | Select-Object -First 1
  if ($d) { ($d.InstanceId -split '\\')[-1] }
}
