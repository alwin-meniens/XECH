Add-Type -AssemblyName System.Windows.Forms,System.Drawing
Add-Type -ReferencedAssemblies System.Windows.Forms -TypeDefinition @'
using System; using System.Windows.Forms; using System.Runtime.InteropServices;
public class IonForm:Form {
 [DllImport("user32.dll")] public static extern bool RegisterHotKey(IntPtr h,int id,uint mod,uint key);
 [DllImport("user32.dll")] public static extern bool UnregisterHotKey(IntPtr h,int id);
 public event Action<int> Press;
 protected override void WndProc(ref Message m){if(m.Msg==0x312 && Press!=null)Press(m.WParam.ToInt32());base.WndProc(ref m);}
}
'@
$dir=Join-Path $env:LOCALAPPDATA 'ION-OS'; New-Item -ItemType Directory -Force $dir | Out-Null
$file=Join-Path $dir 'gestures.json'
$defaults=@('Start-Process https://www.google.com','Start-Process calc.exe','Start-Process https://ascend-alwin.vercel.app/','Start-Process notepad.exe')
if(Test-Path $file){try{$cfg=Get-Content $file -Raw | ConvertFrom-Json;if($cfg.Count -eq 4){$defaults=@($cfg)}}catch{}}
$f=New-Object IonForm; $f.Text='ION OS v7 | Windows gesture studio';$f.Size=New-Object Drawing.Size(780,480);$f.StartPosition='CenterScreen';$f.BackColor=[Drawing.Color]::FromArgb(20,29,43);$f.ForeColor=[Drawing.Color]::White
function Label($text,$x,$y,$w){$l=New-Object Windows.Forms.Label;$l.Text=$text;$l.SetBounds($x,$y,$w,24);$f.Controls.Add($l)}
function Button($text,$x,$y,$w,$handler){$b=New-Object Windows.Forms.Button;$b.Text=$text;$b.SetBounds($x,$y,$w,30);$b.ForeColor=[Drawing.Color]::Black;$b.Add_Click($handler);$f.Controls.Add($b)}
Label 'CUSTOM GESTURES | Enter your own PowerShell commands (trusted commands only)' 18 18 720
$script:boxes=@();$script:count=0;$script:armed=$false
for($i=0;$i -lt 4;$i++){$y=60+($i*55);Label "$($i+1) press(es)" 18 $y 100;$t=New-Object Windows.Forms.TextBox;$t.SetBounds(122,$y,490,27);$t.Text=$defaults[$i];$f.Controls.Add($t);$script:boxes+= $t;$b=New-Object Windows.Forms.Button;$b.Text='Test';$b.Tag=$i+1;$b.SetBounds(625,$y,100,30);$b.ForeColor=[Drawing.Color]::Black;$b.Add_Click({param($sender,$eventArgs) Invoke-Gesture ([int]$sender.Tag)});$f.Controls.Add($b)}
$script:status=New-Object Windows.Forms.Label;$script:status.SetBounds(18,330,720,70);$script:status.Text='Pair XECH in Windows Bluetooth settings. Save and arm, then test the middle button.';$f.Controls.Add($script:status)
function Invoke-Gesture($n){$cmd=$script:boxes[$n-1].Text.Trim();if(!$cmd){$script:status.Text="Gesture $n: no action";return};try{$encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd));Start-Process powershell.exe -ArgumentList '-NoProfile','-EncodedCommand',$encoded;$script:status.Text="Gesture $n: command launched"}catch{$script:status.Text=$_.Exception.Message}}
$timer=New-Object Windows.Forms.Timer;$timer.Interval=650;$timer.Add_Tick({$timer.Stop();$n=[Math]::Min(4,$script:count);$script:count=0;if($n -gt 0){Invoke-Gesture $n}})
$f.add_Press({param($id) if($script:armed){$script:count++;$script:status.Text="Received press $script:count (key ID $id)";$timer.Stop();$timer.Start()}})
Button 'Save' 18 290 100 {ConvertTo-Json -InputObject @($script:boxes | ForEach-Object {$_.Text}) | Set-Content -Encoding UTF8 $file;$script:status.Text='Saved locally'}
Button 'Arm / test speaker' 130 290 165 {if($script:armed){return};$ok=[IonForm]::RegisterHotKey($f.Handle,1,0x4000,0xB3);$fallback=[IonForm]::RegisterHotKey($f.Handle,2,0x4002,0x77);$script:armed=$ok -or $fallback;$script:status.Text="Media key registration: $ok. Ctrl+F8 fallback: $fallback. Press XECH middle button to test."}
Button 'Stop' 305 290 100 {$script:armed=$false;$timer.Stop();$script:count=0;[IonForm]::UnregisterHotKey($f.Handle,1)|Out-Null;[IonForm]::UnregisterHotKey($f.Handle,2)|Out-Null;$script:status.Text='Stopped'}
$f.Add_FormClosed({$timer.Stop();[IonForm]::UnregisterHotKey($f.Handle,1)|Out-Null;[IonForm]::UnregisterHotKey($f.Handle,2)|Out-Null})
[void]$f.ShowDialog()
