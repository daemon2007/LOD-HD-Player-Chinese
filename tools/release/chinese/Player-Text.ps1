#requires -Version 5.1
# Reads player-text.json, the one place for everything the Chinese-disc build shows to players.
# Each text is shown in Chinese and English: 'zh' is Simplified and 'tw' is Traditional.
$playerLanguageFile = Join-Path $env:LOCALAPPDATA 'LOD HD Player Chinese Setup\install.json'

# Traditional for Taiwan, Hong Kong and Macau, Simplified for everything else.
function ConvertTo-PlayerLanguage([string]$Name) {
  if ($Name -match '^(tw$|zh-(TW|HK|MO|Hant|CHT)\b)') { 'tw' } else { 'zh' }
}

# LOD_HD_LANGUAGE comes first, then what the player chose in Setup, then the display language of Windows.
# PowerShell's own UI culture isn't used: it turns into English when the console's code page doesn't fit.
function Get-PlayerLanguage {
  $name = $env:LOD_HD_LANGUAGE
  if (!$name) { try { $name = ([IO.File]::ReadAllText($playerLanguageFile) | ConvertFrom-Json).language } catch { } }
  if (!$name) { try { $name = @((Get-ItemProperty 'HKCU:\Control Panel\Desktop' -ErrorAction Stop).PreferredUILanguages)[0] } catch { } }
  if (!$name) { $name = [Globalization.CultureInfo]::InstalledUICulture.Name }
  ConvertTo-PlayerLanguage $name
}

$playerLanguages = @((Get-PlayerLanguage),'en')
$playerTextPath = Join-Path $PSScriptRoot 'player-text.json'
if (!$playerTexts) { $playerTexts = [IO.File]::ReadAllText($playerTextPath,[Text.Encoding]::UTF8) | ConvertFrom-Json }

function Expand-PlayerText($Entry, [object[]]$Values) {
  foreach ($language in $playerLanguages) {
    $line = [string]$Entry.$language
    for ($i = 0; $i -lt $Values.Count; $i++) { $line = $line.Replace("{$i}",[string]$Values[$i]) }
    if ($line) { $line }
  }
}

# One text per language.
function Get-PlayerText([string]$Key, [object[]]$Values = @()) {
  $entry = $playerTexts.text.$Key
  if (!$entry) { throw "Missing player text: $Key" }
  return @(Expand-PlayerText $entry $Values)
}

# The readable version of a message from the shared Player code, or nothing if it is only technical.
function Find-PlayerMessage([string]$Message) {
  foreach ($entry in $playerTexts.messages) {
    if ($Message -match $entry.when) {
      if ($entry.key) { return @(Get-PlayerText $entry.key) }
      $values = @(for ($i = 0; $i -lt 10; $i++) { $Matches[$i] })
      return @(Expand-PlayerText $entry $values)
    }
  }
}
