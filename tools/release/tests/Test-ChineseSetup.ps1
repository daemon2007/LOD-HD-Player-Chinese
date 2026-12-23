#requires -Version 5.1
<#
.SYNOPSIS
  Setup, start-up messages, logs, shortcut and uninstall of the Chinese-disc build, on small offline fixtures.
.DESCRIPTION
  Answers Setup's real questions. Never looks at, or writes to, the usual folders of this PC. The fixture game shows a
  small window for a few seconds. Needs the full Git history (for the 0.0.4 and 0.0.5 releases) and a JDK 25.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Python, [Parameter(Mandatory)][string]$JavaHome, [Parameter(Mandatory)][string]$Scratch, [string]$Only = '')
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'Run with Windows PowerShell 5.1.' }
$Scratch = [IO.Path]::GetFullPath($Scratch)
if (Test-Path -LiteralPath $Scratch) { throw 'Select a new fixture directory.' }
[void][IO.Directory]::CreateDirectory("$Scratch\temp")
foreach ($release in 'new','0.0.4','0.0.5','english') {
  & $Python -B (Join-Path $PSScriptRoot 'chinese_setup_fixtures.py') $Scratch $JavaHome $release
  if ($LASTEXITCODE) { throw 'Could not build offline packages.' }
}
# Folder names with spaces and Chinese letters. This file is ASCII, so they are written as code points.
$game = -join [char[]](0x6E38,0x620F)
$desk = -join [char[]](0x684C,0x9762)
$linkNameTw = -join [char[]](0x9F8D,0x9A0E,0x58EB,0x50B3,0x8AAA)
$linkName = -join [char[]](0x9F99,0x9A91,0x58EB,0x4F20,0x8BF4)
$script:passed = 0
$script:failed = @()
$script:case = $null

function Put([string]$Path, [string]$Value) {
  [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path))
  [IO.File]::WriteAllText($Path,$Value)
}
function Check([bool]$Condition, [string]$Message) { if (!$Condition) { throw $Message } }
function Has([string]$Text, [string]$Part) { Check ($Text.Contains($Part)) "Expected '$Part' in: $Text" }
function Lacks([string]$Text, [string]$Part) { Check (!$Text.Contains($Part)) "Unexpected '$Part' in: $Text" }
function Snapshot([string]$Folder) {
  Get-ChildItem -LiteralPath $Folder -Recurse -File -Force | Sort-Object FullName | ForEach-Object { "$($_.FullName.Substring($Folder.Length)) $((Get-FileHash -LiteralPath $_.FullName).Hash)" }
}
function Release([string]$Root) { ([IO.File]::ReadAllText("$Root\.hd-control\active.json") | ConvertFrom-Json).release }
function Native([string]$Root) { ([IO.File]::ReadAllText("$Root\.hd-control\active.json") | ConvertFrom-Json).native }

# A PC of its own for each case: AppData, desktop, a folder Setup looks in, and the extracted ZIP in a Chinese folder.
function New-Pc([string]$Name) {
  $base = Join-Path $Scratch "pc\$Name"
  $pc = @{ base=$base; local="$base\Local AppData"; desktop="$base\One Drive\$desk"; places="$base\Downloads"; media="$base\$game ZIP\new"; old="$base\$game ZIP\old"; browser="$base\browser.txt" }
  foreach ($folder in $pc.local,$pc.desktop,$pc.places) { [void][IO.Directory]::CreateDirectory($folder) }
  Copy-Item -LiteralPath "$Scratch\media-new" -Destination $pc.media -Recurse
  $pc.root = "$($pc.local)\LOD HD Player Chinese"
  $pc.link = "$($pc.desktop)\$linkName HD " + (-join [char[]](0x4E2D,0x6587,0x7248)) + '.lnk'
  $script:case = $pc
  return $pc
}
function Add-Support([string]$Kind = 'good') { Copy-Item -LiteralPath "$Scratch\support\$Kind" -Destination "$($script:case.places)\Severed Chains $game" -Recurse; "$($script:case.places)\Severed Chains $game" }
function Add-Discs([string]$Kind = 'one folder') { Copy-Item -LiteralPath "$Scratch\discs\$Kind" -Destination "$($script:case.places)\CD $game" -Recurse; "$($script:case.places)\CD $game" }

function Start-Command([string]$Program, [string[]]$Arguments, [hashtable]$Environment) {
  $pc = $script:case
  $start = [Diagnostics.ProcessStartInfo]::new($env:ComSpec)
  $quoted = ($Arguments | ForEach-Object { '"' + $_ + '"' }) -join ' '
  # The answers contain Chinese paths. A real window takes them in any code page; a redirected one needs UTF-8.
  $start.Arguments = '/d /s /c "chcp 65001 >nul & "' + $Program + '" ' + $quoted + '"'
  $start.UseShellExecute = $false
  $start.CreateNoWindow = $true
  $start.RedirectStandardInput = $start.RedirectStandardOutput = $start.RedirectStandardError = $true
  $start.StandardOutputEncoding = $start.StandardErrorEncoding = [Text.Encoding]::UTF8
  $values = @{ LOCALAPPDATA=$pc.local; LOD_HD_TEST_PLACES=$pc.places; LOD_HD_TEST_DESKTOP=$pc.desktop; LOD_HD_TEST_BROWSER=$pc.browser; LOD_HD_LANGUAGE='zh-CN'; JAVA_HOME=$JavaHome; USERPROFILE=$pc.base; TEMP="$Scratch\temp"; TMP="$Scratch\temp" }
  foreach ($key in $Environment.Keys) { $values[$key] = $Environment[$key] }
  foreach ($key in $values.Keys) { $start.EnvironmentVariables[$key] = $values[$key] }
  return [Diagnostics.Process]::Start($start)
}

function Run([string]$Program, [string[]]$Arguments = @(), [string[]]$Answers = @(), [int]$Code = 0, [hashtable]$Environment = @{}) {
  $child = Start-Command $Program $Arguments $Environment
  try {
    $out = $child.StandardOutput.ReadToEndAsync()
    $err = $child.StandardError.ReadToEndAsync()
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes(($Answers | ForEach-Object { "$_`r`n" }) -join '')
    $child.StandardInput.BaseStream.Write($bytes,0,$bytes.Length)
    $child.StandardInput.BaseStream.Flush()
    $child.StandardInput.Close()
    if (!$child.WaitForExit(120000)) { & taskkill.exe /t /f /pid $child.Id | Out-Null; throw "Timed out: $Program" }
    $text = $out.Result + $err.Result
    Check ($child.ExitCode -eq $Code) "Exit $($child.ExitCode), expected $Code. $text"
    return $text
  } finally { $child.Dispose() }
}
function Setup([string[]]$Answers = @(), [int]$Code = 0, [hashtable]$Environment = @{}, [string[]]$Arguments = @()) {
  Run "$($script:case.media)\Setup.cmd" $Arguments $Answers $Code $Environment
}
# The Setup of another release, with every folder on its command line.
function Setup-Old([string]$Root, [int]$Code = 0, [hashtable]$Environment = @{}, [string]$Release = '0.0.4') {
  $pc = $script:case
  $media = "$($pc.old) $Release"
  if (!(Test-Path -LiteralPath $media)) { Copy-Item -LiteralPath "$Scratch\media-$Release" -Destination $media -Recurse }
  Run "$media\Setup.cmd" @('-InstallRoot',$Root,'-LocalSupport',"$Scratch\support\good",'-JavaHome',$JavaHome,'-DiscFolder',"$Scratch\discs\one folder") @() $Code $Environment
}
function Last-Log { [IO.File]::ReadAllText((Get-ChildItem -LiteralPath "$($script:case.local)\LOD HD Player Chinese Setup\logs" -File | Sort-Object LastWriteTime,Name | Select-Object -Last 1).FullName) }

function Case([string]$Name, [scriptblock]$Body) {
  if ($Only -and $Name -notmatch $Only) { return }
  try { & $Body; $script:passed++; Write-Host "PASS $Name" }
  catch { $script:failed += $Name; Write-Host "FAIL $Name :: $($_.Exception.Message)`n$($_.ScriptStackTrace)" }
}

Case 'First install: everything is found and Enter is enough' {
  $pc = New-Pc 'first'; $support = Add-Support; $discs = Add-Discs
  $text = Setup @('','','')
  Check ((Release $pc.root) -ceq 'sc-hd-player-chinese-v0.1.9-beta') 'Not installed'
  Check ((Native $pc.root) -ceq "$($pc.root) Retail Data\files") 'Wrong data folder'
  foreach ($part in $support,$discs,$JavaHome,$pc.root,'Finished!','double-click Play HD') { Has $text $part }
  foreach ($part in 'Assembler','Preparing the runtime','Fresh retail','SCUS','NTSC') { Lacks $text $part }
  Check (Test-Path -LiteralPath $pc.link) 'No shortcut on the moved desktop'
  $log = Last-Log
  foreach ($part in 'Assembler:42','WARN',(-join [char[]](0x4E2D,0x6587)),'%USERPROFILE%') { Has $log $part }
  foreach ($part in 'SECRETUSER','123456789012345678','discord','global_name',$pc.base,[string][char]27) { Lacks $log $part }
}

Case 'Everything is entered by hand, with wrong answers first' {
  $pc = New-Pc 'typed'
  $sc = "$($pc.base)\my files\SC $game"; $cd = "$($pc.base)\my files\CD $game"; $java = "$($pc.base)\my files\Java $game"
  foreach ($kind in 'good','wrong','missing') { Copy-Item -LiteralPath "$Scratch\support\$kind" -Destination "$sc\$kind" -Recurse }
  foreach ($kind in 'subfolders','twice','american','iso','converted','three') { Copy-Item -LiteralPath "$Scratch\discs\$kind" -Destination "$cd\$kind" -Recurse }
  Put "$java\jdk\release" "JAVA_VERSION=`"25.0.1`"`nOS_ARCH=`"amd64`"`n"; Put "$java\jdk\bin\java.exe" 'fixture'
  Put "$java\old\release" "JAVA_VERSION=`"21.0.1`"`nOS_ARCH=`"amd64`"`n"; Put "$java\old\bin\java.exe" 'fixture'
  $free = @('QRSTUVWYZ'.ToCharArray() | Where-Object { ![IO.Directory]::Exists("$($_):\") })[0]
  $games = "$($pc.base)\D $game"; Put "$games\another game.txt" 'x'
  $text = Setup @('relative','\\server\share',"$($free):\Games","$games\another game.txt",$games,
    "$($free):\SC","$sc\nowhere","$games\another game.txt","$sc\wrong","$sc\missing",'D',"`"$sc\good\gfx`"",
    "$java\old",$java,
    "$cd\three","$cd\twice","$cd\american","$cd\iso","$cd\converted","$cd\subfolders",'Q') 2 @{ JAVA_HOME='' }
  $root = "$games\LOD HD Player Chinese"
  foreach ($part in "Drive $($free):\ can't be used","doesn't exist: $($free):\SC",'full folder path',"This is a file, not a folder. Enter a folder: $games\another game.txt","doesn't exist","isn't the one from version 3.0.0","is missing: $sc\missing\gfx\intro.mp4",'download page is open',"This isn't Java 25",
    'Missing here: disc 4 (SCPS10122)','two copies of disc 1','disc ID SCUS94491','needs BIN files','wrong format',$root,"$sc\good","$java\jdk","$cd\subfolders",'Nothing was changed') { Has $text $part }
  Check ([regex]::Matches($text,'This is a file, not a folder').Count -eq 2) 'A file entered as the Severed Chains folder was not explained'
  Has ([IO.File]::ReadAllText($pc.browser)) 'Severed-Chains/releases/tag/release-3.0.0'
  Check (!(Test-Path -LiteralPath $root)) 'Cancelling left an install folder'
  Check (@(Get-ChildItem -LiteralPath $pc.local).Count -eq 1) 'Cancelling left files in AppData'
}

Case 'Severed Chains files that are links or only in the cloud are never opened' {
  $pc = New-Pc 'cloud'; $null = Add-Discs
  # The file is marked as not on this PC, and locked: opening it would fail.
  $cloud = Add-Support
  [IO.File]::SetAttributes("$cloud\gfx\intro.mp4",'Offline')
  $linked = "$($pc.places)\linked"; Copy-Item -LiteralPath "$Scratch\support\good" -Destination $linked -Recurse
  Move-Item -LiteralPath "$linked\gfx" -Destination "$($pc.base)\real gfx"
  $null = New-Item -ItemType Junction -Path "$linked\gfx" -Value "$($pc.base)\real gfx"
  $held = [IO.File]::Open("$cloud\gfx\intro.mp4",'Open','Read','None')
  try {
    $text = Setup @('',$cloud,"$cloud\gfx",$linked,'Q') 2
    Has $text "Severed Chains 3.0.0 wasn't found"
    Check ([regex]::Matches($text,'only in the cloud').Count -eq 3) "Not refused three times: $text"
    Has $text "$cloud\gfx\intro.mp4"; Has $text "$linked\gfx\intro.mp4"
    foreach ($folder in $cloud,$linked) {
      Has (Setup @() 2 @{} @('-InstallRoot',$pc.root,'-LocalSupport',$folder,'-JavaHome',$JavaHome,'-DiscFolder',"$Scratch\discs\one folder")) 'only in the cloud'
    }
    Check (!(Test-Path -LiteralPath $pc.root)) 'A refused folder left an install folder'
    # A usable folder elsewhere is still accepted in the same Setup.
    $null = Setup @('',$cloud,"$Scratch\support\good",'','N')
  } finally { $held.Dispose() }
  Check ((Release $pc.root) -match 'v0\.1\.9') 'Not installed'
}

Case 'Custom folder is remembered, and Play, Verify and Uninstall find it' {
  $pc = New-Pc 'custom'; $null = Add-Support; $null = Add-Discs 'subfolders'
  $root = "$($pc.base)\D drive\$game folder"
  $null = Setup @($root,'','N')
  Check ((Release $root) -match 'v0\.1\.9') 'Not installed in the chosen folder'
  Check (!(Test-Path -LiteralPath $pc.root)) 'Also installed in the default folder'
  Check (!(Test-Path -LiteralPath $pc.link)) 'Shortcut made after N'
  Has (Run "$($pc.media)\Repair or Verify.cmd") 'No problems found'
  Has (Run "$root\Repair or Verify.cmd") 'No problems found'
  Put "$root\state\saves\slot\a.dsav" 'my progress'
  $text = Setup @('','')
  Has $text "Found your Chinese version (0.1.9): $root"
  Has (Run "$root\Uninstall.cmd") 'Uninstalled'
  Check ([IO.File]::ReadAllText("$root\state\saves\slot\a.dsav") -ceq 'my progress') 'Save lost'
  # Install again: the old folder and the unpacked data are offered, and no discs are needed.
  Remove-Item -LiteralPath "$($pc.places)\CD $game" -Recurse
  $text = Setup @('','')
  Has $text 'Found a folder you uninstalled from earlier'
  Has $text "Game data unpacked earlier: $root Retail Data\files"
  Check ([IO.File]::ReadAllText("$root\state\saves\slot\a.dsav") -ceq 'my progress') 'Save lost'
}

foreach ($from in '0.0.4','0.0.5') { Case "Update from $from in the default folder keeps saves and asks for nothing else" {
  $pc = New-Pc "update $from"
  $null = Setup-Old $pc.root 0 @{} $from
  Put "$($pc.root)\state\saves\slot\a.dsav" 'my progress'
  $before = @(Snapshot "$($pc.root)\state\saves"); $data = @(Snapshot "$($pc.root) Retail Data")
  $text = Setup @('','N')
  Has $text "Found your Chinese version ($from): $($pc.root)"
  Has $text 'updated and your saves were kept'
  Check ((Release $pc.root) -ceq 'sc-hd-player-chinese-v0.1.9-beta') 'Not updated'
  Check (!(Compare-Object $before @(Snapshot "$($pc.root)\state\saves"))) 'Saves changed'
  Check (!(Compare-Object $data @(Snapshot "$($pc.root) Retail Data"))) 'Game data changed'
  $null = Run "$($pc.root)\Repair or Verify.cmd"
  $null = Run "$($pc.root)\Play HD.cmd"
  # Going back is refused and changes nothing.
  $null = Setup-Old $pc.root 2 @{} $from
  Check ((Release $pc.root) -ceq 'sc-hd-player-chinese-v0.1.9-beta') 'An older Setup replaced the new version'
} }

Case 'Update from 0.0.4 in a custom folder: found nearby, or asked about' {
  $pc = New-Pc 'update-custom'
  $near = "$($pc.places)\$game\LOD Chinese"; $null = Setup-Old $near
  $text = Setup @('','N')
  Has $text "Found your Chinese version (0.0.4): $near"
  Check ((Release $near) -match 'v0\.1\.9') 'Not updated'
  $pc = New-Pc 'update-asked'
  $far = "$($pc.base)\D drive\a\b\$game"; $null = Setup-Old $far
  $text = Setup @($far,'N')
  Has $text 'enter its folder'
  Check ((Release $far) -match 'v0\.1\.9') 'Not updated'
  Check (!(Test-Path -LiteralPath $pc.root)) 'A second copy was installed'
  # Entering the folder above it works too.
  $pc = New-Pc 'update-parent'
  $null = Setup-Old "$($pc.base)\D drive\LOD HD Player Chinese"
  $null = Setup @("$($pc.base)\D drive",'N')
  Check ((Release "$($pc.base)\D drive\LOD HD Player Chinese") -match 'v0\.1\.9') 'Not updated'
}

Case 'Two installs are listed and one is chosen' {
  $pc = New-Pc 'two'
  $null = Setup-Old $pc.root; $other = "$($pc.places)\other"; $null = Setup-Old $other
  $text = Setup @('2','N')
  Has $text 'Found several'
  Check ((Release $other) -match 'v0\.1\.9' -and (Release $pc.root) -match 'v0\.0\.4') 'Wrong one updated'
}

Case 'An unfinished 0.0.4 install is set aside and its saves are offered' {
  $pc = New-Pc 'unfinished-old'; $null = Add-Support; $null = Add-Discs
  $null = Setup-Old $pc.root 2 @{ LODTEST_FAIL='1' }
  Put "$($pc.root)\state\saves\slot\a.dsav" 'my progress'
  $before = @(Snapshot $pc.root)
  $text = Setup @('','','Y','N')
  Has $text 'Copy the saves from the old folder?'
  $aside = @(Get-ChildItem -LiteralPath $pc.local -Directory | Where-Object Name -Match 'unfinished setup')
  Check ($aside.Count -eq 1 -and !(Compare-Object $before @(Snapshot $aside[0].FullName))) 'The old folder was not kept as it was'
  Has $text $aside[0].FullName
  Check ((Release $pc.root) -match 'v0\.1\.9') 'Not installed'
  Check ([IO.File]::ReadAllText("$($pc.root)\state\saves\slot\a.dsav") -ceq 'my progress') 'Save not copied'
}

Case 'Window closed while unpacking, then Setup again' {
  $pc = New-Pc 'interrupted'; $null = Add-Support; $null = Add-Discs
  $root = "$($pc.base)\D drive\$game"
  $child = Start-Command "$($pc.media)\Setup.cmd" @() @{ LODTEST_SLEEP='60000'; LODTEST_PID="$($pc.base)\pid.txt" }
  try {
    $null = $child.StandardOutput.ReadToEndAsync()
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes("$root`r`n`r`n")
    $child.StandardInput.BaseStream.Write($bytes,0,$bytes.Length); $child.StandardInput.BaseStream.Flush()
    for ($i = 0; $i -lt 120 -and !(Test-Path -LiteralPath "$($pc.base)\pid.txt"); $i++) { Start-Sleep -Milliseconds 500 }
    Check (Test-Path -LiteralPath "$($pc.base)\pid.txt") 'Unpacking never started'
    & taskkill.exe /t /f /pid $child.Id | Out-Null
  } finally { $child.Dispose() }
  $text = Setup @('','','N')
  Has $text "Found an unfinished install: $root"
  Has $text 'files needed are already installed'
  Check ((Release $root) -match 'v0\.1\.9') 'Not finished'
  Check (@(Get-ChildItem -LiteralPath "$($pc.base)\D drive" -Directory | Where-Object Name -Match 'unfinished setup').Count -eq 0) 'A same-version folder was set aside'
}

Case 'Unpacked files that fail the final check are explained' {
  $pc = New-Pc 'baddiscs'; $null = Add-Support; $null = Add-Discs
  # Good discs can fail once too, so the advice is to try again before suspecting them. The last part is Chinese for "second time".
  foreach ($fail in '1','2') {
    $text = Setup @('','') 2 @{ LODTEST_FAIL=$fail }
    foreach ($part in "unpacking didn't finish",'run Setup again first','If it fails a second time, the discs may differ','.hd-extraction-','Log file: ',
      -join [char[]](0x7B2C,0x4E8C,0x6B21)) { Has $text $part }
    Lacks $text 'ScriptStackTrace'
  }
  $null = Setup @('','','N')
  Check ((Release $pc.root) -match 'v0\.1\.9') 'Could not retry'
}

Case 'Folders of other programs and of the normal Player are refused' {
  $pc = New-Pc 'refused'; $null = Add-Support; $null = Add-Discs
  $normal = "$($pc.base)\normal"; Put "$normal\.hd-control\identity" 'sc-hd-player-v0.1.8-beta'
  $gone = "$($pc.base)\gone"; Put "$gone\.hd-control\identity" 'sc-hd-player-uninstalled-v1'
  $full = "$($pc.base)\full"; Put "$full\LOD HD Player Chinese\mine.txt" 'x'
  $before = @(Snapshot $normal) + @(Snapshot $gone) + @(Snapshot $full)
  $text = Setup @($normal,$gone,$full,$pc.media,"$($pc.media)\inside",'Q') 2
  foreach ($part in 'belongs to the normal LOD HD Player','contains other files',"can't be installed into the folder you extracted") { Has $text $part }
  Check (!(Compare-Object $before (@(Snapshot $normal) + @(Snapshot $gone) + @(Snapshot $full)))) 'A refused folder changed'
  $text = Setup @() 2 @{} @('-InstallRoot',$normal,'-LocalSupport',"$Scratch\support\good",'-JavaHome',$JavaHome,'-DiscFolder',"$Scratch\discs\one folder")
  Has $text 'belongs to the normal LOD HD Player'
}

Case 'The normal Player with the same version number is a different program, in both directions' {
  $pc = New-Pc 'english'; $null = Add-Support; $null = Add-Discs
  # A real normal 0.1.9 in one of the places Setup looks in. Only its game data is a stand-in.
  $english = "$($pc.places)\LOD HD Player"
  Put "$($pc.base)\us\files\version" '5'
  Copy-Item -LiteralPath "$Scratch\media-english" -Destination "$($pc.old) english" -Recurse
  $folders = @('-LocalSupport',"$Scratch\support\good",'-JavaHome',$JavaHome,'-RetailFiles',"$($pc.base)\us\files")
  $null = Run "$($pc.old) english\Setup.cmd" (@('-InstallRoot',$english) + $folders) @('')
  Check ((Release $english) -ceq 'sc-hd-player-v0.1.9-beta') 'The normal Player was not installed'
  Put "$english\state\saves\slot\a.dsav" 'english progress'
  $before = @(Snapshot $english)
  # Setup doesn't offer it, refuses it when entered, and installs beside it.
  $text = Setup @($english,'','','N')
  Has $text 'Where should it be installed?'
  Has $text 'belongs to the normal LOD HD Player'
  Lacks $text "Found your Chinese version (0.1.9): $english"
  Check ((Release $pc.root) -ceq 'sc-hd-player-chinese-v0.1.9-beta') 'Not installed beside the normal Player'
  Check (!(Compare-Object $before @(Snapshot $english))) 'The normal Player changed'
  # The normal Setup refuses our folder, installed and uninstalled.
  foreach ($step in 'installed','uninstalled') {
    if ($step -eq 'uninstalled') { $null = Run "$($pc.root)\Uninstall.cmd" }
    $before = @(Snapshot $pc.root)
    $null = Run "$($pc.old) english\Setup.cmd" (@('-InstallRoot',$pc.root) + $folders) @('') 2
    Check (!(Compare-Object $before @(Snapshot $pc.root))) "The normal Setup changed our $step folder"
  }
}

Case 'Wrong files on the command line are refused, never replaced by a question' {
  $pc = New-Pc 'flags'
  $good = @('-InstallRoot',$pc.root,'-LocalSupport',"$Scratch\support\good",'-JavaHome',$JavaHome)
  Has (Setup @() 2 @{} (@('-InstallRoot',$pc.root,'-LocalSupport',"$Scratch\support\wrong",'-JavaHome',$JavaHome,'-DiscFolder',"$Scratch\discs\one folder"))) "isn't the one from version 3.0.0"
  Has (Setup @() 2 @{} ($good + @('-DiscFolder',"$Scratch\discs\american"))) 'disc ID SCUS94491'
  Put "$($pc.base)\us\files\version" '5'
  Has (Setup @() 2 @{} ($good + @('-RetailFiles',"$($pc.base)\us\files"))) "isn't a files folder unpacked from the Chinese discs"
  Check (!(Test-Path -LiteralPath $pc.root)) 'Something was installed'
}

Case 'Damaged download' {
  $pc = New-Pc 'damaged-zip'; $null = Add-Support; $null = Add-Discs
  [IO.File]::Delete((Get-ChildItem -LiteralPath "$($pc.media)\objects" -Recurse -File | Select-Object -First 1).FullName)
  Has (Setup @('') 2) 'Download the ZIP again'
  Check (!(Test-Path -LiteralPath $pc.root)) 'Something was installed'
  $alone = "$($pc.base)\Temp"; [void][IO.Directory]::CreateDirectory($alone)
  Copy-Item -LiteralPath "$($pc.media)\Setup.cmd" -Destination $alone
  Has (Run "$alone\Setup.cmd" @() @('') 1) 'Extract the whole ZIP to a folder first'
}

Case 'Playing: short messages, clean log, and clear endings' {
  $pc = New-Pc 'play'; $null = Add-Support; $null = Add-Discs; $null = Setup @('','','N')
  $play = "$($pc.root)\Play HD.cmd"
  $text = Run $play
  Has $text 'The game will open shortly'; Has $text 'Keep this window open while you play'
  Check (($text -split "`n" | Where-Object { $_.Trim() }).Count -eq 4) "Too much text while playing: $text"
  $log = Last-Log; Has $log 'chinese'; Lacks $log 'SECRETUSER'
  $null = Run "$($pc.root)\Play Native.cmd"
  $text = Run $play @() @() 2 @{ LODTEST_GAME='fail' }
  Has $text "couldn't start"; Has $text 'Log file: '; Lacks $text 'Java exited'
  $text = Run $play @() @() 2 @{ LODTEST_GAME='crash' }
  Has $text 'stopped unexpectedly'
  $text = Run $play @() @() 2 @{ LODTEST_GAME='damaged' }
  Has $text "delete the folder below, then run Setup from the ZIP: $($pc.root) Retail Data"
  [IO.File]::WriteAllText("$($pc.root)\runtime\lib\fixture.jar",'changed')
  Has (Run $play @() @() 2) 'Run Setup from the ZIP again to repair it'
  # Setup never overwrites a changed file. It says which one to move.
  Has (Setup @('') 2) "$($pc.root)\runtime\lib\fixture.jar"
  [IO.File]::Delete("$($pc.root)\runtime\lib\fixture.jar")
  $null = Setup @('')
  $null = Run $play
}

Case 'The log hides the user folder in every form, also for a Chinese account name' {
  $name = -join [char[]](0x5F20,0x4E09,0x4E30,0x7684,0x7535,0x8111) + ' home'
  $pc = New-Pc $name; $null = Add-Support; $null = Add-Discs
  $temp = "$($pc.base)\Temp"; [void][IO.Directory]::CreateDirectory($temp)
  $short = Split-Path (New-Object -ComObject Scripting.FileSystemObject).GetFolder($pc.base).ShortPath -Leaf
  Check ($short -ne $name -and $short -match '^[\x20-\x7e]+$') 'This drive has no short names, so this case cannot run here'
  $null = Setup @('','','N') 0 @{ TEMP=$temp; TMP=$temp }
  $text = Run "$($pc.root)\Play HD.cmd" @() @() 2 @{ TEMP=$temp; TMP=$temp; LODTEST_GAME='fail' }
  Has $text 'can show your folder names'
  $log = Last-Log
  foreach ($part in 'raw %USERPROFILE%','slashes %USERPROFILE%','"path":"%USERPROFILE%\\x"','spaces file:///%USERPROFILE%','encoded file:///%USERPROFILE%','lower file:///%USERPROFILE%','temp %USERPROFILE%') { Has $log $part }
  $first = $name.Substring(0,2)
  foreach ($file in Get-ChildItem -LiteralPath "$($pc.local)\LOD HD Player Chinese Setup\logs" -File) {
    $log = [IO.File]::ReadAllText($file.FullName).ToLowerInvariant()
    foreach ($part in $first,[Uri]::EscapeDataString($first).ToLowerInvariant(),$short.ToLowerInvariant(),'secretuser') { Lacks $log $part }
  }
}

Case 'A flood on both outputs of the game loses no lines and does not block it' {
  $pc = New-Pc 'flood'; $null = Add-Support; $null = Add-Discs; $null = Setup @('','','N')
  $clock = [Diagnostics.Stopwatch]::StartNew()
  $null = Run "$($pc.root)\Play HD.cmd" @() @() 2 @{ LODTEST_GAME='flood' }
  $log = Last-Log
  Has $log 'exited 7'
  $total = [int][regex]::Match($log,'(?m)^out total (\d+)').Groups[1].Value
  foreach ($kind in @('out',$total),@('err',20000)) {
    $numbers = @([regex]::Matches($log,"(?m)^$($kind[0]) (\d+)") | ForEach-Object { [int]$_.Groups[1].Value })
    Check ($numbers.Count -eq $kind[1] -and $numbers[0] -eq 0 -and $numbers[-1] -eq $kind[1] - 1) "Lost lines of $($kind[0]): $($numbers.Count) of $($kind[1])"
  }
  Write-Host "  $total + 20,000 lines: $([int]$clock.Elapsed.TotalSeconds) s"
}

Case 'Deleted game data: the update explains it, and Uninstall then Setup recovers' {
  $pc = New-Pc 'recover'; $null = Add-Support; $null = Add-Discs; $null = Setup-Old $pc.root
  Put "$($pc.root)\state\saves\slot\a.dsav" 'my progress'
  Remove-Item -LiteralPath "$($pc.root) Retail Data" -Recurse
  $text = Setup @('','Q') 2
  Has $text 'If you deleted it: enter Q, run Uninstall in'
  Check ((Release $pc.root) -match 'v0\.0\.4') 'Changed after Q'
  $null = Run "$($pc.root)\Uninstall.cmd"
  $null = Setup @('','','N')
  Check ((Release $pc.root) -match 'v0\.1\.9') 'Not recovered'
  Check ([IO.File]::ReadAllText("$($pc.root)\state\saves\slot\a.dsav") -ceq 'my progress') 'Save lost'
}

Case 'Commands without a finished install, and the installed Setup.cmd' {
  $pc = New-Pc 'early'; $null = Add-Support; $null = Add-Discs
  Has (Run "$($pc.media)\Play HD.cmd" @() @() 2) "isn't installed yet"
  $null = Setup @('','','N')
  Has (Run "$($pc.root)\Setup.cmd" @() @() 2) 'Run Setup from the ZIP you downloaded'
  [IO.File]::Delete("$($pc.root)\.hd-control\active.json")
  # Setup may still be working. The player gets the message without PowerShell's own error.
  foreach ($command in 'Play HD','Uninstall') {
    $text = Run "$($pc.root)\$command.cmd" @() @('') $(if ($command -eq 'Uninstall') { 2 } else { 1 })
    Has $text 'This install is incomplete'
    Lacks $text 'ReadAllText'
  }
}

Case 'Shortcut: only our own is kept, replaced or removed' {
  $pc = New-Pc 'shortcut'; $null = Add-Support; $null = Add-Discs
  [IO.File]::WriteAllText($pc.link,'not ours')
  $text = Setup @('','')
  Has $text 'already has another shortcut'
  Check ([IO.File]::ReadAllText($pc.link) -ceq 'not ours') 'Another shortcut was replaced'
  $null = Run "$($pc.root)\Uninstall.cmd"
  Check ([IO.File]::ReadAllText($pc.link) -ceq 'not ours') 'Uninstall removed another shortcut'
  [IO.File]::Delete($pc.link)
  $null = Setup @('','','')
  Check (Test-Path -LiteralPath $pc.link) 'No shortcut'
  $first = (Get-FileHash -LiteralPath $pc.link).Hash
  Lacks (Setup @('')) 'Put a shortcut'
  Check ((Get-FileHash -LiteralPath $pc.link).Hash -ceq $first) 'Our shortcut was written again'
  $null = Run "$($pc.root)\Uninstall.cmd"
  Check (!(Test-Path -LiteralPath $pc.link)) 'Uninstall kept our shortcut'
}

Case 'Traditional Chinese: from Windows, from the setting, and with T' {
  $pc = New-Pc 'traditional'; $null = Add-Support; $null = Add-Discs
  $simplified = -join [char[]](0x6587,0x4EF6,0x5939); $traditional = -join [char[]](0x8CC7,0x6599,0x593E)
  $tw = $pc.link.Replace($linkName,$linkNameTw)
  $text = Setup @('','','') 0 @{ LOD_HD_LANGUAGE='zh-TW' }
  Has $text $traditional; Has $text 'Finished!'
  # The only Simplified line is the one that says how to switch.
  Check (@($text -split "`n" | Where-Object { $_.Contains([string][char]0x952E) }).Count -eq 1) 'Simplified text in the Traditional Setup'
  Check ((Test-Path -LiteralPath $tw) -and !(Test-Path -LiteralPath $pc.link)) 'Wrong shortcut name'
  # The shortcut is found under its other name too: no second one is offered, and Uninstall removes it.
  $text = Setup @('')
  Has $text $simplified; Lacks $text 'Put a shortcut'
  $null = Run "$($pc.root)\Uninstall.cmd"
  Check (!(Test-Path -LiteralPath $tw)) 'Uninstall kept our shortcut'

  $pc = New-Pc 'switch'; $null = Add-Support; $null = Add-Discs
  $text = Setup @('T','t','T','','','N') 0 @{ LOD_HD_LANGUAGE='' }
  Has $text $traditional; Has $text 'Finished!'
  # Every command remembers the choice. An odd number of switches from an English Windows gives Traditional.
  $text = Run "$($pc.root)\Repair or Verify.cmd" @() @() 0 @{ LOD_HD_LANGUAGE='' }
  Has $text (-join [char[]](0x6AA2,0x67E5,0x5B8C,0x6210))
  . "$(Split-Path $PSScriptRoot)\chinese\Player-Text.ps1"
  foreach ($name in 'zh-TW','zh-HK','zh-MO','zh-Hant','zh-Hant-TW','zh-CHT','tw') { Check ((ConvertTo-PlayerLanguage $name) -ceq 'tw') "Not Traditional: $name" }
  foreach ($name in 'zh-CN','zh-SG','zh-Hans','zh-Hans-HK','en-US','ja-JP','zh','') { Check ((ConvertTo-PlayerLanguage $name) -ceq 'zh') "Not Simplified: $name" }
}

Case 'Setup while the game runs changes nothing' {
  $pc = New-Pc 'running'; $null = Setup-Old $pc.root
  Put "$($pc.root)\state\.launch\session.lock" ''
  $held = [IO.File]::Open("$($pc.root)\state\.launch\session.lock",'Open','ReadWrite','None')
  try { Has (Setup @('') 2) 'still open' } finally { $held.Dispose() }
  Check ((Release $pc.root) -match 'v0\.0\.4') 'Updated while running'
}

Case 'Thousands of log lines do not slow unpacking down' {
  $pc = New-Pc 'speed'; $null = Add-Support; $null = Add-Discs
  $clock = [Diagnostics.Stopwatch]::StartNew()
  $null = Setup @('','','N') 0 @{ LODTEST_LINES='45000' }
  Has (Last-Log) 'line 44999'
  Write-Host "  45,000 lines: $([int]$clock.Elapsed.TotalSeconds) s"
  Check ($clock.Elapsed.TotalSeconds -lt 60) "Took $($clock.Elapsed)"
}

Case 'The minutes line is written in a way that does not depend on the code page' {
  # A redirected window has no such line, so its code is run here with a stand-in for Write-Host.
  $code = [IO.File]::ReadAllText("$Scratch\media-new\Release-Manager.ps1",[Text.Encoding]::UTF8)
  $body = [regex]::Match($code,'(?ms)^function Show-PlayerMinutes.*?^}').Value
  Lacks ($body -replace '(?m)^\s*#.*$','') '[Console]::Write('
  Has $body 'Microsoft.PowerShell.Utility\Write-Host'
}

Case 'Every known message still exists in the shared code' {
  $texts = [IO.File]::ReadAllText("$(Split-Path $PSScriptRoot)\chinese\player-text.json",[Text.Encoding]::UTF8) | ConvertFrom-Json
  $strings = [Collections.Generic.List[string]]::new()
  foreach ($file in "$Scratch\media-new\Release-Manager.ps1","$(Split-Path $PSScriptRoot)\Launch-HDRelease.ps1","$(Split-Path $PSScriptRoot)\Scenery-Configuration.ps1") {
    $ast = [Management.Automation.Language.Parser]::ParseFile($file,[ref]$null,[ref]$null)
    foreach ($node in $ast.FindAll({ param($n) $n -is [Management.Automation.Language.StringConstantExpressionAst] -or $n -is [Management.Automation.Language.ExpandableStringExpressionAst] },$true)) {
      if ($node.Value.Length -lt 3000) { $strings.Add($node.Value) }
    }
  }
  $source = "$(Split-Path (Split-Path (Split-Path $PSScriptRoot)))\src\main\java\legend\game"
  foreach ($java in "$source\release\ChineseNativeData.java","$source\release\ReleaseFiles.java","$source\unpacker\ChineseDiscs.java","$source\unpacker\Unpacker.java") {
    foreach ($match in [regex]::Matches([IO.File]::ReadAllText($java),'"((?:[^"\\]|\\.)+)"')) { $strings.Add($match.Groups[1].Value) }
  }
  $stale = @(foreach ($entry in $texts.messages) {
    # Windows itself writes the first two, and the others are put together from parts.
    if ($entry.when -match 'being used by another process|^\^Cannot find (path|drive)|^\^Path is missing|^\^  \(\[A-Z\]|^\^\((The extracted files|Only )') { continue }
    if (!($strings | Where-Object { $_ -match $entry.when } | Select-Object -First 1)) { $entry.when }
  })
  Check (!$stale.Count) "No longer in the code: $($stale -join ' | ')"
  foreach ($entry in $texts.messages) {
    if (!$entry.key) {
      Check ([bool]$entry.zh -and [bool]$entry.tw) "Missing Chinese text: $($entry.when)"
      foreach ($number in 0..9) { Check ($entry.zh.Contains("{$number}") -eq $entry.tw.Contains("{$number}")) "Different values: $($entry.when)" }
    }
    if ($entry.key) { Check ([bool]$texts.text.($entry.key) -and !$texts.text.($entry.key).zh.Contains('{')) "Unusable text: $($entry.key)" }
  }
  foreach ($name in $texts.text.PSObject.Properties.Name) {
    $entry = $texts.text.$name
    Check ([bool]$entry.zh -and [bool]$entry.tw) "Missing Chinese text: $name"
    foreach ($number in 0..2) { Check ($entry.zh.Contains("{$number}") -eq $entry.tw.Contains("{$number}")) "Different values in $name" }
    Check (($entry.zh + $entry.en) -notmatch '\.cmd') "Players don't see .cmd: $name"
    foreach ($number in 0..2) { if ($entry.en) { Check ($entry.zh.Contains("{$number}") -eq $entry.en.Contains("{$number}") -or $name -eq 'bgConsent') "Different values in $name" } }
  }
}

$summary = "CHINESE_SETUP=$script:passed passed, $($script:failed.Count) failed"
if ($script:failed.Count) { $summary += " (failed: $($script:failed -join '; '))" }
Write-Host $summary
if ($script:failed.Count) { exit 1 }
