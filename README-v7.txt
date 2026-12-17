ION OS v7 — Windows + Android custom gestures
WINDOWS: Extract ZIP, open Windows, double-click Start-ION.cmd. Uses built-in Windows PowerShell and WinForms, no Studio or Python. Pair speaker in Windows Settings. Edit any of four commands, Save, Arm. Test buttons execute immediately. Ctrl+F8 is a fallback diagnostic. Leave window open (minimized is OK). Stop releases hotkeys. Only run commands you trust. Example commands:
Start-Process 'https://ascend-alwin.vercel.app/'
Start-Process excel.exe
Start-Process 'C:\path\myfile.pdf'
Start-Process notepad.exe; Start-Process calc.exe
Media hotkey can be captured from other devices too; Windows may reserve it or speaker may not transmit all presses. Not a device-specific hook. Four or more presses map to four. Not tested on Windows here.
ANDROID: Existing Gradle project with GitHub Actions build. Upload all extracted files including hidden .github to a GitHub repository, run Actions, download APK artifact. Custom text overrides dropdown when nonempty. Save each mapping. Custom commands use notification to open activity due to Android background restrictions. Examples: open Excel; url https://example.com; volume 30; torch on; timer 1200; say Study time; battery; voice. Semicolon separates commands; activities may compete if several are launched together. No arbitrary shell execution on Android. APK not compiled or tested here. Existing v6 functions retained. Speaker multi-press support not verified on either OS. 
