# Player third-party source and notices

The packaged Player release contains the engine JAR and its pinned dependency classpath (89 bundled dependencies in `v0.1.8-beta`). Windows x64 Java 25 is separately supplied by the player.

- **Installed notices:** `runtime/notices` inside the installed Player folder carries upstream license and attribution texts and embedded third-party notices. Keep [LICENSE](LICENSE), [CREDITS](CREDITS), and `runtime/notices` with any copy.
- **SBOMs:** Deterministic CycloneDX 1.5 dependency inventories live under `tools/dependencies/` (`engine-runtime-sbom-v1.cdx.json`, `player-packaged-sbom-v1.cdx.json`, `studio-runtime-sbom-v1.cdx.json`, and `studio-packaged-sbom-v1.cdx.json`).
- **Corresponding source archives (`v0.1.6-beta` and later):** `v0.1.6-beta`, `v0.1.7-beta` and `v0.1.8-beta` on [Releases](https://github.com/daemon2007/LOD-HD-Player/releases) each attach the matching engine source archive (`LOD-HD-Player-<version>-engine-source.zip`) and the corresponding third-party source archive (`LOD-HD-Player-<version>-third-party-source.zip`, byte-identical across all three).

The historical `v0.1.0-beta` runtime dependency record remains available at the [`v0.1.0-beta` tag](https://github.com/daemon2007/LOD-HD-Player/blob/v0.1.0-beta/release-inputs/RUNTIME_DEPENDENCY_RECORD.json).

## FFmpeg source and relinking guidance

For FFmpeg use both the [Bytedeco 1.5.13 presets and build scripts](https://github.com/bytedeco/javacpp-presets/tree/1.5.13/ffmpeg) and the matching [FFmpeg release source](https://ffmpeg.org/releases/). Satisfy the source, notices, and replacement or relinking requirements applicable to the exact native build and linked components. [FFmpeg legal guidance](https://ffmpeg.org/legal.html)

## Chinese title menu

The words in `src/main/resources/chinese/title_menu.png` were drawn with [Noto Serif SC Bold](https://github.com/notofonts/noto-cjk/tree/main/Serif), SIL Open Font License 1.1, by `tools/lang/title_menu_zh.py`. The font itself is not included.

## Chinese font

The characters in `src/main/resources/chinese/font.png` were drawn with [LXGW WenKai GB Medium 1.530](https://github.com/lxgw/LxgwWenKaiGB) (落霞孤鹜文楷 GB), Copyright 2022-2026 LXGW and 2020 The Klee Project Authors, SIL Open Font License 1.1, by `tools/lang/chinese_font.py`. The picture is under the same licence, which is in `src/main/resources/chinese/font-OFL.txt` and, in the Chinese Player, `runtime/notices/chinese-font-OFL.txt`. The TrueType font itself is not included. "LXGW" and "落霞孤鹜" are reserved font names and are only used here to say where the characters come from.

## Local game-support prerequisites

The official game-support objects (`gfx/intro.mp4` and `patches/replacements/chester.tim`) are local prerequisites. Obtain them from [the official Severed Chains 3.0.0 distribution](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains/releases/tag/release-3.0.0). Original PS1 resources and player saves are supplied locally.
