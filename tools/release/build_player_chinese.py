"""Build the experimental LOD HD Player package for the Chinese fan-translated discs.

The base is the checksum-pinned English Player v0.3.2-beta ZIP. The engine is a clean offline build of HEAD. The installer is the normal one,
changed to take the Chinese discs, install to its own folder under its own identity, update only from its own
releases (chinese/update-settings.json), and talk to players in Chinese and English. The texts are in chinese/player-text.json and the questions in chinese/Chinese-Player.ps1.in.
The HD Backgrounds window is the shared one with the texts of this build, and chinese/mods.json can leave mods of the 4K pack out.

    python -I -B build_player_chinese.py <Windows x64 Java 25 folder> <English v0.3.2 ZIP> <new output folder>
"""
import argparse
import json
import re
import subprocess
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_player_v014 as release
import whats_new
from build_player_v013 import CATALOG, REPO, TOOL, require, sha
from build_player_v021 import LAUNCHERS, check_state_files
from build_player_v030 import MAX_INDEX_BYTES
from stage_player_v016 import build_jar

# The English v0.3.2-beta release candidate supplies the shared HD payload.
BASE_SHA = 'bd829c57e184be0e074bc66bc01b7d33ef9436a49f5ae3d294e0b5e58b81e974'
BASE_RELEASE = 'sc-hd-player-v0.3.2-beta'
VERSION = '0.3.4-beta'
SUMMARY = 'Adds mirror-first updates and optional 4K pack installation in HD Backgrounds.'
# Setup takes these from the player's own Severed Chains 3.0.0 folder.
HELD = ('gfx/intro.mp4', 'patches/replacements/chester.tim')
# Pictures and tables made for this build, and the licences of what they were made from
RESOURCES = ('chinese/title_menu.png', 'chinese/title_menu-tw.png', 'chinese/title_languages.png', 'chinese/font.png',
             'chinese/font-tw.png', 'chinese/labels.png', 'chinese/labels-tw.png', 'chinese/labels.tsv',
             'chinese/digits.png', 'chinese/regions.png', 'chinese/regions-tw.png', 'chinese/titles-tw.png',
             'chinese/font-OFL.txt', 'chinese/traditional.tsv', 'chinese/opencc-LICENSE.txt')
CHINESE = TOOL / 'chinese'
BOM = b'\xef\xbb\xbf'  # Windows PowerShell 5.1 reads scripts in the system code page without it.
SCENERY_TOOLS = ("'Scenery-Configuration.ps1','scenery-seed.json','Scenery-Configurator.ps1','Scenery-Window.ps1','Scenery-Window-Model.ps1',"
                 "'scenery-window-text.json','Cast-Drawing.xaml','Style.xaml'")
# The shared window that chinese/Scenery-Configurator.ps1 takes the place of. If it changes, compare both, then update this.
CONFIGURATOR_SHA = 'd4937546fe714556d685be36805b2271032c758dcfd29ea82a1ee236fe6b9c6c'

MANAGER_CHANGES = (
    ("'LOD HD Player'),", "'LOD HD Player Chinese'),", 1),
    ("@('SCUS94491','SCUS94584','SCUS94585','SCUS94586')", "@('SCPS10119','SCPS10120','SCPS10121','SCPS10122')", 1),
    ("@{ SCUS94491='Disc 1'; SCUS94584='Disc 2'; SCUS94585='Disc 3'; SCUS94586='Disc 4' }",
     "@{ SCPS10119='Disc 1'; SCPS10120='Disc 2'; SCPS10121='Disc 3'; SCPS10122='Disc 4' }", 1),
    ('^sc-hd-player-v', '^sc-hd-player-chinese-v', 1),
    ("'sc-hd-player-'.Length", "'sc-hd-player-chinese-'.Length", 2),
    # An uninstalled normal Player keeps its saves, so its folder must not be reused, and the other way round.
    ("'sc-hd-player-uninstalled-v1'", "'sc-hd-player-chinese-uninstalled-v1'", 1),
    ('  if ($identity -cne $uninstalledIdentity) {\n    try {',
     "  if ($identity -cnotmatch '^sc-hd-player-chinese-') { throw 'This folder belongs to the normal LOD HD Player. Choose another folder.' }\n"
     '  if ($identity -cne $uninstalledIdentity) {\n    try {', 1),
    # Saves of the normal Player are never offered, only those of an unfinished older install of this build.
    ("$candidates = @('LOD HD Player Beta 0.1.3','LOD HD Player Beta 0.1.2','LOD HD Player Beta')", '$candidates = @()', 1),
    ('NTSC-U', 'Chinese', None),
    # The hooks for chinese/Chinese-Player.ps1.in.
    ('  $media = Get-Ordinary $PSScriptRoot\n',
     '  Start-Player\n  $media = Get-Ordinary $PSScriptRoot\n'
     "  if (!$PSBoundParameters.ContainsKey('InstallRoot')) { $InstallRoot = Select-InstallRoot $InstallRoot $media }\n", 1),
    (f'foreach ($tool in {SCENERY_TOOLS})', f"foreach ($tool in {SCENERY_TOOLS},'Window-Text.ps1','Player-Text.ps1','player-text.json','Scenery-Pack.ps1','ExtractPack.java','pack.json')", 1),
    ("      & (Get-Member $root 'runtime/Scenery-Configurator.ps1')",
     "      Set-PlayerWindow $true\n      & (Get-Member $root 'runtime/Scenery-Configurator.ps1')", 1),
    ('$zip = $null\n$mediaStream = $null\n', '$playerExit = 0\n$zip = $null\n$mediaStream = $null\n', 1),
    ('  [Console]::Error.WriteLine("LOD HD Player: $($_.Exception.Message)")\n  exit 2\n}',
     '  $playerExit = 2\n  Show-PlayerFailure $_\n}', 1),
    ('if ($startUpdated) {\n', 'if ($startUpdated) {\n  Close-Player\n', 1),
    # The end of Setup is this build's own: Complete-Player. It asks one shortcut question of its own and the shared one about opening the folder.
    ("if ($Action -eq 'Setup') { Complete-PlayerSetup $index $root $control $Shortcuts }\nelseif (", 'if (', 1),
    ('  if (!(Test-ShortcutFeature) -or !(Test-UpdateReader)) { return }\n  try {\n    $typed', '  if (!(Test-UpdateReader)) { return }\n  try {\n    $typed', 1),
    ('\nexit 0', '\nComplete-Player $playerExit $root\nexit $playerExit', 1),
)
# Shared functions this build has no use for. The ones Chinese-Player.ps1.in defines again are removed too.
UNUSED = ('Find-DiscImages', 'Get-DiscProblemText', 'Get-DiscRegion', 'Read-RequiredPath', 'Show-BackgroundsHint', 'Complete-PlayerSetup')

# The shared HD Backgrounds window with the words of chinese/Window-Text.ps1.
WINDOW_CHANGES = {
    'Scenery-Window.ps1': (
        ('<TextBlock x:Name="Links"', '<Button x:Name="InstallPack" HorizontalAlignment="Left" Margin="0,8,0,0"/>\n            <TextBlock x:Name="Links"', 1),
        ('$ctl.Rescan.Add_Click', """$installPack = $window.FindName('InstallPack')
$installPack.Content = Get-PackLabel
$installPack.ToolTip = Get-PackEnglishLabel
$installPack.Add_Click({ Start-PackDialog $window $ctl.Folder $ctl.Status })
$ctl.Rescan.Add_Click""", 1),
        ("$words = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'scenery-window-text.json') -Raw -Encoding UTF8 | ConvertFrom-Json",
         ". (Join-Path $PSScriptRoot 'Window-Text.ps1')\n$words = Get-WindowWords", 1),
        ('  $window.MaxHeight = ', '  Set-WindowFont $window\n  $window.MaxHeight = ', 1),
        ("{ 'partly on' } elseif ($state.state -ceq 'on') { 'on' } else { 'off' }",
         "{ Get-WindowText 'switchPartly' } elseif ($state.state -ceq 'on') { Get-WindowText 'switchOn' } else { Get-WindowText 'switchOff' }", 1),
        ('$ctl.Status.Text = $_.Exception.Message', '$ctl.Status.Text = Get-WindowProblem $_.Exception.Message', 2),
        ("'Could not show the thank-you card.'", "Get-WindowText 'cardFailed'", 1),
    ),
    'Scenery-Window-Model.ps1': (
        ("'Turn 4K mods off?' 'The 4K pack folder was not checked, so saving now turns your 4K mods off. Continue?'",
         "(Get-WindowText 'turnOffTitle') (Get-WindowText 'turnOffText')", 1),
        ("'Trust these exact versions?'", "(Get-WindowText 'consentAskAll')", 1),
        ("'Experimental modules'", "(Get-WindowText 'consentTitle')", 1),
        ("'Experimental module'", "(Get-WindowText 'consentTitle')", 1),
        # Get-WindowProblem finds these two by their English.
        ("throw 'Check the folder again before saving.'", "throw 'Check the folder again before saving.'", 1),
        ("throw 'A picture changed after the last check. Nothing was saved. Press Rescan, review the result, then Save.'",
         "throw 'A picture changed after the last check. Nothing was saved. Press Rescan, review the result, then Save.'", 1),
    ),
    'Scenery-Configuration.ps1': (
        ("'Checking the folder again will discard your unsaved selections. Continue?'", "(Get-WindowText 'discardText')", 1),
        ('"Unverified $($Row.id) can run Java code with your account\'s permissions. Compatibility is unknown." + $nl + $Row.sha256',
         "Get-WindowText 'consentJar' @($Row.id,$Row.sha256)", 1),
        ('"The pictures of $($Row.id) are not the versions checked with Player (a file is changed, missing or extra). The mod will load them. '
         'The game checks only names and sizes again at each start."', "Get-WindowText 'consentPictures' @($Row.id)", 1),
        ("'Trust this exact version and folder?'", "(Get-WindowText 'consentAskBoth')", 1),
        ("'Trust this exact folder?'", "(Get-WindowText 'consentAskFolder')", 1),
        ("'Trust this exact version?'", "(Get-WindowText 'consentAskJar')", 1),
        # The thank-you card. Its "[ Visit" line only marks where the buttons go. Consolas has no Chinese, so it is kept for the lettering.
        ("""~ * ~  T H A N K   Y O U  ~ * ~

The 4K backgrounds, title screen, menus, text and
dialogue boxes, chapter titles, markers, save point
glow, battle HUD and battle text are all the work of
qmqz, who made them and shared them with the community.

Endiness has never looked this good.
""", '@CARD@\n', 1),
        ('$text = ($art -replace "\\r?\\n","`r`n")',
         '$words = "~ * ~  $(Get-WindowText \'cardThanks\')  ~ * ~`r`n`r`n$(Get-WindowText \'cardText\')`r`n`r`n$(Get-WindowText \'cardPraise\')"\n'
         '  $text = ($art -replace "\\r?\\n","`r`n").Replace(\'  @CARD@\',$words)', 1),
        ('`r`n`r`nYour settings are saved. Open Play HD to start the game."', '`r`n`r`n$(Get-WindowText \'cardSaved\')"', 1),
        ("'Thank you, qmqz'", "Get-WindowText 'cardTitle'", 1),
        ('$form.Font = $font\n', '$form.Font = Get-FormFont 10.5\n', 1),
        ("'Visit qmqz on GitHub'", "(Get-WindowText 'cardVisit')", 1),
        ("'cardClose','Close'", "'cardClose',(Get-WindowText 'cardClose')", 1),
        ('$artLabel.Text = $art\n', '$artLabel.Font = $font\n  $artLabel.Text = ($art -split "`r`n")[0..4] -join "`r`n"\n', 1),
        ('$panel.Controls.Add($artLabel)\n', """$panel.Controls.Add($artLabel)
  $thanksLabel = [Windows.Forms.Label]::new()
  $thanksLabel.Name = 'cardThanks'
  $thanksLabel.AutoSize = $true
  $thanksLabel.UseMnemonic = $false
  $thanksLabel.Text = (($art -split "`r`n") | Select-Object -Skip 6) -join "`r`n"
  $thanksLabel.Margin = [Windows.Forms.Padding]::new(0,0,0,14)
  $panel.Controls.Add($thanksLabel)
""", 1),
        ('$visit.Add_Click({\n', "$noLink = Get-WindowText 'cardNoLink' @($url)\n  $visit.Add_Click({\n", 1),
        ('"Could not open the link. The address is $url"', '$noLink', 1),
        # The folder picker
        ('Pick(IntPtr parent)', 'Pick(IntPtr parent, string title)', 1),
        ('dlg.SetTitle("Choose the extracted 4K pack folder")', 'dlg.SetTitle(title)', 1),
        ('::Pick($Handle)', "::Pick($Handle,(Get-WindowText 'pickFolder'))", 1),
        ("'Choose the extracted 4K pack folder'", "Get-WindowText 'pickFolder'", 1),
    ),
}
LEFT_OUT_CHECK = '    $seen[$module.id] = $module.enabled\n'

LAUNCHER_CHANGES = (
    ('[Console]::Error.WriteLine("Dart Remaster HD Beta launcher failure: $($_.Exception.Message)")', 'Set-PlayerReason $_.Exception.Message', 1),
    ('$process = [Diagnostics.Process]::Start($start)\n'
     '      try { $process.WaitForExit(); $exitCode = $process.ExitCode } finally { $process.Dispose() }\n',
     "$exitCode = Invoke-PlayerJava $start $(if ($extract) { 'unpack' } elseif ($VerifyOnly) { 'check' } else { 'play' })\n", 1),
    ("@('-Dlod.discs=chinese')", "@('-Dlod.discs=chinese','-Dstdout.encoding=UTF-8','-Dstderr.encoding=UTF-8')", 1),
)


def read(path):
    return path.read_text(encoding='utf-8-sig').replace('\r\n', '\n')


def change(text, changes, what):
    for old, new, count in changes:
        require(text.count(old) == count if count else old in text, f'{what} changed near {old!r}')
        text = text.replace(old, new)
    return text


def functions(text):
    return re.findall(r'^function ([\w-]+)', text, re.M)


def without(text, names):
    for name in names:
        text, count = re.subn(rf'^function {name}\b(?:[^\n]*}}\n|.*?^}}\n)', '', text, flags=re.M | re.S)
        require(count == 1, f'Expected one shared function {name}, found {count}')
    return text


def add_start_tip(text):
    """The one-time 4K pack tip of the shared builder, with the texts of start-tip.json in place of its three lines."""
    stub = 'function Show-StartTip([string]$Root) { }'
    require(text.count(stub) == 1, 'The start tip hook is missing or repeated in the installer')
    tip = read(TOOL / 'Player-StartTip.ps1.in')
    tip = tip[tip.index('function Show-StartTip'):].rstrip()
    tip, count = re.subn(r"(?:    Write-Host '[^\n]+'\n){3}", ''.join(f"    Show-Player '{key}'\n" for key in ('startTip', 'startTipHow', 'startTipOnce')), tip)
    require(count == 1 and tip.count("Write-Host ''") == 2, 'The start tip changed')
    return text.replace(stub, tip.replace("Write-Host ''", 'Show-PlayerGap'))


def edit_manager(data):
    text = data.decode('utf-8').replace('\r\n', '\n')
    ours = read(CHINESE / 'Chinese-Player.ps1.in')
    texts = json.loads(read(CHINESE / 'player-text.json'))
    texts['text'].update(json.loads(read(CHINESE / 'start-tip.json')))
    texts = json.dumps(texts, ensure_ascii=False, indent=1)
    require("\n'@" not in texts, 'The player texts would end the script string')
    shared = set(functions(text))
    names = [name for name in functions(ours) if name in shared]
    text = without(text, sorted({*names, *UNUSED}))
    text = add_start_tip(change(text, MANAGER_CHANGES, 'Installer'))
    main = 'function Test-ManagedPath('
    require(text.count(main) == 1, 'Missing installer main part')
    text = text.replace(main, f"$playerTexts = @'\n{texts}\n'@ | ConvertFrom-Json\n" + read(CHINESE / 'Player-Text.ps1') + '\n' + ours + '\n' + main)
    require('SCUS' not in text and 'North American' not in text, 'The installer still names the North American discs')
    return BOM + text.encode('utf-8')


def edit_dispatcher(data):
    """Release-Manager.ps1 in the install folder, which finds the installed manager."""
    lines = json.loads(read(CHINESE / 'player-text.json'))['text']['dispatcherFailed']
    show = ''.join(f"  Write-Host '{line}'\n" for line in lines.values())
    old = '  [Console]::Error.WriteLine("LOD HD Player: $($_.Exception.Message)")\n  exit 2\n'
    # Without active.json, Setup is still working or never finished: the texts say so, and the technical reason adds nothing.
    # Exit 1 makes the .cmd file hold its window.
    return BOM + change(data.decode('utf-8').replace('\r\n', '\n'), ((old, show + '  if ($active) { Write-Host $_.Exception.Message }\n  exit 1\n', 1),), 'Dispatcher').encode('utf-8')


def edit_launcher(text):
    return BOM + change(text, LAUNCHER_CHANGES, 'Launcher').encode('utf-8')


def left_out():
    """The mods of the 4K pack this build does not offer (chinese/mods.json). Their texts say what then changes in the window, {} for nothing."""
    settings = json.loads(read(CHINESE / 'mods.json'))
    for name in settings['leaveOut']:
        require(name in settings['texts'], f'Say in chinese/mods.json what the window tells without {name}')
    return settings['leaveOut'], [settings['texts'][name] for name in settings['leaveOut']]


def scenery_seed():
    """The list of the mods. Everything in the window follows it: the switches, their numbers and "Turn on all verified"."""
    names, _ = left_out()
    seed = json.loads(read(TOOL / 'scenery-seed.json'))
    require(set(names) <= {module['id'] for module in seed['modules']}, 'chinese/mods.json leaves out an unknown mod')
    seed['modules'] = [module for module in seed['modules'] if module['id'] not in names]
    used = {module.get('box', module['category']) for module in seed['modules']}
    require({box['id'] for box in seed['boxes']} | {'background', 'interface', 'battle'} <= used,
            'A whole switch would be gone. Take it out of the setup page and the readme too, then change this check')
    return json.dumps(seed, indent=2).encode('utf-8') if names else (TOOL / 'scenery-seed.json').read_bytes()


def window_texts():
    """scenery-window-text.json of this build: both scripts, the English for the help panel, and the texts of scenery-window-extra.json."""
    shared = json.loads(read(TOOL / 'scenery-window-text.json'))
    result = {language: json.loads(read(CHINESE / f'scenery-window-text.{language}.json'))['window'] for language in ('zh', 'tw')}
    result['en'] = shared['window']
    result['en']['banner']['steps'][1] = '2.  Unzip outside Player or choose Download & Install.'
    parts = [('en', json.loads(read(CHINESE / 'scenery-window-en.json'))['switches'])]
    parts += [part for texts in left_out()[1] for part in texts.items()]
    changed = set()
    for language, switches in parts:
        for switch, texts in switches.items():
            for key, text in texts.items():
                require(key in result[language]['switches'][switch], f'Unknown window text: {switch} {key}')
                result[language]['switches'][switch][key] = text
    for texts in left_out()[1]:
        fields = {(switch, key) for switches in texts.values() for switch, entry in switches.items() for key in entry}
        require(not fields & changed, 'Two mods left out change the same text. Write one text for both')
        changed |= fields
    result.update(extra=json.loads(read(CHINESE / 'scenery-window-extra.json')), links=shared['links'])
    return json.dumps(result, ensure_ascii=False, indent=1).encode('utf-8')


def window_files():
    """The HD Backgrounds window: the shared scripts with this build's words, and the plain window for when it can't be shown."""
    require(sha(read(TOOL / 'Scenery-Configurator.ps1').encode('utf-8')) == CONFIGURATOR_SHA,
            'Scenery-Configurator.ps1 changed. Compare it with chinese/Scenery-Configurator.ps1')
    files = {name: change(read(TOOL / name), changes, name) for name, changes in WINDOW_CHANGES.items()}
    names, _ = left_out()
    if names:
        # An older version may have saved a mod that is no longer offered. It is passed over; the others keep working.
        skip = '    if ($module.id -cin @(' + ','.join(f"'{name}'" for name in names) + ')) { continue }\n'
        files['Scenery-Configuration.ps1'] = change(files['Scenery-Configuration.ps1'], ((LEFT_OUT_CHECK, skip + LEFT_OUT_CHECK, 1),), 'Saved mods')
    download = read(TOOL / 'Player-Download.ps1.in')
    # Include the shared transfer functions, without the updater's control-folder or console code.
    transfer = (download[:download.index('# The unfinished file')] +
                download[download.index('function Get-FileLength'):download.index('function Remove-PartialDownloads')] +
                download[download.index('function Get-ReleaseZipFolders'):download.index('function Find-ReleaseZip')] +
                download[download.index('function Wait-Download'):download.index('# ---- Progress')])
    files['Scenery-Pack.ps1'] = change(read(CHINESE / 'Scenery-Pack.ps1'),
                                       (('# @PACK_TRANSFER@', transfer, 1),), 'Pack download')
    files.update((name, read(CHINESE / name)) for name in ('Scenery-Configurator.ps1', 'Window-Text.ps1', 'Player-Text.ps1'))
    return {**{name: BOM + text.encode('utf-8') for name, text in files.items()},
            'pack.json': (CHINESE / 'pack.json').read_bytes(),
            'ExtractPack.java': (CHINESE / 'ExtractPack.java').read_bytes(),
            'scenery-seed.json': scenery_seed(), 'scenery-window-text.json': window_texts(),
            'player-text.json': read(CHINESE / 'player-text.json').encode('utf-8'),
            'Set up the 4K pack.html': (CHINESE / 'Set up the 4K pack.html').read_bytes()}


def wrapper(action):
    """The .cmd files. PowerShell shows its own messages and waits, so they only hold the window if it could not run."""
    lines = json.loads(read(CHINESE / 'player-text.json'))['text']['extractFirst']
    script = ('@echo off\n'
              'setlocal\n'
              # Opened from inside the ZIP, Windows extracts only this one file.
              'if not exist "%~dp0Release-Manager.ps1" goto missing\n'
              'set "PS51=%SystemRoot%\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"\n'
              'if defined PROCESSOR_ARCHITEW6432 set "PS51=%SystemRoot%\\SysNative\\WindowsPowerShell\\v1.0\\powershell.exe"\n')
    run = f'"%PS51%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Release-Manager.ps1" -Action {action} %*'
    if action in ('Uninstall', 'Update', 'PlayHD'):
        # End the batch context first: the manager may remove or replace this file while it runs. Uninstall always holds the
        # window here after a failure. The others wait by themselves, with exit code 2.
        hold = 'pause' if action == 'Uninstall' else '(if not errorlevel 2 pause)'
        script += f'(goto) 2>nul & {run} || ({hold} & "%ComSpec%" /d /c exit 2)\n'
    else:
        script += (f'{run}\n'
                   'set "PLAYER_EXIT=%ERRORLEVEL%"\n'
                   'if not "%PLAYER_EXIT%"=="0" if not "%PLAYER_EXIT%"=="2" pause\n'
                   'exit /b %PLAYER_EXIT%\n')
    script += ':missing\nchcp 65001 >nul\n' + ''.join(f'echo {line}\n' for line in lines.values()) + 'pause\nexit /b 1\n'
    return script.replace('\n', '\r\n').encode('utf-8')


def configure():
    """Make build_player_v014 write this build's commands. Also used by the test fixtures."""
    release.wrapper = wrapper
    release.UPDATE_SETTINGS = CHINESE / 'update-settings.json'
    release.installed_front = lambda: {'Release-Manager.ps1': edit_dispatcher((TOOL / 'Installed-Player.ps1').read_bytes()),
                                       **{name: wrapper(action) for name, action in release.ACTIONS.items()}}


def runtime_files():
    """The scripts this build adds to runtime/ or replaces there."""
    files = {name: (TOOL / name).read_bytes() for name in LAUNCHERS}
    files['Launch-HDRelease.ps1'] = edit_launcher(read(TOOL / 'Launch-HDRelease.ps1'))
    return {**files, **window_files()}


def project_notice(commit):
    """Takes the place of the note in the base ZIP, which names another engine."""
    return f'''LOD HD Player for the Simplified Chinese discs, version {VERSION}.
Unofficial, noncommercial fan project. Not connected with Sony, Severed Chains or the translators.
Engine commit: {commit}
Engine source: LOD-HD-Player-Chinese-v{VERSION}-engine-source.zip, offered with this download.
Based on Severed Chains 3.0.0. Licence: GNU AGPL v3, see upstream-LICENSE in this folder.
Players supply their own disc images. No original game data is included.
'''.encode('ascii')


def write(output, index, sources, base, version=VERSION, news=None):
    return release.write_release(output, index, sources, base, version, SUMMARY,
                                 readme='CHINESE-README.md', edit=edit_manager, news=news)


def build(jdk, base_path, output):
    pack = json.loads(read(CHINESE / 'pack.json'))
    require(re.fullmatch('[0-9a-f]{64}', pack['sha256'] or ''), 'Missing verified pack SHA-256')
    require(sha(base_path) == BASE_SHA, f'Expected the exact published {BASE_RELEASE} ZIP')
    require('severed_chains_windows' not in str(output.resolve()).casefold(), 'Refusing the protected installation')
    require(not release.git('status', '--porcelain'), 'Commit every change before packaging')
    commit = release.git('rev-parse', 'HEAD')
    configure()
    news = whats_new.read(CHINESE / 'whats-new.json', VERSION, release.update_settings()['languages'])
    jar = build_jar(jdk, commit)
    sources = {}

    with zipfile.ZipFile(base_path) as base:
        index = json.loads(base.read('distribution-index.json'))
        require(index['release'] == BASE_RELEASE, 'Unexpected base release')
        # Files outside runtime/ and state/ are the installed commands, which write_release adds again.
        rows = {row['path']: row for row in index['files'] if row['path'].startswith(('runtime/', 'state/'))}
        # write_release adds this release's copies of these.
        for path in ('runtime/commands/backgrounds.cmd.txt', 'runtime/Update-Check.ps1', 'runtime/Player-Window.ps1', 'runtime/Style.xaml'):
            del rows[path]

        def add(path, data):
            digest = sha(data)
            rows[path] = dict(path=path, bytes=len(data), kind='object', sha256=digest)
            sources[digest] = data

        lock = json.loads(base.read(release.object_name(rows['runtime/runtime-lock.json']['sha256'])))
        engine = lock['classpath'][0]
        require(engine['role'] == 'engine', 'Unexpected base runtime lock')
        del rows['runtime/' + engine['path']]
        name = f'lod-game-{commit}.jar'
        data = jar.read_bytes()
        with zipfile.ZipFile(jar) as engine_jar:
            for resource in RESOURCES:
                require(engine_jar.read(resource) == (REPO / 'src/main/resources' / resource).read_bytes(),
                        f'{resource} is not in the engine')
        engine.update(component=commit, file=name, path=name, bytes=len(data), sha256=sha(data))
        add('runtime/' + name, data)
        add('runtime/runtime-lock.json', json.dumps(lock, indent=2).encode('utf-8'))
        for path, data in runtime_files().items():
            add('runtime/' + path, data)
        add('runtime/notices/PROJECT.txt', project_notice(commit))
        for notice in ('font-OFL.txt', 'opencc-LICENSE.txt'):
            add(f'runtime/notices/chinese-{notice}', (REPO / 'src/main/resources/chinese' / notice).read_bytes())
        catalog = json.loads(CATALOG.read_bytes())
        for prefix, files in (('runtime/', catalog['assets']), ('state/', catalog['state_files'])):
            for path, digest in files.items():
                require(rows[prefix + path]['sha256'] == digest, f'Catalog file differs from the base: {path}')
        check_state_files(commit, catalog, rows,
                          lambda digest: sources[digest] if digest in sources else base.read(release.object_name(digest)))
        index.update(built_commit=commit, runtime_lock_sha256=rows['runtime/runtime-lock.json']['sha256'],
                     catalog_sha256=sha(CATALOG), files=list(rows.values()))
        package = write(output, index, sources, base, news=news)
    with zipfile.ZipFile(package) as bundle:
        index_size = bundle.getinfo('distribution-index.json').file_size
    if index_size > MAX_INDEX_BYTES:
        for written in (package, output / 'latest.json', output / 'SHA256SUMS.txt'):
            written.unlink(missing_ok=True)
        sys.exit(f'distribution-index.json is too large for the updaters ({index_size} bytes > {MAX_INDEX_BYTES})')
    source = output / f'LOD-HD-Player-Chinese-v{VERSION}-engine-source.zip'
    subprocess.run(['git', '-C', str(REPO), 'archive', '--format=zip', f'--output={source.resolve()}', commit,
                    '--', '.', *(f':(exclude){path}' for path in HELD)], check=True)
    with zipfile.ZipFile(source) as archive:
        require(not set(HELD) & set(archive.namelist()), 'The source ZIP contains files that are not ours to share')
    (output / 'SHA256SUMS.txt').write_text(''.join(f'{sha(path)}  {path.name}\n' for path in (package, output / 'latest.json', source)),
                                           encoding='ascii', newline='\n')
    return package


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('jdk', type=Path)
    parser.add_argument('base', type=Path)
    parser.add_argument('output', type=Path)
    arguments = parser.parse_args()
    package = build(arguments.jdk.resolve(), arguments.base, arguments.output)
    print(f'{package} ({package.stat().st_size:,} bytes)')
