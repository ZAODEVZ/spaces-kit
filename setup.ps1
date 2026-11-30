# Spaces Kit setup: your mic + your PC music -> one clean feed for an X Space, and you hear yourself.
# Needs Voicemeeter Standard (free, vb-audio.com/Voicemeeter) installed and the PC restarted once.
param([switch]$Again)   # -Again asks for the mic and headphones again
. "$PSScriptRoot\kit-config.ps1"

$vmDir = 'C:\Program Files (x86)\VB\Voicemeeter'
if (-not (Test-Path "$vmDir\voicemeeter.exe")) {
  Write-Host 'Voicemeeter is not installed. Get Voicemeeter Standard (free) at https://vb-audio.com/Voicemeeter/ then restart the PC and run Setup again.' -ForegroundColor Yellow
  exit 1
}

$cfg = Get-KitConfig
if ($Again -or -not $cfg.mic -or -not (Get-KitEndpointId $cfg.mic)) { $cfg.mic = Select-KitEndpoint 'Microphone' 'Which one is your mic?' }
if ($Again -or -not $cfg.out -or -not (Get-KitEndpointId $cfg.out)) { $cfg.out = Select-KitEndpoint 'Speakers' 'Which one are your headphones or speakers?' }
Save-KitConfig $cfg

if (-not (Get-Process voicemeeter -ErrorAction SilentlyContinue)) { Start-Process "$vmDir\voicemeeter.exe"; Start-Sleep 4 }

Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class KitVM {
  [DllImport(@"$vmDir\VoicemeeterRemote64.dll")] public static extern int VBVMR_Login();
  [DllImport(@"$vmDir\VoicemeeterRemote64.dll")] public static extern int VBVMR_Logout();
  [DllImport(@"$vmDir\VoicemeeterRemote64.dll")] public static extern int VBVMR_SetParameters(string s);
  [DllImport(@"$vmDir\VoicemeeterRemote64.dll")] public static extern int VBVMR_IsParametersDirty();
}
"@
[KitVM]::VBVMR_Login() | Out-Null; Start-Sleep 1
$script = @(
  "Bus[0].device.wdm=""$($cfg.out)""",       # A1 = your headphones
  "Strip[0].device.wdm=""$($cfg.mic)""",     # Hardware In 1 = your mic
  'Strip[0].Mono=1', 'Strip[0].Mute=0', 'Strip[0].A1=1', 'Strip[0].B1=1', 'Strip[0].Gain=0',  # mic -> Space + your ears
  'Strip[0].Audibility=4',                                                                  # light compressor: even radio voice
  'Strip[1].Mute=1', 'Strip[1].A1=0', 'Strip[1].B1=0',                                      # In 2 unused
  'Strip[2].Mute=0', 'Strip[2].A1=1', 'Strip[2].B1=1', 'Strip[2].Gain=-3',                  # PC music -> ears + Space
  'Bus[0].Mute=0', 'Bus[1].Mute=0', 'Bus[1].Gain=0'
) -join ';'
[KitVM]::VBVMR_SetParameters($script) | Out-Null
Start-Sleep 2; [KitVM]::VBVMR_IsParametersDirty() | Out-Null
[KitVM]::VBVMR_Logout() | Out-Null

# Windows default playback = Voicemeeter Input (all apps' music goes in), default recording = Voicemeeter Out B1 (the Space hears this)
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
[ComImport, Guid("f8679f50-850a-41cf-9c72-430f290290c8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IKitPolicy {
  int a(); int b(); int c(); int d(); int e(); int f(); int g(); int h(); int i(); int j();
  [PreserveSig] int SetDefaultEndpoint([MarshalAs(UnmanagedType.LPWStr)] string id, int role);
  int k();
}
[ComImport, Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9")] class KitPolicyClient {}
public static class KitDefaults {
  public static void Set(string id) { var p = (IKitPolicy)new KitPolicyClient(); for (int r = 0; r < 3; r++) p.SetDefaultEndpoint(id, r); }
}
"@
$play = Get-KitEndpointId 'Voicemeeter Input (VB-Audio Voicemeeter VAIO)'
$rec  = Get-KitEndpointId 'Voicemeeter Out B1 (VB-Audio Voicemeeter VAIO)'
if ($play) { [KitDefaults]::Set($play) }
if ($rec)  { [KitDefaults]::Set($rec) }

Write-Host ''
Write-Host "Mic: $($cfg.mic)" -ForegroundColor Green
Write-Host "Headphones: $($cfg.out)" -ForegroundColor Green
Write-Host 'Done. In the X Space, if it asks for a mic, pick "Voicemeeter Out B1". Play music from any app and the Space hears it.' -ForegroundColor Green
