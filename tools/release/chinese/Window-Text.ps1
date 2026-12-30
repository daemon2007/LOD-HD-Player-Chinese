#requires -Version 5.1
# The words of the HD Backgrounds windows of the Chinese-disc build. scenery-window-text.json is put together by build_player_chinese.py from
# the window texts in both scripts, the English ones and scenery-window-extra.json. The windows show the player's Chinese only; the help
# panel shows the English too.
. (Join-Path $PSScriptRoot 'Player-Text.ps1')
. (Join-Path $PSScriptRoot 'Scenery-Pack.ps1')
$windowTexts = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'scenery-window-text.json'),[Text.Encoding]::UTF8) | ConvertFrom-Json

function Get-WindowText([string]$Key, [object[]]$Values = @()) {
  $entry = $windowTexts.extra.$Key
  if (!$entry) { throw "Missing window text: $Key" }
  return (@(Expand-PlayerText $entry $Values)[0] -replace "`r?`n",[Environment]::NewLine)
}

# The same shape as the file of the shared window: window and links.
function Get-WindowWords {
  $window = $windowTexts.($playerLanguages[0])
  $english = $windowTexts.en
  $pairs = @(,@($window.legend,$english.legend))
  foreach ($part in 'help','switches') {
    foreach ($name in $window.$part.PSObject.Properties.Name) { $pairs += ,@($window.$part.$name,$english.$part.$name) }
  }
  foreach ($pair in $pairs) {
    $pair[0].title += "  /  $($pair[1].title)"
    $pair[0].text += "`n$($pair[1].text)"
    if ($pair[0].PSObject.Properties['cost']) { $pair[0].cost += "`n$($pair[1].cost)" }
  }
  return [pscustomobject]@{ window=$window; links=$windowTexts.links }
}

# What the status line says about an error. Messages of the shared code come in English.
function Get-WindowProblem([string]$Message) {
  foreach ($entry in $windowTexts.extra.PSObject.Properties.Value) { if ($entry.en -ceq $Message) { return $entry.($playerLanguages[0]) } }
  $known = @(Find-PlayerMessage $Message)
  if (!$known.Count) { $known = @(Get-PlayerText 'detail' @($Message)) }
  return $known[0]
}

# Both font lists have Chinese letters on every Windows; the first Chinese font decides the letter shapes.
function Set-WindowFont($Window) {
  if ($playerLanguages[0] -ceq 'tw') { $Window.Resources['Ui'] = [Windows.Media.FontFamily]::new('Segoe UI, Microsoft JhengHei UI, Microsoft YaHei UI') }
}

function Get-FormFont([single]$Size) {
  return [Drawing.Font]::new($(if ($playerLanguages[0] -ceq 'tw') { 'Microsoft JhengHei UI' } else { 'Microsoft YaHei UI' }),$Size)
}
