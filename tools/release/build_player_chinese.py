"""Build the experimental LOD HD Player package for the Chinese fan-translated discs.

The base is an exact published Player ZIP. The engine is a clean offline build of HEAD. The installer is the normal one,
changed to take the Chinese discs, install to its own folder under its own identity, never update, and talk to players in
Chinese and English. The texts are in chinese/player-text.json and the questions in chinese/Chinese-Player.ps1.in.

    python -I build_player_chinese.py <Windows x64 Java 25 folder> <v0.1.9 ZIP> <new output folder>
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
from build_player_v013 import CATALOG, REPO, TOOL, require, sha
from build_player_v019 import LAUNCHERS, check_state_files
from stage_player_v016 import build_jar

BASE_SHA = '49710099511ba8f512232bd81d22f84e06b5b3fd31f524e474fc310edf68d5cd'
BASE_RELEASE = 'sc-hd-player-v0.1.9-beta'
VERSION = '0.1.9-beta'
# Setup takes these from the player's own Severed Chains 3.0.0 folder.
HELD = ('gfx/intro.mp4', 'patches/replacements/chester.tim')
NAME = 'sc-hd-player-chinese'
# Pictures drawn for this build and the licence of the font one of them was drawn with
RESOURCES = ('chinese/title_menu.png', 'chinese/font.png', 'chinese/font-OFL.txt')
CHINESE = TOOL / 'chinese'
BOM = b'\xef\xbb\xbf'  # Windows PowerShell 5.1 reads scripts in the system code page without it.
SCENERY_TOOLS = "'Scenery-Configuration.ps1','scenery-seed.json','Scenery-Configurator.ps1'"
# The shared window this build's own HD Backgrounds window was written from. If it changes, compare both, then update this.
CONFIGURATOR_SHA = '452cd37e73e3954363ef4f5e9f8dedd91f38c05c8613f230f42490f6fe2ec24b'

MANAGER_CHANGES = (
    ("'LOD HD Player'),", "'LOD HD Player Chinese'),", 1),
    ("@('SCUS94491','SCUS94584','SCUS94585','SCUS94586')", "@('SCPS10119','SCPS10120','SCPS10121','SCPS10122')", 1),
    ("@{ SCUS94491='Disc 1'; SCUS94584='Disc 2'; SCUS94585='Disc 3'; SCUS94586='Disc 4' }",
     "@{ SCPS10119='Disc 1'; SCPS10120='Disc 2'; SCPS10121='Disc 3'; SCPS10122='Disc 4' }", 1),
    ("'Uninstall.cmd','Update.cmd')", "'Uninstall.cmd')", 1),
    ('^sc-hd-player-v', '^sc-hd-player-chinese-v', 2),
    ("'sc-hd-player-'.Length", "'sc-hd-player-chinese-'.Length", 2),
    # An uninstalled normal Player keeps its saves, so its folder must not be reused, and the other way round.
    ("'sc-hd-player-uninstalled-v1'", "'sc-hd-player-chinese-uninstalled-v1'", 1),
    ('  if ($identity -cne $uninstalledIdentity) {\n    try {',
     "  if ($identity -cnotmatch '^sc-hd-player-chinese-') { throw 'This folder belongs to the normal LOD HD Player. Choose another folder.' }\n"
     '  if ($identity -cne $uninstalledIdentity) {\n    try {', 1),
    # Saves of the normal Player are never offered, only those of an unfinished older install of this build.
    ("$candidates = @('LOD HD Player Beta 0.1.3','LOD HD Player Beta 0.1.2','LOD HD Player Beta')", '$candidates = @()', 1),
    ("    'Update' {\n", "    'Update' {\n      throw 'This experimental package has no updates.'\n", 1),
    ('NTSC-U', 'Chinese', None),
    # The hooks for chinese/Chinese-Player.ps1.in.
    ('  $media = Get-Ordinary $PSScriptRoot\n',
     '  Start-Player\n  $media = Get-Ordinary $PSScriptRoot\n'
     "  if (!$PSBoundParameters.ContainsKey('InstallRoot')) { $InstallRoot = Select-InstallRoot $InstallRoot $media }\n", 1),
    (f'foreach ($tool in {SCENERY_TOOLS})', f"foreach ($tool in {SCENERY_TOOLS},'Player-Text.ps1','player-text.json')", 1),
    ("      & (Get-Member $root 'runtime/Scenery-Configurator.ps1')",
     "      Set-PlayerWindow $true\n      & (Get-Member $root 'runtime/Scenery-Configurator.ps1')", 1),
    ('$zip = $null\n$mediaStream = $null\n', '$playerExit = 0\n$zip = $null\n$mediaStream = $null\n', 1),
    ('  [Console]::Error.WriteLine("LOD HD Player: $($_.Exception.Message)")\n  exit 2\n}',
     '  $playerExit = 2\n  Show-PlayerFailure $_\n}', 1),
    ("if ($Action -eq 'Setup') { Show-BackgroundsHint $index $root }\nexit 0", 'Complete-Player $playerExit $root\nexit $playerExit', 1),
)
# Shared functions this build has no use for. The ones Chinese-Player.ps1.in defines again are removed too.
UNUSED = ('Find-DiscImages', 'Get-DiscProblemText', 'Get-DiscRegion', 'Read-RequiredPath', 'Show-BackgroundsHint')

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
        text, count = re.subn(rf'^function {name}\b.*?^}}\n', '', text, flags=re.M | re.S)
        require(count == 1, f'Expected one shared function {name}, found {count}')
    return text


def edit_manager(data):
    text = data.decode('utf-8').replace('\r\n', '\n')
    ours = read(CHINESE / 'Chinese-Player.ps1.in')
    texts = json.dumps(json.loads(read(CHINESE / 'player-text.json')), ensure_ascii=False, indent=1)
    require("\n'@" not in texts, 'The player texts would end the script string')
    shared = set(functions(text))
    names = [name for name in functions(ours) if name in shared]
    text = without(text, sorted({*names, *UNUSED}))
    text = change(text, MANAGER_CHANGES, 'Installer')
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


def configurator():
    shared = read(TOOL / 'Scenery-Configurator.ps1')
    require(sha(shared.encode('utf-8')) == CONFIGURATOR_SHA, 'Scenery-Configurator.ps1 changed. Compare it with chinese/Scenery-Configurator.ps1.in')
    picker = shared[shared.index('function Select-PackFolder'):shared.index('$folder.Add_TextChanged')]
    title = "(Join-Text 'bgPick' @() ' / ')"
    picker = change(picker, (('Pick(IntPtr parent)', 'Pick(IntPtr parent, string title)', 1),
                             ('dlg.SetTitle("Choose the extracted 4K pack folder")', 'dlg.SetTitle(title)', 1),
                             ('::Pick($form.Handle)', f'::Pick($form.Handle,{title})', 1),
                             ("'Choose the extracted 4K pack folder'", title, 1)), 'Folder picker')
    return BOM + change(read(CHINESE / 'Scenery-Configurator.ps1.in'), (('@PACK_PICKER@\n', picker, 1),), 'HD Backgrounds window').encode('utf-8')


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
    if action == 'Uninstall':
        # End the batch context before the manager removes this file.
        script += f'(goto) 2>nul & {run} || (pause & "%ComSpec%" /d /c exit 2)\n'
    else:
        script += (f'{run}\n'
                   'set "PLAYER_EXIT=%ERRORLEVEL%"\n'
                   'if not "%PLAYER_EXIT%"=="0" if not "%PLAYER_EXIT%"=="2" pause\n'
                   'exit /b %PLAYER_EXIT%\n')
    script += ':missing\nchcp 65001 >nul\n' + ''.join(f'echo {line}\n' for line in lines.values()) + 'pause\nexit /b 1\n'
    return script.replace('\n', '\r\n').encode('utf-8')


def configure():
    """Make build_player_v014 write this build's commands. Also used by the test fixtures."""
    release.ACTIONS = {name: action for name, action in release.ACTIONS.items() if action != 'Update'}
    release.wrapper = wrapper
    release.installed_front = lambda: {'Release-Manager.ps1': edit_dispatcher((TOOL / 'Installed-Player.ps1').read_bytes()),
                                       **{name: wrapper(action) for name, action in release.ACTIONS.items()}}


def runtime_files():
    """The scripts this build adds to runtime/ or replaces there."""
    files = {name: (TOOL / name).read_bytes() for name in LAUNCHERS}
    files['Launch-HDRelease.ps1'] = edit_launcher(read(TOOL / 'Launch-HDRelease.ps1'))
    files['Scenery-Configurator.ps1'] = configurator()
    files['Player-Text.ps1'] = BOM + read(CHINESE / 'Player-Text.ps1').encode('utf-8')
    files['player-text.json'] = read(CHINESE / 'player-text.json').encode('utf-8')
    return files


def write(output, index, sources, base, version=VERSION):
    return release.write_release(output, index, sources, base, version, '', name=NAME,
                                 title='LOD-HD-Player-Chinese', readme='CHINESE-README.md', edit=edit_manager)


def build(jdk, base_path, output):
    require(sha(base_path) == BASE_SHA, f'Expected the exact published {BASE_RELEASE} ZIP')
    require('severed_chains_windows' not in str(output.resolve()).casefold(), 'Refusing the protected installation')
    require(not release.git('status', '--porcelain'), 'Commit every change before packaging')
    commit = release.git('rev-parse', 'HEAD')
    jar = build_jar(jdk, commit)
    configure()
    sources = {}

    with zipfile.ZipFile(base_path) as base:
        index = json.loads(base.read('distribution-index.json'))
        require(index['release'] == BASE_RELEASE, 'Unexpected base release')
        # Files outside runtime/ and state/ are the installed commands, which write_release adds again.
        rows = {row['path']: row for row in index['files'] if row['path'].startswith(('runtime/', 'state/'))}
        del rows['runtime/commands/backgrounds.cmd.txt']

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
        add('runtime/notices/chinese-font-OFL.txt', (REPO / 'src/main/resources/chinese/font-OFL.txt').read_bytes())
        catalog = json.loads(CATALOG.read_bytes())
        for prefix, files in (('runtime/', catalog['assets']), ('state/', catalog['state_files'])):
            for path, digest in files.items():
                require(rows[prefix + path]['sha256'] == digest, f'Catalog file differs from the base: {path}')
        check_state_files(commit, catalog, rows,
                          lambda digest: sources[digest] if digest in sources else base.read(release.object_name(digest)))
        index.update(built_commit=commit, runtime_lock_sha256=rows['runtime/runtime-lock.json']['sha256'],
                     catalog_sha256=sha(CATALOG), files=list(rows.values()))
        package = write(output, index, sources, base)
    (output / 'latest.json').unlink()  # Never offered as an update.
    source = output / f'LOD-HD-Player-Chinese-v{VERSION}-engine-source.zip'
    subprocess.run(['git', '-C', str(REPO), 'archive', '--format=zip', f'--output={source.resolve()}', commit,
                    '--', '.', *(f':(exclude){path}' for path in HELD)], check=True)
    with zipfile.ZipFile(source) as archive:
        require(not set(HELD) & set(archive.namelist()), 'The source ZIP contains files that are not ours to share')
    (output / 'SHA256SUMS.txt').write_text(''.join(f'{sha(path)}  {path.name}\n' for path in (package, source)),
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
