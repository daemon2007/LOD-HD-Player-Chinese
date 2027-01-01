#requires -Version 5.1
# The HD Backgrounds windows of the Chinese build, with made-up scan results: texts in both scripts, the help panel in two languages, the
# questions, errors, the thank-you card, the plain window, the start tip, and a mod left out by chinese/mods.json.
# Windows PowerShell 5.1 with -STA. Needs no Java and no 4K pack, and shows no window. With -Pictures it also draws the windows as PNG files.
[CmdletBinding(PositionalBinding=$false)]
param([Parameter(Mandatory)][string]$Python,[Parameter(Mandatory)][string]$Scratch,[switch]$Pictures)
$ErrorActionPreference = 'Stop'
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
  $more = if ($Pictures) { @('-Pictures') } else { @() }
  & powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File $MyInvocation.MyCommand.Path -Python $Python -Scratch $Scratch @more
  exit $LASTEXITCODE
}
. (Join-Path $PSScriptRoot 'Test-Folder.ps1')
Assert-TestFolder $Scratch
if (Test-Path -LiteralPath $Scratch) { throw 'Choose an unused test directory.' }
$script:count = 0
function Check($Value,[string]$Name) { if (!$Value) { throw "Failed: $Name" }; $script:count++; Write-Output "PASS $Name" }
$chinese = '[\u4e00-\u9fff]'
$full = Join-Path $Scratch 'full'
$all = Join-Path $Scratch 'all'
& $Python -I (Join-Path $PSScriptRoot 'render_chinese_window.py') $full
if ($LASTEXITCODE) { throw 'The scripts were not made.' }
& $Python -I (Join-Path $PSScriptRoot 'render_chinese_window.py') $all --all
if ($LASTEXITCODE) { throw 'The scripts were not made.' }
foreach ($file in Get-ChildItem -LiteralPath $full,$all -Filter '*.ps1') {
  $problems = $null
  [void][Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$null,[ref]$problems)
  Check (!$problems.Count) "$($file.Directory.Name)\$($file.Name) is valid PowerShell"
}
$env:LOD_HD_CLASSIC_WINDOW = ''
$texts = [IO.File]::ReadAllText((Join-Path $full 'scenery-window-text.json'),[Text.Encoding]::UTF8) | ConvertFrom-Json

function Get-Block([string]$Folder,[string]$Name,[string]$Before) {
  $text = [IO.File]::ReadAllText((Join-Path $Folder $Name),[Text.Encoding]::UTF8)
  $cut = $text.IndexOf($Before)
  if ($cut -lt 0) { throw "Missing entry point in $Name" }
  return [scriptblock]::Create($text.Substring(0,$cut).Replace('$PSScriptRoot',"'$($Folder.Replace("'","''"))'"))
}
function Check-PackScan($box) {
  function Invoke-WindowScan($path) { [pscustomobject]@{root=$path; rows=(New-Rows $catalog)} }
  Check ((Complete-PackScan 'D:\Pack' $box) -and $ui.scanned -and $ui.dirty -and $box.Text -ceq 'D:\Pack' -and
    @($ui.checked.Values | Where-Object { $_ }).Count -eq $catalog.modules.Count) "$language automatic scan selects verified switches"
  function Invoke-WindowScan { throw 'failed scan' }
  Check (!(Complete-PackScan 'D:\Failed' $box)) "$language scan failure prevents cleanup"
  $ui.dirty = $false
}

function New-Rows($Catalog) {
  $rows = @{}
  foreach ($m in $Catalog.modules) {
    $rows[$m.id] = [pscustomobject]@{ id=$m.id; status='Verified'; sha256=$m.sha256; file="mods\$($m.id).jar"; category=$m.category }
    if ($m.PSObject.Properties['box']) { $rows[$m.id] | Add-Member box $m.box }
  }
  return $rows
}
function New-State([string]$Name) { $path = Join-Path $Scratch $Name; [void][IO.Directory]::CreateDirectory($path); return $path }
function Save-Picture($Element,[int]$Width,[int]$Height,[string]$Name) {
  if (!$Pictures) { return }
  $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new($Width,$Height,96,96,[Windows.Media.PixelFormats]::Pbgra32)
  $back = [Windows.Media.DrawingVisual]::new()
  $draw = $back.RenderOpen(); $draw.DrawRectangle($window.Background,$null,[Windows.Rect]::new(0,0,$Width,$Height)); $draw.Close()
  $bitmap.Render($back); $bitmap.Render($Element)
  $encoder = [Windows.Media.Imaging.PngBitmapEncoder]::new()
  $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
  $stream = [IO.File]::Create((Join-Path $Scratch "$Name.png"))
  try { $encoder.Save($stream) } finally { $stream.Dispose() }
}
# Draws every control of a plain window that is never shown.
function Save-FormPicture($Form,[string]$Name) {
  if (!$Pictures) { return }
  [void]$Form.Handle
  $Form.PerformAutoScale()
  $Form.PerformLayout()
  $image = [Drawing.Bitmap]::new($Form.ClientSize.Width,$Form.ClientSize.Height)
  $draw = [Drawing.Graphics]::FromImage($image)
  $draw.Clear($Form.BackColor)
  $waiting = [Collections.Generic.Queue[object]]::new()
  $waiting.Enqueue(@($Form,0,0))
  while ($waiting.Count) {
    $parent,$x,$y = $waiting.Dequeue()
    foreach ($child in $parent.Controls) {
      $child.CreateControl()
      $part = [Drawing.Bitmap]::new($child.Width,$child.Height)
      $child.DrawToBitmap($part,[Drawing.Rectangle]::new(0,0,$child.Width,$child.Height))
      $draw.DrawImage($part,$x + $child.Left,$y + $child.Top)
      $part.Dispose()
      $waiting.Enqueue(@($child,($x + $child.Left),($y + $child.Top)))
    }
  }
  $draw.Dispose()
  $image.Save((Join-Path $Scratch "$Name.png"))
  $image.Dispose()
}

$previous = $env:LOD_HD_LANGUAGE
try {
  foreach ($language in 'zh','tw') {
    $env:LOD_HD_LANGUAGE = $language
    $state = New-State "state-$language"
    & {
      . (Get-Block $full 'Scenery-Window.ps1' '[void]$window.ShowDialog()') -State $state -JavaHome 'C:\none'
      $own = $texts.$language
      Check ($installPack.Content -ceq (Get-PackLabel) -and $installPack.Content.Contains('GiB')) "$language WPF pack button with calculated size"
      Check ($window.Title -ceq $own.title -and $ctl.Save.Content -ceq $own.labels.save) "$language window: title and buttons"
      Check ($ctl.Banner.Visibility -ceq 'Visible' -and $ctl.SetupSteps.Visibility -ceq 'Visible') "$language window: the setup steps are offered while no pack is set up"
      Check ((Get-Brush 'Ui').Source.Contains($(if ($language -ceq 'tw') { 'UI, Microsoft JhengHei' } else { 'UI, Microsoft YaHei' }))) "$language window: its own font first"
      Check-PackScan $ctl.Folder
      $ui.loading = $true; $ctl.Folder.Text = 'D:\4K'; $ui.loading = $false
      $ui.rows = New-Rows $catalog; $ui.scanned = $true; $ui.root = 'D:\4K'
      foreach ($id in $ui.rows.Keys) { $ui.checked[$id] = $false }
      $ui.checked.hd_menus = $true
      Update-View
      Check ($ui.items.Count -eq 8 -and $ui.items.world_map.check.Content.Children[0].Text -ceq $own.switches.world_map.name) "$language window: eight switches, their names in one language"
      Check ($ui.items.interface.chipText.Text -ceq '1/7') "$language window: the number on a switch"
      $name = [Windows.Automation.AutomationProperties]::GetName($ui.items.interface.check)
      Check ($name.EndsWith($texts.extra.switchPartly.$language)) "$language window: a screen reader gets the state in Chinese"
      foreach ($help in @($w.legend) + @($w.help.PSObject.Properties.Value) + @($w.switches.PSObject.Properties.Value)) {
        Set-Help $help
        if ($ctl.HelpText.Text -notmatch "$chinese[\s\S]*\n[A-Z][^\u4e00-\u9fff]+`$" -or $ctl.HelpTitle.Text -notmatch "$chinese.*  /  [\x20-\x7e]+`$") { throw "Failed: help $($help.title)" }
      }
      Check $true "$language window: every help text in Chinese and English"
      Set-Help $w.switches.interface
      Check ($ctl.HelpText.Text -cmatch 'Seven parts' -and $ctl.HelpText.Text -match '\u4e03') "$language window: the English help fits this build"
      $height = [Math]::Min(760,[Windows.SystemParameters]::WorkArea.Height)
      $size = [Windows.Size]::new(1240,$height)
      $window.Content.Measure($size); $window.Content.Arrange([Windows.Rect]::new($size)); $window.Content.UpdateLayout()
      Write-Output "$language content $([int]$ctl.Scroll.ExtentHeight) of $([int]$ctl.Scroll.ViewportHeight) px, help $([int]$ctl.HelpGrid.ActualHeight) px"
      Save-Picture $window.Content 1240 $height "window-$language"
      Check ($ctl.Scroll.ViewportHeight -ge 380) "$language window: the help panel leaves room for the switches"

      Check ((Get-WindowProblem 'Check the folder again before saving.') -ceq $texts.extra.checkAgain.$language) "$language window: an error of the shared window in Chinese"
      Check ((Get-WindowProblem 'Choose the parent folder: D:\4K') -match "$chinese.*D:\\4K") "$language window: an error of the shared folder check in Chinese"
      $denied = Get-WindowProblem 'Exception calling "Move" with "2" argument(s): "Access to the path ''D:\Games\a.json'' is denied."'
      Check ($denied -match "$chinese.*D:\\Games\\a\.json" -and $denied -notmatch 'Access|Exception') "$language window: access denied in Chinese, with the path"
      $denied = Get-WindowProblem 'Access to the path is denied.'
      Check ($denied -match $chinese -and $denied -notmatch 'Access') "$language window: access denied in Chinese, without a path"
      Check ((Get-WindowProblem 'Something new') -match "$chinese.*Something new") "$language window: an unknown error keeps its text"
      $script:asked = @()
      function Show-Question([string]$Title,[string]$Text,[string]$Kind) { $script:asked += "$Title|$Text"; return $false }
      $ui.dirty = $true
      Start-Scan
      Check ($script:asked[0] -ceq "$($own.discardTitle)|$($texts.extra.discardText.$language)" -and $ctl.Status.Text -ceq $own.kept) "$language window: the question before checking again"
      # Two changed files of one switch and one of another: one question for each switch.
      foreach ($id in 'magic_fx','trail_fx','hd_menus') { $ui.rows[$id].status = 'Experimental'; $ui.checked[$id] = $true }
      $script:asked = @()
      $ask = { param($title,$text,$kind) $script:asked += "$title|$text"; return $script:asked.Count -lt 2 }
      # The folder check is the shared one's own test.
      function Resolve-SceneryPackInput([string]$Text) { return $Text }
      $result = Invoke-WindowSave -Catalog $catalog -State $state -JavaHome 'C:\none' -FolderText 'D:\4K' -Root 'D:\4K' -Rows $ui.rows -Checked $ui.checked -Saved $null -Smooth $false -UpdateCheck $true -Ask $ask
      Check ($result -ceq 'cancelled' -and $script:asked.Count -eq 2 -and !(Test-Path -LiteralPath (Join-Path $state 'scenery.json'))) "$language window: No saves nothing"
      Check ($script:asked[0].Contains($texts.extra.consentAskAll.$language) -and $script:asked[0].Contains($ui.rows.magic_fx.sha256) -and $script:asked[0].Contains($ui.rows.trail_fx.sha256) -and
        $script:asked[1].Contains($texts.extra.consentAskJar.$language) -and ($script:asked -join '') -cnotmatch 'Unverified|Trust|Experimental') "$language window: the questions about unverified mods in Chinese"
      $script:asked = @()
      $saved = [pscustomobject]@{ packRoot='D:\4K'; modules=@([pscustomobject]@{id='hd_menus';enabled=$true}) }
      $result = Invoke-WindowSave -Catalog $catalog -State $state -JavaHome 'C:\none' -FolderText '' -Root '' -Rows $null -Checked @{} -Saved $saved -Smooth $false -UpdateCheck $true -Ask { param($title,$text,$kind) $script:asked += "$title|$text"; $false }
      Check ($result -ceq 'cancelled' -and $script:asked[0] -ceq "$($texts.extra.turnOffTitle.$language)|$($texts.extra.turnOffText.$language)") "$language window: the question before mods are turned off"

      Add-Type -AssemblyName System.Windows.Forms
      Add-Type -AssemblyName System.Drawing
      $card = New-ThankYouCard $true { throw 'no browser' }
      try {
        $controls = @{}
        foreach ($control in $card.Controls[0].Controls) { $controls[$control.Name] = $control }
        Check ($card.Text -ceq $texts.extra.cardTitle.$language -and $controls.cardArt.Font.Name -ceq 'Consolas' -and $controls.cardArt.Text -notmatch $chinese) "$language card: title, and the lettering in its own font"
        Check ($controls.cardThanks.Text.Contains($texts.extra.cardPraise.$language) -and $controls.cardThanks.Text -cnotmatch 'THANK|Visit|@' -and $controls.cardFooter.Text -ceq $texts.extra.cardSaved.$language) "$language card: the thanks and the last line"
        $buttons = @($card.Controls[0].Controls | Where-Object { $_ -is [Windows.Forms.FlowLayoutPanel] })[0].Controls
        Check ($buttons['cardVisit'].Text -ceq $texts.extra.cardVisit.$language -and $buttons['cardClose'].Text -ceq $texts.extra.cardClose.$language) "$language card: its buttons"
        [void]$card.Handle
        $buttons['cardVisit'].GetType().GetMethod('OnClick',[Reflection.BindingFlags]'NonPublic,Instance').Invoke($buttons['cardVisit'],@([EventArgs]::Empty)) | Out-Null
        Check ($controls.cardFooter.Text -match "$chinese.*https://github\.com/qmqz") "$language card: the address when no browser opens"
        $controls.cardFooter.Text = $texts.extra.cardSaved.$language
        Save-FormPicture $card "card-$language"
      } finally { $card.Dispose() }
    }
    & {
      . (Get-Block $full 'Scenery-Configurator.ps1' '$form.Add_Shown(') -State $state -JavaHome 'C:\none' -Classic
      $own = $texts.$language
      Check ($installPack.Text -ceq (Get-PackLabel) -and $installPack.Text.Contains('GiB')) "$language classic pack button with calculated size"
      Check ($boxes.Count -eq 8 -and $form.Text -ceq $own.title -and !($boxes | Where-Object Enabled)) "$language plain window: the same eight switches, off until a folder is checked"
      Check-PackScan $folder
      $ui.loading = $true; $folder.Text = 'D:\4K'; $ui.loading = $false
      $ui.rows = New-Rows $catalog; $ui.scanned = $true; $ui.root = 'D:\4K'
      $ui.rows.hd_markers.status = 'Missing'
      foreach ($id in $ui.rows.Keys) { $ui.checked[$id] = $false }
      Update-View
      $click = [Windows.Forms.Control].GetMethod('OnClick',[Reflection.BindingFlags]'NonPublic,Instance')
      $interface = @($boxes | Where-Object Name -ceq 'interface')[0]
      $click.Invoke($interface,@([EventArgs]::Empty)) | Out-Null
      Check ($interface.Checked -and $ui.checked.hd_menus -and !$ui.checked.hd_markers -and $interface.Text.Contains($own.chips.verified)) "$language plain window: a click turns on the parts that are there"
      $click.Invoke($allVerified,@([EventArgs]::Empty)) | Out-Null
      Check (@($ui.checked.Values | Where-Object { $_ }).Count -eq 43 -and $summary.Text -match '10/10.*6/6.*6/6') "$language plain window: turn on all verified"
      Save-FormPicture $form "plain-$language"
      Check ($hdEffects.Checked -and !$fps.Checked -and !$fps120.Checked) "$language plain window: HD Effects starts on, 60/120 FPS off"
      $click.Invoke($off,@([EventArgs]::Empty)) | Out-Null
      Check (!$hdEffects.Checked -and !$fps.Checked -and !$fps120.Checked) "$language plain window: Off clears HD Effects and FPS too"
      $fps.Checked = $true
      $hdEffects.Checked = $true
      function Get-SaveNotice { 'card' }
      function Show-ThanksCard { }
      $click.Invoke($save,@([EventArgs]::Empty)) | Out-Null
      $profile = Read-SceneryJson (Join-Path $state 'scenery.json')
      Check ($profile.smoothBattles -and $profile.hdEffects -and $profile.updateCheck -and !$profile.enabled) "$language plain window: Save writes 60 FPS, HD Effects and the update choice"
      $form.Dispose()
    }
  }

  # ---- A mod left out ----
  $env:LOD_HD_LANGUAGE = 'zh'
  & {
    . (Get-Block $full 'Scenery-Window.ps1' '[void]$window.ShowDialog()') -State (New-State 'state-less') -JavaHome 'C:\none'
    $ui.rows = New-Rows $catalog; $ui.scanned = $true; $ui.root = 'D:\4K'
    foreach ($id in $ui.rows.Keys) { $ui.checked[$id] = $false }
    $ctl.AllVerified.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent))
    Check ($catalog.modules.Count -eq 44 -and !$ui.checked.ContainsKey('legacy_ui') -and @($ui.checked.Values | Where-Object { $_ }).Count -eq 44) 'left out: turn on all verified never turns it on'
    Check ($ctl.Summary.Text -match '7/7') 'left out: the numbers fit'
    $promises = 'Game Over|credits|chapter|\u7ae0\u8282|\u7ae0\u7bc0|\u5236\u4f5c\u4eba\u5458|\u88fd\u4f5c\u4eba\u54e1'
    foreach ($name in 'scenery-window-text.json','Set up the 4K pack.html','player-text.json','Release-Manager.ps1') {
      Check ([IO.File]::ReadAllText((Join-Path $full $name),[Text.Encoding]::UTF8) -notmatch $promises) "left out: nothing in $name promises what only that mod changes"
    }
    $consent = 'legacy_ui','hd_menus'
    function Get-SceneryInventory { foreach ($m in $catalog.modules | Where-Object { $_.id -cin $consent }) { [pscustomobject]@{ id=$m.id; status='Verified'; sha256=$m.sha256; file='mods\x.jar'; category=$m.category } } }
    $saved = [pscustomobject]@{ modules=@($consent | ForEach-Object { $id = $_; [pscustomobject]@{ id=$id; enabled=$true; sha256=[string]@($catalog.modules | Where-Object id -ceq $id)[0].sha256 } }) }
    $plan = Get-ScenerySelection $saved 'D:\4K' 'D:\s' 'C:\none' $null '' (Join-Path $full 'scenery-seed.json')
    Check (@($plan.modules).Count -eq 1 -and $plan.modules[0].id -ceq 'hd_menus') 'left out: a saved choice of it is passed over and the rest still works'
    $seed = Read-SceneryJson (Join-Path $all 'scenery-seed.json')
    $help = ([IO.File]::ReadAllText((Join-Path $all 'scenery-window-text.json'),[Text.Encoding]::UTF8) | ConvertFrom-Json).en.switches.interface.text
    Check ($seed.modules.Count -eq 45 -and $help -cmatch 'Eight parts') 'with an empty list all 45 mods are offered again'
  }

  # ---- What Play HD says ----
  $manager = [IO.File]::ReadAllText((Join-Path $full 'Release-Manager.ps1'),[Text.Encoding]::UTF8)
  $tip = [regex]::Match($manager,'(?ms)^function Show-StartTip.*?^}').Value
  . (Join-Path $full 'Player-Text.ps1')
  $playerTexts = [regex]::Match($manager,"(?ms)^\`$playerTexts = @'\n(.*?)\n'@").Groups[1].Value | ConvertFrom-Json
  $lines = @()
  function Show-Player([string]$Key) { $script:lines += @(Get-PlayerText $Key) }
  function Show-PlayerGap { }
  . ([scriptblock]::Create($tip))
  $script:lines = @()
  Show-StartTip (New-State 'tip')
  Check ($script:lines.Count -eq 6 -and $script:lines[0] -match $chinese -and $script:lines[1].StartsWith('Tip: ') -and $script:lines[2].Contains('runtime\Set up the 4K pack.html')) 'the start tip in Chinese and English'
  Show-StartTip (Join-Path $Scratch 'tip')
  Check ($script:lines.Count -eq 6) 'the start tip only once'
  . (Join-Path $full 'Scenery-Configuration.ps1')
  $line = @(Get-ScenerySkippedMessages @([pscustomobject]@{ name='MagicFX'; reason='switched off with the rest of its set (TrailFX, BitmapFX)' }))[0]
  $shown = @(Find-PlayerMessage $line)
  Check ($shown.Count -eq 2 -and $shown[0] -match "$chinese.*MagicFX" -and $shown[0] -notmatch 'skipped') 'a mod that Play HD passed over is named in Chinese'
  Check ($manager -match '(?m)^      Read-OpenFolder \$Root' -and $manager -notmatch '(?m)Complete-PlayerSetup' -and [regex]::Matches($manager,'(?m)^function Read-OpenFolder').Count -eq 1) 'Setup asks about opening the folder, and has one end of its own'
} finally { $env:LOD_HD_LANGUAGE = $previous }
Write-Output "CHINESE_WINDOW=$script:count passed"
