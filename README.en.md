<div align="center">

<a href="README.md">简体中文</a> &nbsp;|&nbsp; <b>English</b>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/chinese/banner-dark-en.jpg" />
  <source media="(prefers-color-scheme: light)" srcset="assets/chinese/banner-light-en.jpg" />
  <img alt="LOD HD Player, Chinese edition" src="assets/chinese/banner-dark-en.jpg" width="100%" />
</picture>

<sub><b>Windows 10/11 64-bit</b> &nbsp;·&nbsp; Built on <a href="https://github.com/Legend-of-Dragoon-Modding/Severed-Chains">Severed Chains 3.0.0</a> &nbsp;·&nbsp; <b>v0.3.4 beta</b> &nbsp;·&nbsp; <a href="LICENSE">AGPL-3.0</a> &nbsp;·&nbsp; <a href="https://daemon2007.github.io/LOD-HD-Player/">Project website</a></sub><br />
<sub>An unofficial, noncommercial fan project. No game data is included. Use your own disc images of the Chinese fan translation.</sub>

### [Download the Chinese version v0.3.4-beta (Windows)](https://github.com/daemon2007/LOD-HD-Player-Chinese/releases/download/v0.3.4-beta/LOD-HD-Player-Chinese-v0.3.4-beta-win64.zip)

<sub>China direct mirror (Cloudflare R2, no VPN or login): <a href="https://pub-b1c968718af347a89989248d61d26fdb.r2.dev/releases/latest/LOD-HD-Player-Chinese-win64.zip">Latest Windows ZIP</a> &nbsp;·&nbsp; <a href="https://pub-b1c968718af347a89989248d61d26fdb.r2.dev/releases/v0.3.4-beta/SHA256SUMS.txt">v0.3.4-beta SHA256SUMS.txt</a></sub>

</div>

> [!WARNING]
> **This is an unofficial beta, and nobody has played it from start to finish.** Save often. Report problems [here](https://github.com/daemon2007/LOD-HD-Player-Chinese/issues), not to Severed Chains or the translators.

> [!IMPORTANT]
> **Already on v0.3.2-beta or v0.3.3-beta?** Run `Update.cmd`. **On v0.2.1-beta through v0.3.1-beta?** Update with one click when `Play HD` prompts you, or open `Update` (saves are backed up automatically and existing extracted files are repaired automatically). If you have 0.1.9 or older, download the new ZIP above, extract all of it to a new folder and run its `Setup` once. Keep your current installation in place. The update keeps your saves and needs no disc images. If the update was interrupted, run `Setup` from the new ZIP again.

## China Direct Download Mirror (Cloudflare R2)

Players who have trouble reaching GitHub Releases can download the **latest Chinese version** directly from the Cloudflare R2 mirror below — **no VPN or login required**:

- **Latest Windows ZIP (~1.15 GB):** [Latest Windows ZIP](https://pub-b1c968718af347a89989248d61d26fdb.r2.dev/releases/latest/LOD-HD-Player-Chinese-win64.zip)
- **v0.3.4-beta Windows ZIP:** [LOD-HD-Player-Chinese-v0.3.4-beta-win64.zip](https://pub-b1c968718af347a89989248d61d26fdb.r2.dev/releases/v0.3.4-beta/LOD-HD-Player-Chinese-v0.3.4-beta-win64.zip)
- **v0.3.4-beta SHA-256 checksums:** [SHA256SUMS.txt](https://pub-b1c968718af347a89989248d61d26fdb.r2.dev/releases/v0.3.4-beta/SHA256SUMS.txt)

Use the v0.3.4-beta checksum file to verify the versioned ZIP above. It matches the GitHub release checksum file byte-for-byte.

## What’s new in v0.3.4-beta

- Updates try the mirror first and fall back to GitHub.
- Download and install qmqz's optional 4K pack from HD Backgrounds.
- Resume interrupted downloads and keep your own ZIP files.

## What’s new in v0.3.3-beta

- Fixes a crash during the Fueno bar scene and automatically repairs the affected extracted files.
- Rose, Shana and Kongol now stay in HD throughout the bar conversation.

## What’s new in v0.3.2-beta

- **Black Castle elevator crash fix:** fixed the crash when taking the Black Castle garbage room elevator; existing extracted Chinese files are repaired automatically.
- **Smoother HD battle animations:** improved forward battle animation blending and weapon alignment during attacks.
- **Upgraded HD Effects (Phase 2):** adds softer particles and shadows, smoother trails, and an HDR bloom pass for bright battle effects (on by default in `Play HD`; toggle in `HD Backgrounds`).
- **Updated HD Dart:** Dart's HD field and battle models now use updated skin tones and honey-gold hair.
- Includes everything from v0.3.1-beta and v0.3.0-beta: experimental 120 FPS battles, reduced battle input delay, seven HD Dragoons, better upright field models, 33 HD villagers, the Bale sewer door fix, and improved Chinese wording.

## What you get

| HD characters | 4K pack | Chinese text |
| --- | --- | --- |
| HD models of Dart and his companions | Optional, with **qmqz**'s free pack: 4K backgrounds, world map, menus, battle arenas and effects | Dialogue, menus, item names and enemy names, in Simplified and Traditional |

Also: HD battle effects (on by default), 60 FPS and 120 FPS battles (experimental), a message in `Play HD` about new versions, and save backups before every update.

<img src="assets/chinese/title.jpg" alt="Chinese title menu" width="100%" />
<img src="assets/chinese/menus.jpg" alt="Chinese menus, shop, battle and map" width="100%" />

## What you need

- 64-bit Windows and about 10 GB of free space
- Your own four BIN images of the Simplified Chinese fan translation (SCPS-10119 to SCPS-10122, v1.0)
- The official [Severed Chains 3.0.0 (Windows x64)](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains/releases/tag/release-3.0.0), extracted to its own folder
- [Java 25 (Windows x64)](https://docs.aws.amazon.com/corretto/latest/corretto-25-ug/downloads-list.html)

## Install and play

1. Download the ZIP above, **extract all of it** to a new folder and double-click `Setup`.
2. Choose where to install: press Enter for the default folder, or enter another one, for example `D:\Games`.
3. Setup looks for Severed Chains, Java and your four disc images. If something isn't found, it asks for the folder.
4. Check what it shows and press Enter. Unpacking takes about 5 to 15 minutes.
5. Open the install folder and double-click `Play HD`.

**If Windows shows "Windows protected your PC":** that's because the files are unsigned. Make sure you downloaded them from this project, then click **More info → Run anyway**. You don't need to turn off any Windows protection.

The setup windows use Simplified or Traditional Chinese, following your Windows display language, with English alongside. Enter `T` to switch. In the game, choose 简体中文 or 繁體中文 at the bottom of the title screen.

**Updates:** from 0.2.1 on, `Play HD` tells you about a new version, and you can open `Update` at any time. Version 0.1.9 or older needs `Setup` from the new ZIP once. Don't uninstall first; your saves are kept. For updates, repairs and other cases, see the [full instructions](tools/release/CHINESE-README.md).

## 4K pack, HD battle effects and 60/120 FPS

Open **HD Backgrounds.cmd** to install **qmqz**’s optional 4K pack. Choose a folder outside Player, reuse it to resume and save after verification. You can also download the pack manually (about 14.68 GB): [official download](https://drive.google.com/drive/folders/1CxU0UhbBCANn4AnsIKWYmYQwGX2cTgZl) · [alternate download (approved by qmqz)](https://drive.google.com/file/d/116NG_674djfnOzG64J9LFJxvcxrS74uX/view) · [second alternate download (OneDrive, approved by qmqz)](https://1drv.ms/u/c/b3012d88a0f49a69/IQCChYJ-1MfYTKGD2Kwjxk19AUSH_IOK_4qnl7ZhiYafLEo?e=VddH4W)

For manual installation, extract the pack **outside** the game folder, then double-click `HD Backgrounds` in the install folder, select it and turn on the switches you want. HD battle effects (on by default) and 60 FPS or 120 FPS battles (experimental) are in the same window and need no pack. Everything except HD Effects is off until you turn it on, and is used only in `Play HD`.

## Known limits

- Only the start of disc 1 was played normally. On discs 2 to 4, a few places were checked with a test tool. See [what has been tested](tools/release/CHINESE-README.md).
- The title logo and the words in the battle display's pictures are still English, and so are short forms such as HP, MP and LV.
- With the Chinese version, the 4K pack was only looked at in a few chosen places. 60 FPS battles were tried with it in one battle only, on one PC with an NVIDIA card.
- Some of the menu text is our own translation and may read oddly. Corrections are welcome.
- You can only type English letters, numbers and symbols in save and campaign names.
- Saves aren't shared with the English version, and neither version can update the other.

## Credits

- **Chinese translation:** 龙骑士传说吧 and 意志之路
- **Chinese-version collaborator:** 混沌騎士霍克 (Bilibili)
- **4K pack:** qmqz
- **Game engine:** [Severed Chains](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains)
- **Font:** the Chinese characters in the game were drawn with LXGW WenKai GB, the title menu and banners with Noto Serif SC (both SIL OFL 1.1)

The English version is [LOD HD Player](https://github.com/daemon2007/LOD-HD-Player).

<p align="center"><sub><a href="tools/release/CHINESE-README.md">Full instructions</a> · <a href="LICENSE">License</a> · <a href="CREDITS">Asset credits</a> · <a href="THIRD_PARTY.md">Third-party notices</a></sub></p>
