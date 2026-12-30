#requires -Version 5.1
# HD Backgrounds of the Chinese-disc build. Like ..\Scenery-Configurator.ps1 it opens the new window first. When that can't be shown (no WPF,
# high contrast, -Classic or LOD_HD_CLASSIC_WINDOW=1), this plain window has the same switches and uses the same Scenery-Window-Model.ps1.
param([Parameter(Mandatory)][string]$State,[Parameter(Mandatory)][string]$JavaHome,[switch]$Classic)
$ErrorActionPreference = 'Stop'
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') { throw 'Open HD Backgrounds.cmd with Windows PowerShell in STA mode.' }
if (!$Classic -and $env:LOD_HD_CLASSIC_WINDOW -cne '1') {
  $opened = 'fallback'
  try { $opened = & (Join-Path $PSScriptRoot 'Scenery-Window.ps1') -State $State -JavaHome $JavaHome } catch { Write-Host "The new window could not start ($($_.Exception.Message)). Opening the classic window." }
  if ($opened -cne 'fallback') { return }
}
foreach ($file in 'Scenery-Configuration.ps1','Scenery-Window-Model.ps1','Window-Text.ps1') { . (Join-Path $PSScriptRoot $file) }
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$words = Get-WindowWords
$w = $words.window
$catalog = Read-SceneryJson (Join-Path $PSScriptRoot 'scenery-seed.json')
Assert-SceneryCatalog $catalog
$switches = @(Get-WindowSwitches $catalog)

$form = [Windows.Forms.Form]::new()
$form.SuspendLayout()
$form.Text = $w.title
$form.StartPosition = 'CenterScreen'
$form.Font = Get-FormFont 9
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.AutoScroll = $true
function Add-Control($Kind,$Text,$X,$Y,$Width,$Height) {
  $control = New-Object "Windows.Forms.$Kind"
  $control.SetBounds($X,$Y,$Width,$Height)
  $control.Text = $Text
  $form.Controls.Add($control)
  return $control
}
$tips = [Windows.Forms.ToolTip]::new()
$tips.AutoPopDelay = 30000
$null = Add-Control Label $w.subtitle 18 12 768 22
$left = 18
foreach ($link in $words.links) {
  $label = if ($link.id -ceq 'official') { $w.labels.official } else { $link.label }
  $page = Add-Control LinkLabel $label $left 36 150 22
  $page.Tag = $link.url
  $page.Add_LinkClicked({ param($s,$e) try { Start-Process ([string]$s.Tag) } catch { } })
  $left += 150
  if ($link.id -ceq 'official') { $null = Add-Control Label $w.backupsLead $left 36 210 22; $left += 210 }
}
$null = Add-Control Label $w.warning 18 62 768 40
$null = Add-Control Label $w.folderHint 18 106 768 20
$folder = Add-Control TextBox '' 18 130 520 28
$browse = Add-Control Button $w.labels.browse 546 127 116 32
$scan = Add-Control Button $w.labels.rescan 670 127 116 32
$allVerified = Add-Control Button $w.labels.allVerified 18 168 200 32
$off = Add-Control Button $w.labels.off 226 168 140 32
$installPack = Add-Control Button (Get-PackLabel) 374 168 412 32
$tips.SetToolTip($installPack,(Get-PackEnglishLabel))
$installPack.Add_Click({ Start-PackDialog $form $folder $status })
$top = 208
$boxes = @(foreach ($switch in $switches) {
  $box = Add-Control CheckBox '' 26 $top 760 26
  $top += 26
  $box.Name = $switch.id
  $box.Tag = $switch
  $box.AutoCheck = $false
  $tips.SetToolTip($box,(($w.switches.($switch.id).text -split "`n")[0] -replace '(.{45})',"`$1`n"))
  $box
})
$fps = Add-Control CheckBox "$($w.switches.smooth_battles.name)  $($w.switches.smooth_battles.desc)" 26 ($top + 8) 760 26
$fps.Name = 'smooth_battles'
$fps120 = Add-Control CheckBox "$($w.switches.smooth_battles_120.name)  $($w.switches.smooth_battles_120.desc)" 26 ($top + 34) 760 26
$fps120.Name = 'smooth_battles_120'
$hdEffects = Add-Control CheckBox "$($w.switches.hd_effects.name)  $($w.switches.hd_effects.desc)" 26 ($top + 60) 760 26
$hdEffects.Name = 'hd_effects'
$hdEffects.Checked = $true
$updates = Add-Control CheckBox $w.labels.updateCheck 26 ($top + 86) 760 26
$updates.Name = 'update_check'
$updates.Checked = $true
$summary = Add-Control Label '' 18 ($top + 120) 768 22
$status = Add-Control TextBox $w.notScannedStatus 18 ($top + 144) 768 70
$status.Multiline = $true
$status.ReadOnly = $true
$status.ScrollBars = 'Vertical'
$thanks = Add-Control LinkLabel $w.labels.thanks 18 ($top + 230) 200 22
$cancel = Add-Control Button $w.labels.cancel 514 ($top + 224) 132 34
$save = Add-Control Button $w.labels.save 654 ($top + 224) 132 34
$cancel.DialogResult = 'Cancel'
$form.CancelButton = $cancel
$form.ClientSize = [Drawing.Size]::new(804,($top + 272))
# Last: scaling runs once, over everything that is there.
$form.AutoScaleDimensions = [Drawing.SizeF]::new(96,96)
$form.AutoScaleMode = 'Dpi'
$form.ResumeLayout($false)

$ui = @{ rows=$null; checked=@{}; root=''; saved=$null; dirty=$false; scanned=$false; changed=$false; loading=$false }
$progress = { param($done,$total) $status.Text = $w.arenaProgress -f $done,$total; $status.Refresh(); [Windows.Forms.Application]::DoEvents() }
function Show-Question([string]$Title,[string]$Text,[string]$Kind) {
  return [Windows.Forms.MessageBox]::Show($form,$Text,$Title,'YesNo',$(if ($Kind -ceq 'warning') { 'Warning' } else { 'Question' }),'Button2') -eq 'Yes'
}
function Update-View {
  foreach ($box in $boxes) {
    $state = Get-SwitchState $box.Tag $ui.rows $ui.checked
    $box.CheckState = switch ($state.state) { 'on' { 'Checked' } 'partial' { 'Indeterminate' } default { 'Unchecked' } }
    $box.Enabled = $state.state -cin 'on','off','partial'
    $chip = if ($state.chip -ceq 'count') { $w.chips.count -f $state.on,$state.usable } else { $w.chips.($state.chip) }
    $info = $w.switches.($box.Name)
    $box.Text = "$($info.name)  （$chip）  $($info.desc)"
  }
  $allVerified.Enabled = $ui.scanned
  $anyOn = @($ui.checked.Values | Where-Object { $_ }).Count -gt 0
  # The same rule as in the new window: a typed folder must be checked first, and ticks need a checked folder.
  $save.Enabled = !($ui.changed -and $folder.Text.Trim() -and !$ui.scanned) -and (!$anyOn -or $ui.scanned)
  $summary.Text = if (!$ui.scanned) { '' } else {
    $counts = Get-WindowCounts $catalog $switches $ui.checked $ui.rows
    if ($anyOn) { $w.summary -f $counts.places,$counts.placesTotal,$counts.parts,$counts.partsTotal,$counts.effects,$counts.effectsTotal } else { $w.summaryNone }
  }
}
function Set-Busy([bool]$On) { $form.Enabled = !$On; $form.UseWaitCursor = $On; $form.Refresh() }
function Start-Scan {
  if (!(Confirm-SceneryRescan $ui.dirty { param($question) Show-Question $w.discardTitle $question 'question' })) { $status.Text = $w.kept; return }
  $ui.dirty = $ui.scanned = $false
  $ui.rows = $null
  $ui.root = ''
  $ui.checked = @{}
  Update-View
  $status.Text = $w.scanning
  Set-Busy $true
  try {
    $found = Invoke-WindowScan $folder.Text $State $JavaHome $progress
    $ui.loading = $true
    $folder.Text = $ui.root = $found.root
    $ui.rows = $found.rows
    $ui.checked = Get-InitialChecked $found.rows $ui.saved
    $ui.scanned = $true
    $ui.changed = $false
    $status.Text = $w.scannedStatus
  } catch { $status.Text = Get-WindowProblem $_.Exception.Message } finally { $ui.loading = $false; Set-Busy $false }
  Update-View
}
function Show-ThanksCard([bool]$AfterSave) {
  $card = New-ThankYouCard $AfterSave $null
  try { [void]$card.ShowDialog($form) } finally { $card.Dispose() }
}

$path = Join-Path $State 'scenery.json'
if (Test-Path -LiteralPath $path) {
  $ui.saved = Read-SceneryJson $path
  if (!$ui.saved.PSObject.Properties['schemaVersion'] -or $ui.saved.schemaVersion -ne 2) {
    $null = [Windows.Forms.MessageBox]::Show((@(Get-PlayerText 'bgOldProfile' @($path)) -join "`r`n"),$form.Text,'OK','Warning')
    return
  }
  $ui.loading = $true
  $folder.Text = $ui.saved.packRoot
  $fps.Checked = Get-SmoothBattles $ui.saved
  $fps120.Checked = Get-SmoothBattles120 $ui.saved
  $hdEffects.Checked = Get-HdEffects $ui.saved
  $updates.Checked = Get-UpdateCheck $ui.saved
  $ui.loading = $false
}
Update-View
foreach ($box in $boxes) {
  $box.Add_Click({ param($s,$e) $ui.checked = Step-Switch $s.Tag $ui.rows $ui.checked; $ui.dirty = $true; Update-View })
}
$folder.Add_TextChanged({
  if ($ui.loading) { return }
  $ui.scanned = $false
  $ui.rows = $null
  $ui.root = ''
  $ui.changed = $true
  $ui.checked = @{}
  if ($folder.Text.Trim()) { $status.Text = $w.pressEnterFirst }
  Update-View
})
$folder.Add_KeyDown({ param($s,$e) if ($e.KeyCode -eq 'Enter') { $e.SuppressKeyPress = $true; Start-Scan } })
$browse.Add_Click({ $picked = Select-SceneryPackFolder $form.Handle $form; if ($picked) { $folder.Text = $picked; Start-Scan } })
$scan.Add_Click({ Start-Scan })
$fps.Add_CheckedChanged({ if (!$ui.loading -and $fps.Checked) { $ui.loading = $true; $fps120.Checked = $false; $ui.loading = $false }; if (!$ui.loading) { $ui.dirty = $true } })
$fps120.Add_CheckedChanged({ if (!$ui.loading -and $fps120.Checked) { $ui.loading = $true; $fps.Checked = $false; $ui.loading = $false }; if (!$ui.loading) { $ui.dirty = $true } })
$hdEffects.Add_CheckedChanged({ if (!$ui.loading) { $ui.dirty = $true } })
$allVerified.Add_Click({ $ui.checked = Set-AllVerified $switches $ui.rows $ui.checked; $ui.dirty = $true; Update-View })
$off.Add_Click({ $next = @{}; foreach ($key in $ui.checked.Keys) { $next[$key] = $false }; $ui.checked = $next; $fps.Checked = $false; $fps120.Checked = $false; $hdEffects.Checked = $false; $ui.dirty = $true; Update-View })
$thanks.Add_LinkClicked({ try { Show-ThanksCard $false } catch { $status.Text = Get-WindowText 'cardFailed' } })
$save.Add_Click({
  try {
    $outcome = Invoke-WindowSave -Catalog $catalog -State $State -JavaHome $JavaHome -FolderText $folder.Text -Root $ui.root -Rows $ui.rows -Checked $ui.checked -Saved $ui.saved `
      -Smooth $fps.Checked -Smooth120 $fps120.Checked -HdEffects $hdEffects.Checked -UpdateCheck $updates.Checked -Ask { param($title,$text,$kind) Show-Question $title $text $kind } -Progress $progress `
      -Busy { param($on) if ($on) { $status.Text = $w.arenaChecking }; Set-Busy $on }
    if ($outcome -cne 'saved') { return }
    $shown = $false
    if ((Get-SaveNotice @(Get-WindowSelection $catalog $ui.rows $ui.checked)) -ceq 'card') { try { Show-ThanksCard $true; $shown = $true } catch { } }
    if (!$shown) { $null = [Windows.Forms.MessageBox]::Show($form,$w.saved,$w.savedTitle,'OK','Information') }
    $form.DialogResult = 'OK'
  } catch { $status.Text = Get-WindowProblem $_.Exception.Message }
})
$form.Add_Shown({ $form.Activate(); if ($folder.Text) { Start-Scan } })
try { [void]$form.ShowDialog() } finally { $form.Dispose() }
