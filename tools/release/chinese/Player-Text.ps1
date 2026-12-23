#requires -Version 5.1
# Reads player-text.json, the one place for everything the Chinese-disc build shows to players.
# To add a language, add its texts there and its name here.
$playerLanguages = 'zh','en'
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
