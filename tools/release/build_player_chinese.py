"""Build the experimental LOD HD Player package for the Chinese fan-translated discs.

The base is the exact published Player v0.1.8 ZIP. The engine is a clean offline build of HEAD. The installer is the
normal one, changed to take the Chinese discs, install to its own folder under its own identity, and never update.

    python -I build_player_chinese.py <Windows x64 Java 25 folder> <v0.1.8 ZIP> <new output folder>
"""
import argparse
import json
import subprocess
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_player_v014 as release
from build_player_v013 import CATALOG, REPO, TOOL, require, sha
from build_player_v018 import LAUNCHERS
from stage_player_v016 import build_jar

BASE_SHA = '3e7325ae4a7d9e33348c3888e6eef8d2f51d7ebdc7baa230e4b9b1dfd8f5bfc0'
BASE_RELEASE = 'sc-hd-player-v0.1.8-beta'
VERSION = '0.0.3-beta'
# Setup takes these from the player's own Severed Chains 3.0.0 folder.
HELD = ('gfx/intro.mp4', 'patches/replacements/chester.tim')
NAME = 'sc-hd-player-chinese'
TITLE_MENU = 'chinese/title_menu.png'
MANAGER_CHANGES = (
    ("'LOD HD Player'),", "'LOD HD Player Chinese'),", 1),
    ("@('SCUS94491','SCUS94584','SCUS94585','SCUS94586')", "@('SCPS10119','SCPS10120','SCPS10121','SCPS10122')", 1),
    ("'Uninstall.cmd','Update.cmd')", "'Uninstall.cmd')", 1),
    ('^sc-hd-player-v', '^sc-hd-player-chinese-v', 2),
    # The discs usually sit in a folder each.
    ("-LiteralPath $folderPath -File -Filter '*.bin'", "-LiteralPath $folderPath -File -Recurse -Filter '*.bin'", 1),
    ('$Index.runtime_lock_sha256 @Mode', '$Index.runtime_lock_sha256 -ChineseDiscs @Mode', 1),
    # An uninstalled normal Player keeps its saves, so its folder must not be reused, and the other way round.
    ("'sc-hd-player-uninstalled-v1'", "'sc-hd-player-chinese-uninstalled-v1'", 1),
    ('  if ($identity -cne $uninstalledIdentity) { [void]',
     "  if ($identity -cnotmatch '^sc-hd-player-chinese-') { throw 'This folder belongs to the normal LOD HD Player. Choose another folder.' }\n"
     '  if ($identity -cne $uninstalledIdentity) { [void]', 1),
    # Refuse other data before anything is installed.
    ("-cne '5') { throw 'An extraction version-5 files folder is required.' }\n",
     "-cne '5') { throw 'An extraction version-5 files folder is required.' }\n"
     "      if (!(Test-ChineseFiles $RetailFiles)) { throw 'These files are not from the Chinese discs. Choose your four BIN images instead.' }\n", 1),
    (".Trim() -ceq '5'\n", ".Trim() -ceq '5' -and (Test-ChineseFiles $suggestedFiles)\n", 1),
    ('function Initialize-PlayerSetup(',
     "function Test-ChineseFiles([string]$Files) {\n"
     "  $region = Join-Path $Files 'disc-region'\n"
     "  return [IO.File]::Exists($region) -and [IO.File]::ReadAllText($region).Trim() -ceq 'scps-10119-zh-v1'\n"
     "}\n\nfunction Initialize-PlayerSetup(", 1),
    # Saves and updates belong to the normal Player.
    ('      if (!$receipt) { Import-LegacySaves $root $control }\n', '', 1),
    ("    'Update' {\n", "    'Update' {\n      throw 'This experimental package has no updates.'\n", 1),
    ('NTSC-U', 'Chinese', None),
)


def edit_manager(data):
    text = data.decode('utf-8').replace('\r\n', '\n')
    for old, new, count in MANAGER_CHANGES:
        require(text.count(old) == count if count else old in text, f'Installer changed near {old!r}')
        text = text.replace(old, new)
    return text.encode('utf-8')


def build(jdk, base_path, output):
    require(sha(base_path) == BASE_SHA, f'Expected the exact published {BASE_RELEASE} ZIP')
    require('severed_chains_windows' not in str(output.resolve()).casefold(), 'Refusing the protected installation')
    require(not release.git('status', '--porcelain'), 'Commit every change before packaging')
    commit = release.git('rev-parse', 'HEAD')
    jar = build_jar(jdk, commit)
    release.ACTIONS = {name: action for name, action in release.ACTIONS.items() if action != 'Update'}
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
            require(engine_jar.read(TITLE_MENU) == (REPO / 'src/main/resources' / TITLE_MENU).read_bytes(),
                    'The Chinese title menu is not in the engine')
        engine.update(component=commit, file=name, path=name, bytes=len(data), sha256=sha(data))
        add('runtime/' + name, data)
        add('runtime/runtime-lock.json', json.dumps(lock, indent=2).encode('utf-8'))
        for launcher in LAUNCHERS:
            add('runtime/' + launcher, (TOOL / launcher).read_bytes())
        index.update(built_commit=commit, runtime_lock_sha256=rows['runtime/runtime-lock.json']['sha256'],
                     catalog_sha256=sha(CATALOG), files=list(rows.values()))
        package = release.write_release(output, index, sources, base, VERSION, '', name=NAME,
                                        title='LOD-HD-Player-Chinese', readme='CHINESE-README.md', edit=edit_manager)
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
