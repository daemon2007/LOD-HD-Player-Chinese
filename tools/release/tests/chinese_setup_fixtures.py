"""Small offline fixtures for Test-ChineseSetup.ps1.

Releases with the real installer and launcher and a tiny stand-in for the engine: media-new from this code, media-0.0.4
and media-0.0.5 from the code of those releases (commits in OLD, so this needs the full Git history), and media-english,
the normal Player from this code.
The disc images are fake: only the header Setup reads.
"""
import argparse
import hashlib
import io
import json
import subprocess
import sys
import tarfile
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
OLD = {'0.0.4': '0716af8c8dc37b0260da387c68654c70b9b84a44', '0.0.5': 'b4a9cedb962520400a3eef8d6e0ed3b705d856a7'}
VOLUMES = ('SCPS10119', 'SCPS10120', 'SCPS10121', 'SCPS10122')
INTRO, CHESTER = b'locally supplied intro', b'locally supplied picture'

EXTRACTION = r'''package legend.game.release;
import java.nio.file.*;
import java.util.Base64;
public class ReleaseExtraction {
  public static void main(String[] args) throws Exception {
    Path out = Path.of(new String(Base64.getDecoder().decode(args[0]), "UTF-8"));
    Path pid = System.getenv("LODTEST_PID") == null ? null : Path.of(System.getenv("LODTEST_PID"));
    if(pid != null) Files.writeString(pid, "" + ProcessHandle.current().pid());
    for(int i = 1; i < args.length; i++) System.out.println("disc " + new String(Base64.getDecoder().decode(args[i]), "UTF-8"));
    System.out.println("12:00:00.000 [main Unpacker:1] \u001b[33mWARN \u001b[m: \u4e2d\u6587 log line");
    System.out.println("[VERBOSE] Received string \"{\"cmd\":\"DISPATCH\",\"data\":{\"user\":{\"username\":\"SECRETUSER\",\"id\":\"123456789012345678\"}}}\" at state CONNECTED");
    System.out.println("{\"evt\":\"READY\",\"global_name\":\"SECRETUSER\"}");
    int lines = Integer.parseInt(System.getenv().getOrDefault("LODTEST_LINES", "50"));
    for(int i = 0; i < lines; i++) System.out.println("20:55:55.081 [Hardware org.legendofdragoon.scripting.Assembler:42] WARN: line " + i);
    Thread.sleep(Long.parseLong(System.getenv().getOrDefault("LODTEST_SLEEP", "0")));
    if("1".equals(System.getenv("LODTEST_FAIL"))) throw new java.io.IOException("The extracted files don't match the tested v1.0 Chinese discs (text abc).");
    if("2".equals(System.getenv("LODTEST_FAIL"))) throw new java.io.IOException("Expected 113406 extracted files, found 113405. To fix this, run Uninstall (your saves are kept)");
    Files.createDirectories(out.resolve("files"));
    Files.writeString(out.resolve("files/version"), "5");
    Files.writeString(out.resolve("files/disc-region"), "scps-10119-zh-v1\n");
  }
}
'''
RUNTIME = r'''package legend.game.release;
import java.nio.file.*;
import java.util.Base64;
public class ReleaseRuntime {
  public static void main(String[] args) throws Exception {
    String mode = System.getenv().getOrDefault("LODTEST_GAME", "");
    Path files = Path.of(new String(Base64.getDecoder().decode(args[2]), "UTF-8"));
    System.out.println("Verifying original game resources... " + System.getProperty("lod.discs"));
    if(mode.equals("damaged")) {
      System.err.println("Fixture preflight failure: characters is damaged (x). To fix this, run Uninstall (your saves are kept), delete the extracted data folder.");
      System.exit(2);
    }
    if(!Files.exists(files.resolve("version"))) System.exit(2);
    if(args.length == 5) return;
    System.out.println("[VERBOSE] Received string \"{\"cmd\":\"DISPATCH\",\"data\":{\"user\":{\"username\":\"SECRETUSER\"}}}\" at state CONNECTED");
    // The user's folder in the forms a program may print it, and Discord lines the filter could miss.
    String home = System.getenv("USERPROFILE");
    System.out.println("raw " + home);
    System.out.println("slashes " + home.replace('\\', '/'));
    System.out.println("json {\"path\":\"" + home.replace("\\", "\\\\") + "\\\\x\"}");
    System.out.println("spaces " + Path.of(home).toUri());
    System.err.println("encoded " + Path.of(home).toUri().toASCIIString());
    System.err.println("lower " + Path.of(home).toUri().toASCIIString().toLowerCase());
    System.out.println("temp " + System.getProperty("java.io.tmpdir"));
    System.out.println("\u001b[36m[INFO] Connected as SECRETUSER\u001b[0m");
    System.out.println("  \"username\": \"SECRETUSER\",");
    System.out.println("  \"Avatar\" : \"SECRETUSER\",");
    System.out.println("{\\\"email\\\":\\\"SECRETUSER\\\"}");
    if(mode.equals("fail")) System.exit(3);
    if(mode.equals("flood")) {
      // Standard output never pauses until all of standard error has been taken.
      Thread errors = new Thread(() -> { for(int i = 0; i < 20000; i++) System.err.println("err " + i + " " + "x".repeat(60)); });
      errors.start();
      long end = System.nanoTime() + 60_000_000_000L;
      int count = 0;
      while(count < 20000 || errors.isAlive() && System.nanoTime() < end) System.out.println("out " + count++);
      boolean blocked = errors.isAlive();
      System.out.println("out total " + count);
      Runtime.getRuntime().halt(blocked ? 9 : 7);
    }
    var frame = new java.awt.Frame("Fixture game");
    frame.setSize(320, 200);
    frame.setVisible(true);
    Thread.sleep(Long.parseLong(System.getenv().getOrDefault("LODTEST_SLEEP", "3000")));
    System.exit(mode.equals("crash") ? 1 : 0);
  }
}
'''


def digest(data):
    return hashlib.sha256(data).hexdigest()


def image(volume, sector=2352, skip=24, system='PLAYSTATION'):
    header = bytearray(72)
    header[0], header[1:6], header[6] = 1, b'CD001', 1
    header[8:40] = system.encode('ascii').ljust(32)
    header[40:72] = volume.encode('ascii').ljust(32)
    data = bytearray(sector * 18)
    data[16 * sector + skip:16 * sector + skip + 72] = header
    return bytes(data)


def put(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def engine(output, jdk):
    source, classes = output / 'engine-src', output / 'engine-classes'
    put(source / 'ReleaseExtraction.java', EXTRACTION.encode('utf-8'))
    put(source / 'ReleaseRuntime.java', RUNTIME.encode('utf-8'))
    inspect = HERE.parents[2] / 'src/main/java/legend/game/release/SceneryInspect.java'
    subprocess.run([str(jdk / 'bin/javac.exe'), '-encoding', 'UTF-8', '-proc:none', '-d', str(classes),
                    str(source / 'ReleaseExtraction.java'), str(source / 'ReleaseRuntime.java'), str(inspect)], check=True)
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, 'w') as jar:
        for path in sorted(classes.rglob('*.class')):
            jar.write(path, path.relative_to(classes).as_posix())
    return buffer.getvalue()


def initial_files(jar):
    empty = io.BytesIO()
    with zipfile.ZipFile(empty, 'w') as archive:
        archive.writestr('empty.txt', '')
    library = empty.getvalue()
    lock = dict(schema='sc-hd-m3-2b-runtime-lock-v1', arch='windows-x64', java_feature=25, classpath=[
        dict(role='engine', path='lod-game-' + '0' * 40 + '.jar', sha256=digest(jar), bytes=len(jar)),
        dict(role='runtime', path='lib/fixture.jar', sha256=digest(library), bytes=len(library))])
    return {
        'runtime/lod-game-' + '0' * 40 + '.jar': jar,
        'runtime/lib/fixture.jar': library,
        'runtime/runtime-lock.json': json.dumps(lock).encode('utf-8'),
        'state/.hd-state-v1': b'sc-hd-m3-2b',
        'state/gfx/intro.mp4': INTRO,
        'state/patches/replacements/chester.tim': CHESTER,
        'state/log4j2.xml': b'packaged logging',
    }


def release(files, launchers, output, name, version, write):
    files = dict(files, **{'runtime/' + name: data for name, data in launchers.items()})
    local = {'state/gfx/intro.mp4', 'state/patches/replacements/chester.tim'}
    rows = [dict(path=path, bytes=len(data), sha256=digest(data), kind='local' if path in local else 'object')
            for path, data in files.items()]
    index = dict(schema='sc-hd-content-addressed-v1', runtime_lock_sha256=digest(files['runtime/runtime-lock.json']), files=rows)
    asset = write(output / ('zip-' + name), index, {digest(data): data for data in files.values()}, version)
    with zipfile.ZipFile(asset) as bundle:
        bundle.extractall(output / ('media-' + name))


def new_release(output, jdk):
    sys.path.insert(0, str(HERE.parent))
    import build_player_chinese as chinese
    chinese.configure()
    release(initial_files(engine(output, jdk)), chinese.runtime_files(), output, 'new', chinese.VERSION,
            lambda folder, index, sources, number: chinese.write(folder, index, sources, None, number))


def english_release(output, jdk):
    sys.path.insert(0, str(HERE.parent))
    import build_player_v019 as player
    release(initial_files(engine(output, jdk)), {name: (HERE.parent / name).read_bytes() for name in player.LAUNCHERS},
            output, 'english', player.VERSION,
            lambda folder, index, sources, number: player.release.write_release(folder, index, sources, None, number, ''))


def old_release(output, jdk, version):
    archive = subprocess.run(['git', '-C', str(HERE.parent), 'archive', '--format=tar', OLD[version], '.'], check=True, capture_output=True).stdout
    # REPO is two folders above the tools, and the catalog is read from there.
    tool = output / f'old-{version}/tools/release'
    tool.mkdir(parents=True)
    tarfile.open(fileobj=io.BytesIO(archive)).extractall(tool, filter='data')
    sys.path.insert(0, str(tool))
    import build_player_chinese as chinese
    builder = chinese.release
    if version == '0.0.4':
        builder.ACTIONS = {name: action for name, action in builder.ACTIONS.items() if action != 'Update'}
        launchers = {name: (tool / name).read_bytes() for name in chinese.LAUNCHERS}
    else:
        chinese.configure()
        launchers = chinese.runtime_files()
    release(initial_files(engine(output, jdk)), launchers, output, version, version + '-beta',
            lambda folder, index, sources, number: builder.write_release(
                folder, index, sources, None, number, '', name=chinese.NAME, title='LOD-HD-Player-Chinese',
                readme='CHINESE-README.md', edit=chinese.edit_manager))


def folders(output):
    for number, volume in enumerate(VOLUMES, 1):
        put(output / f'discs/one folder/Disc {number}.bin', image(volume))
        put(output / f'discs/subfolders/CD{number}/game.bin', image(volume))
        put(output / f'discs/twice/a{number}.bin', image(volume))
        put(output / f'discs/american/disc{number}.bin', image(('SCUS94491', 'SCUS94584', 'SCUS94585', 'SCUS94586')[number - 1]))
        put(output / f'discs/iso/disc{number}.iso', image(volume, 2048, 0))
        put(output / f'discs/converted/disc{number}.bin', image(volume, 2048, 0))
        if number < 4:
            put(output / f'discs/three/disc{number}.bin', image(volume))
    put(output / 'discs/twice/copy.bin', image(VOLUMES[0]))
    put(output / 'discs/one folder/Disc 1 (Track 02).bin', bytes(50000))
    for name, intro in (('good', INTRO), ('wrong', b'another intro file!!!!'), ('missing', None)):
        put(output / f'support/{name}/patches/replacements/chester.tim', CHESTER)
        put(output / f'support/{name}/gfx/other.txt', b'x')
        if intro:
            put(output / f'support/{name}/gfx/intro.mp4', intro)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output', type=Path)
    parser.add_argument('jdk', type=Path)
    # A process of its own for each: they load different versions of the same modules.
    parser.add_argument('release', choices=('new', 'english', *OLD))
    arguments = parser.parse_args()
    if arguments.release in OLD:
        old_release(arguments.output, arguments.jdk, arguments.release)
    elif arguments.release == 'english':
        english_release(arguments.output, arguments.jdk)
    else:
        new_release(arguments.output, arguments.jdk)
        folders(arguments.output)
