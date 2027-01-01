"""python test_chinese_mirror.py <new folder> <JDK 25>. Only loopback requests."""
import json
import os
import time
import subprocess
import sys
from pathlib import Path

import test_folder
import test_update_console as console


def run(scratch, jdk, server):
    root, env, old, new, installed, _ = console.chinese_player(scratch, server, jdk)
    served = scratch / 'served'
    policy = served / 'mirror.txt'
    requests = served / 'mirror.log'
    manifest = json.loads((served / new / 'latest.json').read_bytes())
    asset = manifest['asset_name']
    control = root / '.hd-control/downloads'
    part = control / (manifest['sha256'] + '.partial')
    saved = control / 'accepted.json'

    def check(mode, *extra):
        policy.write_text(mode)
        result = subprocess.run(['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
                                 root / 'runtime/Update-Check.ps1', '-Installed', installed(), *extra],
                                capture_output=True, env=env, check=True, timeout=8)
        return result.stdout.decode().strip()

    def update(mode, answer=b'Y\r\n', success=True):
        policy.write_text(mode)
        result = subprocess.run(['cmd.exe', '/d', '/c', 'Update.cmd'], cwd=root, env=env,
                                input=answer, capture_output=True, timeout=90)
        if success:
            assert not result.returncode, result.stdout.decode('utf-8', 'replace')
        return result.stdout.decode('utf-8', 'replace')

    assert '/mirror/latest/latest.json|' in check('ok')
    assert requests.read_text().splitlines() == ['/mirror/latest/latest.json -']
    for mode in ('fail', 'timeout', 'redirect', 'oversize'):
        assert f'/releases/download/{new}/latest.json|' in check(mode), mode
    print('PASS shipped startup check: R2 first, failure, deadline, redirect and size fallback', flush=True)

    for mode in ('fail', 'timeout'):
        text = update(mode, b'N\r\n')
        assert new[1:] in text and installed().endswith(old), text
    print('PASS Update.cmd checks fall back on error and timeout', flush=True)

    # The manifest on the pinned host must still match the release and ZIP.
    path = served / new / 'latest.json'
    original = path.read_bytes()
    for key, value in [('tag', 'v9.9.9-beta'), ('asset_name', 'other.zip'),
                       ('download_url', 'https://example.invalid/asset.zip'), ('sha256', 'a' * 63)]:
        path.write_text(json.dumps(dict(manifest, **{key: value})))
        assert not check('ok'), key
    path.write_bytes(original)
    print('PASS mismatched identities and untrusted addresses refused', flush=True)

    (served / 'mode.txt').write_text('interrupt')
    update('ok', success=False)
    assert saved.is_file() and 0 < part.stat().st_size < manifest['bytes']
    assert f'/mirror/{new}/{asset} -' in requests.read_text()
    offset = part.stat().st_size
    # Two days later the mutable pointer has moved. Resume the saved tag only.
    for file in (part, saved):
        os.utime(file, (time.time() - 172800,) * 2)
    later = 'v9.9.9-beta'
    (served / 'latest.txt').write_text(later)
    (served / 'mode.txt').write_text('ok')
    assert f'/releases/download/{new}/latest.json|' in check('ok', '-AcceptedTag', new)
    requests.write_text('')
    path.write_text(json.dumps(dict(manifest, sha256='0' * 64)))
    update('ok', success=False)
    assert installed().endswith(old) and part.stat().st_size == offset
    path.write_bytes(original)
    (served / 'mode.txt').write_text('droponce')
    update('ok')
    lines = requests.read_text().splitlines()
    assert f'/mirror/{new}/{asset} bytes={offset}-' in lines, lines
    assert all(line.startswith(f'/mirror/{new}/') for line in lines), lines
    history = (served / 'log.txt').read_text().splitlines()
    assert len([line for line in history if line.startswith('droponce bytes=')]) == 2, history
    assert installed().endswith(new) and not part.exists() and not saved.exists()
    print('PASS pinned R2 resume, refused changed hash, GitHub continuation and post-upgrade cleanup')


if __name__ == '__main__':
    folder, java = map(lambda name: Path(name).resolve(), sys.argv[1:])
    test_folder.check(folder, java)
    (folder / 'served').mkdir(parents=True)
    process = subprocess.Popen([sys.executable, '-B', Path(__file__).with_name('update_server.py'), folder / 'served'],
                               stdout=subprocess.PIPE, text=True)
    try:
        run(folder, java, process)
    finally:
        process.kill()
        process.wait()
