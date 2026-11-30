# Spaces Kit control panel: always on top. MIC ON/OFF, DUCKING ON/OFF, duck level slider, live mic meter.
# Ducking: when you talk, music from your apps drops to the slider level, then glides back. Settings live in kit.json.
. "$PSScriptRoot\kit-config.ps1"
$cfg = Get-KitConfig
if (-not $cfg.mic) { Write-Host 'Run Setup first.'; exit 1 }

Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
[Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IEVP { int f1(); int f2(); int f3(); int f4(); int f5(); int f6(); int f7(); int f8(); int f9(); int f10(); int f11(); int SetMute([MarshalAs(UnmanagedType.Bool)] bool m, ref Guid g); int GetMute([MarshalAs(UnmanagedType.Bool)] out bool m); }
[Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMeterP { int GetPeakValue(out float p); int GetMeteringChannelCount(out int c); int GetChannelsPeakValues(int c, [Out, MarshalAs(UnmanagedType.LPArray, SizeParamIndex=0)] float[] v); }
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IDevP { int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IEnumP { int f1(); int GetDefaultAudioEndpoint(int flow, int role, out IDevP d); int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string id, out IDevP d); }
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class MMDEP {}
[Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISMP { int f1(); int f2(); int GetSessionEnumerator(out ISEP e); }
[Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISEP { int GetCount(out int c); int GetSession(int i, out ISCP s); }
[Guid("bfb7ff88-7239-4fc9-8fa2-07c950be9c6d"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISCP { int f1(); int f2(); int f3(); int f4(); int f5(); int f6(); int f7(); int f8(); int f9(); int f10(); int f11(); int GetProcessId(out uint p); }
[Guid("87CE5498-68D6-44E5-9215-6DA47EF883D8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISVP { int SetMasterVolume(float l, ref Guid g); int GetMasterVolume(out float l); }
public static class SP {
  static IDevP Dev(string id){ IDevP d; ((IEnumP)new MMDEP()).GetDevice(id,out d); return d; }
  static IEVP Vol(string id){ object o; Guid g=typeof(IEVP).GUID; Dev(id).Activate(ref g,23,IntPtr.Zero,out o); return (IEVP)o; }
  public static bool Muted(string id){ bool m; Vol(id).GetMute(out m); return m; }
  public static void SetMuted(string id, bool m){ Guid z=Guid.Empty; Vol(id).SetMute(m, ref z); }
  public static float Mic(string id){ object o; Guid g=typeof(IMeterP).GUID; Dev(id).Activate(ref g,23,IntPtr.Zero,out o); var m=(IMeterP)o; int c; m.GetMeteringChannelCount(out c); var v=new float[c]; m.GetChannelsPeakValues(c,v); return v[0]; }
  public static void SetMusic(float lvl){ IDevP d; ((IEnumP)new MMDEP()).GetDefaultAudioEndpoint(0,1,out d); object o; Guid g=typeof(ISMP).GUID; d.Activate(ref g,23,IntPtr.Zero,out o); ISEP e; ((ISMP)o).GetSessionEnumerator(out e); int n; e.GetCount(out n);
    for(int i=0;i<n;i++){ ISCP s; e.GetSession(i,out s); uint p; s.GetProcessId(out p); if(p==0) continue; Guid z=Guid.Empty; ((ISVP)s).SetMasterVolume(lvl, ref z); } }
}
"@
$micId = Get-KitEndpointId $cfg.mic
if (-not $micId) { Write-Host "Mic not found: $($cfg.mic). Plug it in, or run Setup again."; exit 1 }

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$green = [System.Drawing.Color]::FromArgb(22,163,74); $red = [System.Drawing.Color]::FromArgb(220,38,38)
$dark = [System.Drawing.Color]::FromArgb(24,24,27); $grey = [System.Drawing.Color]::FromArgb(63,63,70)
$font = New-Object System.Drawing.Font('Segoe UI', 14, [System.Drawing.FontStyle]::Bold)
$small = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)

$f = New-Object System.Windows.Forms.Form
$f.Text = 'SPACE CONTROLS'; $f.TopMost = $true; $f.FormBorderStyle = 'FixedToolWindow'
$f.ClientSize = New-Object System.Drawing.Size(520, 150); $f.BackColor = $dark; $f.StartPosition = 'Manual'
$sw = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$f.Location = New-Object System.Drawing.Point($(if ($cfg.x -ge 0) { $cfg.x } else { [int](($sw.Width - 536) / 2) }), $cfg.y)

$mic = New-Object System.Windows.Forms.Button
$mic.SetBounds(10, 10, 240, 70); $mic.Font = $font; $mic.FlatStyle = 'Flat'; $mic.ForeColor = 'White'; $mic.FlatAppearance.BorderSize = 0
$duckBtn = New-Object System.Windows.Forms.Button
$duckBtn.SetBounds(270, 10, 240, 70); $duckBtn.Font = $font; $duckBtn.FlatStyle = 'Flat'; $duckBtn.ForeColor = 'White'; $duckBtn.FlatAppearance.BorderSize = 0

$lbl = New-Object System.Windows.Forms.Label
$lbl.SetBounds(270, 88, 240, 20); $lbl.Font = $small; $lbl.ForeColor = 'White'
$slider = New-Object System.Windows.Forms.TrackBar
$slider.SetBounds(270, 108, 240, 35); $slider.Minimum = 0; $slider.Maximum = 60; $slider.TickFrequency = 10; $slider.SmallChange = 5; $slider.LargeChange = 10
$slider.Value = [int]$cfg.duck; $slider.BackColor = $dark

$mlbl = New-Object System.Windows.Forms.Label
$mlbl.SetBounds(10, 88, 240, 20); $mlbl.Font = $small; $mlbl.ForeColor = 'White'; $mlbl.Text = 'MIC LEVEL'
$meterBg = New-Object System.Windows.Forms.Panel; $meterBg.SetBounds(10, 112, 240, 22); $meterBg.BackColor = $grey
$meter = New-Object System.Windows.Forms.Panel; $meter.SetBounds(0, 0, 0, 22); $meter.BackColor = $green
$meterBg.Controls.Add($meter)
$f.Controls.AddRange(@($mic, $duckBtn, $lbl, $slider, $mlbl, $meterBg))

$state = @{ floor = 0.01; cur = 1.0; last = [datetime]::MinValue; tick = 0; muted = $false }
function Save-Cfg { $cfg.x = $f.Location.X; $cfg.y = $f.Location.Y; Save-KitConfig $cfg }
function Show-State {
  $m = $state.muted
  $mic.Text = $(if ($m) { 'MIC OFF' } else { 'MIC ON' }); $mic.BackColor = $(if ($m) { $red } else { $green })
  $duckBtn.Text = $(if ($cfg.duckOn) { 'DUCKING ON' } else { 'DUCKING OFF' }); $duckBtn.BackColor = $(if ($cfg.duckOn) { $green } else { $grey })
  $lbl.Text = "MUSIC WHEN I TALK: $($slider.Value)%"
}
try { $state.muted = [SP]::Muted($micId) } catch {}
$mic.Add_Click({ try { [SP]::SetMuted($micId, -not $state.muted); $state.muted = [SP]::Muted($micId) } catch {}; Show-State })
$duckBtn.Add_Click({ $cfg.duckOn = -not $cfg.duckOn; Show-State; Save-Cfg })
$slider.Add_ValueChanged({ $cfg.duck = $slider.Value; Show-State; Save-Cfg })
$f.Add_Move({ if ($f.Visible) { Save-Cfg } })

$t = New-Object System.Windows.Forms.Timer; $t.Interval = 30
$t.Add_Tick({
  try {
    $p = [SP]::Mic($micId)
    if (($state.tick % 20) -eq 0) { $nm = [SP]::Muted($micId); if ($nm -ne $state.muted) { $state.muted = $nm; Show-State } }
    $db = 20 * [math]::Log10([math]::Max($p, 1e-6)); $w = [int][math]::Max(0, [math]::Min(240, (($db + 60) / 60) * 240))
    $meter.Width = $(if ($state.muted) { 0 } else { $w })
    $meter.BackColor = $(if ($db -gt -6) { $red } elseif ($db -gt -18) { [System.Drawing.Color]::FromArgb(234,179,8) } else { $green })
    if ($p -gt 0) { if ($p -lt $state.floor) { $state.floor = $p } else { $state.floor = $state.floor * 0.999 + $p * 0.001 } }
    if (-not $state.muted -and $p -gt $state.floor * 3.16) { $state.last = Get-Date }
    $talking = $cfg.duckOn -and -not $state.muted -and ((Get-Date) - $state.last).TotalMilliseconds -lt 700
    $target = $(if ($talking) { $slider.Value / 100.0 } else { 1.0 })
    if ($target -lt $state.cur) { $state.cur = [math]::Max($target, $state.cur - 0.15) } else { $state.cur = [math]::Min($target, $state.cur + 0.02) }
    if (($state.tick % 3) -eq 0 -or [math]::Abs($state.cur - $target) -gt 0.001) { [SP]::SetMusic([float]$state.cur) }
    $state.tick++
  } catch {}
})
$f.Add_FormClosing({ $t.Stop(); try { [SP]::SetMusic(1.0) } catch {}; Save-Cfg })
# a hidden launcher makes Windows swallow the first show, so show it again once it exists
$f.Add_Shown({ $f.Visible = $false; $f.Visible = $true; $f.TopMost = $true })
Show-State; $t.Start()
[System.Windows.Forms.Application]::Run($f)
