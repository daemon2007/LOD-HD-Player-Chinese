# Chinese HD Backgrounds only. The builder supplies the same retry and Range
# implementation as Update.cmd. Keep the callbacks local to this command.
$packInfo = Read-SceneryJson (Join-Path $PSScriptRoot 'pack.json')

function Format-PackSize([long]$Bytes) { return ('{0:N2} GiB' -f ($Bytes / 1GB)) }
function Get-PackEnglishLabel { $windowTexts.extra.packButton.en -f (Format-PackSize $packInfo.archiveBytes) }
function Get-PackLabel { Get-WindowText 'packButton' @((Format-PackSize $packInfo.archiveBytes)) }

function Assert-PackFolder([string]$Target,[string]$State) {
  $destination = Resolve-SceneryPath $Target $true
  $install = [IO.Directory]::GetParent((Resolve-SceneryPath $State $true)).FullName.TrimEnd('\') + '\'
  if (($destination.TrimEnd('\') + '\').StartsWith($install,[StringComparison]::OrdinalIgnoreCase)) {
    throw (Get-WindowText 'packOutside')
  }
  foreach ($leaf in 'mods','Disc1-4K','Discs2-4-4K','ArenaHD') {
    if (Test-Path -LiteralPath (Join-Path $destination $leaf)) { throw (Get-WindowText 'packConflict') }
  }
  return $destination
}

function Get-PackRequired($Info,[bool]$Reuse,[long]$PartialBytes) {
  if ($PartialBytes -lt 0 -or $PartialBytes -gt $Info.archiveBytes) { throw (Get-WindowText 'packBad') }
  $bytes = [long]$Info.unpackedBytes + 1GB
  if (!$Reuse) { $bytes += [long]$Info.archiveBytes - $PartialBytes }
  return $bytes
}

function Get-PackFree([string]$Target) {
  return [IO.DriveInfo]::new([IO.Path]::GetPathRoot($Target)).AvailableFreeSpace
}

function Invoke-PackExtract([string]$Zip,[string]$Target,[long]$Bytes,[string]$JavaHome,[scriptblock]$Pump) {
  $java = Resolve-SceneryPath (Join-Path $JavaHome 'bin/java.exe') $false
  $start = [Diagnostics.ProcessStartInfo]::new($java)
  $start.WorkingDirectory = $PSScriptRoot
  $start.UseShellExecute = $false
  $start.CreateNoWindow = $true
  $start.RedirectStandardError = $true
  foreach ($key in 'JAVA_TOOL_OPTIONS','_JAVA_OPTIONS','JDK_JAVA_OPTIONS','CLASSPATH') { $start.EnvironmentVariables.Remove($key) }
  $paths = foreach ($path in $Zip,$Target) { [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($path)) }
  $start.Arguments = 'ExtractPack.java ' + ($paths -join ' ') + ' ' + $Bytes
  $process = [Diagnostics.Process]::Start($start)
  try {
    $errors = $process.StandardError.ReadToEndAsync()
    while (!$process.WaitForExit(150)) { & $Pump }
    if ($process.ExitCode) { throw ((Get-WindowText 'packBad') + ' ' + $errors.Result) }
  } finally { $process.Dispose() }
}

function Invoke-PackInstall($Info,[string]$Target,[string]$State,[string]$JavaHome,
    [scriptblock]$Report,[scriptblock]$Cancelled,[scriptblock]$Confirm,[scriptblock]$Scan) {
  $mirrorBase = ''
  function Test-ReleaseRedirect { return $false }
  function Test-UpdateReader { return $false }
  function Stop-Update([string]$Key,$Values,[switch]$NoManual) {
    $message = if ($Key -eq 'stopped') { 'packStopped' } else { 'packFailed' }
    $failure = [InvalidOperationException]::new((Get-WindowText $message))
    $failure.Data['update'] = $Key
    throw $failure
  }
  function Test-Exact([string]$Path,$Record) {
    if ((Get-FileLength $Path) -ne $Record.bytes) { return $false }
    $hash = [Security.Cryptography.SHA256]::Create()
    $stream = [IO.File]::OpenRead($Path)
    try {
      $buffer = [byte[]]::new(4MB)
      while (($n = $stream.Read($buffer,0,$buffer.Length)) -gt 0) {
        [void]$hash.TransformBlock($buffer,0,$n,$null,0)
        if (& $Cancelled) { Stop-Update 'stopped' }
      }
      [void]$hash.TransformFinalBlock($buffer,0,0)
      if ([BitConverter]::ToString($hash.Hash).Replace('-','').ToLowerInvariant() -cne $Record.sha256) { return $false }
      $verified.handle = $stream
      return $true
    } finally {
      if (!$verified.handle) { $stream.Dispose() }
      $hash.Dispose()
    }
  }
  # @PACK_TRANSFER@
  if ($Info.url -cne 'https://pub-b1c968718af347a89989248d61d26fdb.r2.dev/packs/LOD-4K-Pack.zip' -or
      $Info.sha256 -cnotmatch '\A[a-f0-9]{64}\z' -or $Info.archiveBytes -le 0 -or $Info.unpackedBytes -le 0) {
    throw (Get-WindowText 'packBad')
  }
  $target = Assert-PackFolder $Target $State
  $record = @{ download_url=$Info.url; asset_name='LOD-4K-Pack.zip'; bytes=$Info.archiveBytes; sha256=$Info.sha256 }
  $partial = Join-Path $target ".lod-4k-pack.$($Info.sha256).partial"
  if (Test-Path -LiteralPath $partial) { [void](Resolve-SceneryPath $partial $false) }
  # Test-Exact retains the handle on success, so the archive needs
  # only one hash pass and cannot be swapped before the JDK reads it.
  $verified = @{ handle=$null }
  try {
    $zip = ''
    $folders = @($target) + @(Get-ReleaseZipFolders $target)
    foreach ($dir in ($folders | Select-Object -Unique)) {
      $candidate = Join-Path ([Environment]::ExpandEnvironmentVariables($dir)) $record.asset_name
      if (![IO.File]::Exists($candidate)) { continue }
      [void](Resolve-SceneryPath $candidate $false)
      & $Report @{ State='checking' }
      if (Test-Exact $candidate $record) { $zip = $candidate; break }
    }
    $reuse = [bool]$zip
    $needed = Get-PackRequired $Info $reuse (Get-FileLength $partial)
    if ((Get-PackFree $target) -lt $needed) { throw (Get-WindowText 'packSpace' @((Format-PackSize $needed))) }
    if (!$reuse) {
      if (!(& $Confirm (Get-WindowText 'packConfirm' @((Format-PackSize $needed))))) { return }
      $zip = $partial
      Receive-ReleaseZip $record $partial $Report $Cancelled -Pack
    }
    if (!$verified.handle) { throw (Get-WindowText 'packBad') }
    & $Report @{ State='extracting' }
    Invoke-PackExtract $zip $target $Info.unpackedBytes $JavaHome { [Windows.Forms.Application]::DoEvents() }
  } finally { if ($verified.handle) { $verified.handle.Dispose() } }
  & $Report @{ State='scanning' }
  $success = & $Scan $target
  if ($success -isnot [bool] -or !$success) { throw (Get-WindowText 'packScanFailed') }
  if (!$reuse) { [IO.File]::Delete($partial) }
}

function Complete-PackScan([string]$Path,$FolderBox) {
  $ui.dirty = $false
  $ui.scanned = $false
  $FolderBox.Text = $path
  [void](Start-Scan)
  if (!$ui.scanned -or $ui.root -ine $path) { return $false }
  foreach ($module in $catalog.modules) {
    if ($ui.rows[$module.id].status -cne 'Verified') { return $false }
  }
  $ui.checked = Set-AllVerified $switches $ui.rows $ui.checked
  $ui.dirty = $true
  [void](Update-View)
  return $true
}

function Start-PackDialog($Owner,$FolderBox,$StatusBox) {
  Add-Type -AssemblyName System.Windows.Forms
  $parent = if ($Owner -is [Windows.Forms.Form]) { $Owner }
  $handle = if ($parent) { $parent.Handle } else { [Windows.Interop.WindowInteropHelper]::new($Owner).Handle }
  $picked = Select-SceneryPackFolder $handle $parent
  if (!$picked) { return }
  if (!(Confirm-SceneryRescan $ui.dirty { param($question) Show-Question $w.discardTitle $question 'question' })) { return }
  $dialog = [Windows.Forms.Form]::new()
  $dialog.Text = Get-PackLabel
  $dialog.StartPosition = 'CenterScreen'
  $dialog.FormBorderStyle = 'FixedDialog'
  $dialog.ControlBox = $false
  $dialog.ClientSize = [Drawing.Size]::new(480,132)
  $label = [Windows.Forms.Label]::new()
  $label.SetBounds(16,14,448,36)
  $bar = [Windows.Forms.ProgressBar]::new()
  $bar.SetBounds(16,54,448,18)
  $stop = [Windows.Forms.Button]::new()
  $stop.SetBounds(332,86,132,32)
  $stop.Text = $w.labels.cancel
  $stop.Add_Click({ $stop.Tag = 'cancel'; $stop.Enabled = $false })
  $dialog.Controls.AddRange(@($label,$bar,$stop))
  $reportPack = {
    param($step)
    if ($step.State -eq 'downloading') {
      $bar.Style = 'Continuous'
      $bar.Value = [int](100 * $step.Received / $step.Total)
      $label.Text = "$(Format-PackSize $step.Received) / $(Format-PackSize $step.Total)  ($($bar.Value)%)"
    } else {
      $bar.Style = 'Marquee'
      $label.Text = Get-WindowText ('pack_' + $step.State)
      if ($step.State -in 'extracting','scanning') { $stop.Enabled = $false }
    }
    [Windows.Forms.Application]::DoEvents()
  }
  $scanPack = { param($path) Complete-PackScan $path $FolderBox }
  try {
    Set-Busy $true
    $dialog.Show()
    Invoke-PackInstall $packInfo $picked $State $JavaHome $reportPack {
      [Windows.Forms.Application]::DoEvents()
      $stop.Tag -eq 'cancel'
    } { param($message) [Windows.Forms.MessageBox]::Show($dialog,$message,$dialog.Text,'OKCancel','Information') -eq 'OK' } $scanPack
  } catch {
    $StatusBox.Text = $_.Exception.Message
    [void][Windows.Forms.MessageBox]::Show($dialog,$StatusBox.Text,$dialog.Text)
  } finally { $dialog.Dispose(); Set-Busy $false }
}
