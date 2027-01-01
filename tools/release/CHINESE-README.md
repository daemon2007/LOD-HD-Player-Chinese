# LOD HD Player 简体中文光盘版（v0.3.4-beta） / LOD HD Player for the Simplified Chinese discs (v0.3.4-beta)

用 LOD HD Player 玩《龙骑士传说》简体中文汉化版：高清人物、高清战斗特效、可选的 4K 背景、菜单和特效，以及中文菜单。

Play the Simplified Chinese fan translation of The Legend of Dragoon with LOD HD Player: HD characters, HD battle effects, an optional 4K pack (backgrounds, menus, effects) and Chinese menus.

- **这是非官方的测试版**。它与索尼、Severed Chains 和汉化组都没有关系，请不要向他们报告问题，请到下载本程序的地方反馈。/ **This is an unofficial beta.** It isn't connected with Sony, Severed Chains or the translators. Please don't report its problems to them, but where you downloaded it.
- **需要你自己的四张中文光盘镜像**。这里不包含游戏数据，也不提供下载链接。/ **You need your own four Chinese disc images.** No game files are included or linked here.
- **更新**：从 0.2.1 开始，在 `Play HD` 的提示里点一下就能更新，也可以打开 `Update`。0.1.9 或更旧的版本需要下载新的压缩包，运行里面的 `Setup` 一次。详情见“更新旧版”。/ **Updates** work with one click in the `Play HD` prompt from 0.2.1 onward. You can also open `Update`. On 0.1.9 or older, download the new ZIP and run its `Setup` once. See “Updating an older build” for steps.
- **与英文版是两个独立的程序**。即使版本号相同，也不能互相更新或共用存档。/ **It is separate from the English version.** Even with the same version number, one can't update the other, and saves aren't shared.
- **没有从头到尾通关测试过**。请经常存档，并看看下面的“测试情况”。/ **Nobody has played it from start to finish.** Save often, and see "What has been tested" below.

[下载中文版（Windows） / Download the Chinese Windows ZIP](https://github.com/daemon2007/LOD-HD-Player-Chinese/releases/latest) · [项目主页 / Project website](https://daemon2007.github.io/LOD-HD-Player/?lang=zh)

## v0.3.4-beta 更新内容 / What’s new in v0.3.4-beta

更新优先使用镜像，失败时改用 GitHub。可在 HD Backgrounds 中下载并安装 qmqz 的 4K 资源包，下载中断后可以继续。

Updates try the mirror first and fall back to GitHub. HD Backgrounds can download and install qmqz's optional 4K pack. Both downloads support resume.

## v0.3.3-beta 更新内容 / What’s new in v0.3.3-beta

修复了休诺酒吧剧情中的崩溃问题，三位同伴在对话中会保持高清模型。更新后会自动修复已解包的相关文件。

Fixed the Fueno bar crash. Rose, Shana and Kongol stay in HD throughout the conversation. Existing extracted files are repaired automatically.

## v0.3.2-beta 更新内容 / What’s new in v0.3.2-beta

- 高清战斗动作更流畅，攻击时的武器位置也更准确。 / Smoother HD battle animations with improved weapon alignment during attacks.
- 高清特效加入了更柔和的粒子和阴影、更流畅的轨迹，以及明亮战斗特效的泛光。 / Upgraded HD Effects add softer particles and shadows, smoother trails, and bloom for bright battle effects.
- 更新了达特在场景和战斗中的高清模型肤色及蜜金色头发。 / Dart's HD field and battle models now use updated skin tones and honey-gold hair.
- 修复了中文版黑城堡垃圾处理室乘坐升降机时游戏崩溃的问题。已有的游戏解包文件也会自动修复。 / Fixed the Black Castle garbage room elevator crash and added automatic repair for existing extracted Chinese files.

## v0.3.1-beta 更新内容 / What’s new in v0.3.1-beta

- 高清战斗特效默认开启，无需 4K 资源包，让战斗中的魔法、斩击和龙骑士特效看起来更平滑清晰。可在 `HD Backgrounds` 中随时关闭。 / HD battle effects are on by default and need no 4K pack, making spells, slashes and Dragoon effects look smoother in battle. Turn them off in `HD Backgrounds` at any time.
- 新增 120 FPS 战斗（实验性，在 `HD Backgrounds` 中与 60 FPS 二选一），并降低了 60 和 120 FPS 战斗中的按键延迟。 / New 120 FPS battles (experimental, in `HD Backgrounds` alongside 60 FPS; only one can be on at a time), plus less button delay in 60 and 120 FPS battles.
- `HD Backgrounds` 中的“全部关闭”现在会同时关闭所有 4K 资源包开关、60 FPS、120 FPS 和高清战斗特效（“有新版本时提示我”保持不变）。 / "Turn everything off" in `HD Backgrounds` now turns off all 4K pack switches, 60 FPS, 120 FPS and HD Effects (leaving "Tell me about new versions" unchanged).
- 包含 v0.3.0-beta 的全部内容：七位高清龙骑士、更挺直的主角站姿、更多高清村民、贝尔地下水道机械门修复及中文用词改进。 / Includes everything from v0.3.0-beta: seven HD Dragoons, better upright field models, more HD villagers, the Bale sewer door fix, and improved Chinese wording.

## 需要准备 / What you need

- 64 位 Windows，硬盘约 10 GB 可用空间。/ 64-bit Windows and about 10 GB of free space.
- 你自己的四张简体中文汉化版光盘镜像（BIN 格式，SCPS-10119 至 SCPS-10122，龙骑士传说吧 + 意志之路 v1.0）。其他版本的光盘不能用。/ Your own four BIN images of the Simplified Chinese fan translation (SCPS-10119 to SCPS-10122, v1.0). Discs of other versions don't work.
- 官方 [Severed Chains 3.0.0 Windows x64](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains/releases/tag/release-3.0.0)，解压到单独的文件夹。/ The official Severed Chains 3.0.0 ZIP, extracted to its own folder.
- [Java 25（Windows x64）](https://docs.aws.amazon.com/corretto/latest/corretto-25-ug/downloads-list.html)。/ Java 25 for Windows x64.

## 安装 / Install

1. 把本压缩包**全部解压**到一个新文件夹。/ **Extract the whole ZIP** to a new folder.
2. 双击 `Setup`。/ Double-click `Setup`.
3. 选择安装位置：直接按回车使用默认位置，或者输入别的文件夹，例如 `D:\Games`。/ Choose where to install: press Enter for the default folder, or enter another one, for example `D:\Games`.
4. 安装程序会在下载文件夹、桌面、文档、它自己旁边，以及各硬盘上名字和游戏有关的文件夹里，查找 Severed Chains 3.0.0、Java 25 和四张光盘镜像。找不到时会请你输入文件夹。/ Setup looks for Severed Chains 3.0.0, Java 25 and the four disc images in Downloads, Desktop, Documents, beside itself, and in folders on your drives with game-related names. If something isn't found, it asks for the folder.
5. 检查显示的内容，按回车开始。解包大约需要 5 到 15 分钟，请不要关闭窗口。/ Check what it shows and press Enter. Unpacking takes about 5 to 15 minutes. Don't close the window.

**Windows 的警告**：这些文件没有数字签名，所以 Windows 可能会显示“Windows 已保护你的电脑”。请点“更多信息”，再点“仍要运行”。如果显示的是“无法验证发布者”，请点“运行”。只有从本项目的发布页面下载的文件才这样做。不需要关闭 Windows 的任何保护功能。/ **Windows warnings:** the files are unsigned, so Windows may show "Windows protected your PC". Click **More info → Run anyway**. If it says the publisher could not be verified, click **Run**. Only do this for a download from this project's own release page. You don't need to turn off any Windows protection.

**安装后请保留 Severed Chains 3.0.0 和 Java 25 的文件夹**。游戏要用这个 Java，卸载后重新安装时两个都需要。/ **Keep the Severed Chains 3.0.0 and Java 25 folders after installing.** The game uses that Java, and you need both if you uninstall and install again.

输入 `Q` 可以取消。安装程序不会自己下载任何东西。/ Enter `Q` to cancel. Setup never downloads anything by itself.

安装程序和各个窗口会按 Windows 的显示语言使用简体或繁体中文，并附英文。在安装程序的任何问题处输入 `T` 可以切换。游戏里的文字可以在标题画面最下面选择“简体中文”或“繁體中文”。/ Setup and the other windows use Simplified or Traditional Chinese, following your Windows display language, with English alongside. Enter `T` at any Setup question to switch. In the game, choose 简体中文 or 繁體中文 at the bottom of the title screen.

繁體中文使用者：安裝程式和各個視窗會跟隨 Windows 的顯示語言。如果顯示的是簡體，請在安裝程式的任何問題處輸入 `T`。遊戲裡的文字可以在標題畫面最下面選擇「繁體中文」。

默认安装到 `%LOCALAPPDATA%\LOD HD Player Chinese`，与普通版互不影响。如果选择普通版的文件夹，安装程序会拒绝。/ The default folder is `%LOCALAPPDATA%\LOD HD Player Chinese`. It doesn't touch the normal Player, and Setup refuses to use a normal Player folder.

## 更新旧版 / Updating an older build

**0.2.1 或更新的版本**：`Play HD` 每天最多检查一次有没有新版本。有的话，会打开一个窗口，显示新内容和下载大小，你可以选择更新或者直接开始游戏。更新完成后，按窗口里的“开始游戏”就会启动游戏。同一个版本七天内不会再问。也可以随时打开 `Update`：按回车更新，按 Esc 取消。/ **Version 0.2.1 or newer:** `Play HD` looks for a new version at most once a day. If there is one, a window shows what is new and the download size, and you choose to update or just play. After the update, the Play button in the window starts the game. It doesn't ask about the same version again for seven days. You can also open `Update` at any time: Enter updates, Esc cancels.

下载时断线会自动重试，下次也会接着下载；按 `Esc` 停止。如果下载文件夹或安装文件夹旁边已经有这个版本的压缩包，会直接使用它，不会删除它。不想要提示的话，在 `HD Backgrounds` 里取消“有新版本时提示我”。/ If the connection drops, the download tries again and continues where it stopped, also the next time. Press `Esc` to stop. If the ZIP of that version is already in Downloads or beside the install folder, it is used and not deleted. To turn the message off, untick "Tell me about new versions" in `HD Backgrounds`.

**0.1.9 或更旧的版本**：里面没有 `Update`，请下载新的压缩包，按下面的步骤做一次。想自己更新时也是这些步骤。/ **Version 0.1.9 or older:** it has no `Update`, so download the new ZIP and follow these steps once. They also work if you want to update by hand.

**不要先卸载**。不需要光盘镜像，存档会保留。/ **Don't uninstall first.** You don't need the disc images, and your saves are kept.

更新前会自动备份存档，备份在安装位置的 `.hd-control` 文件夹里：第一次更新前的备份（`saves-before-first-upgrade`）一直保留，之后的备份（`save-backups`）保留最新三份。卸载不会删除备份。/ Your saves are backed up before every update, in the `.hd-control` folder of the install: the backup from the first update (`saves-before-first-upgrade`) always stays, and of the later ones (`save-backups`) the newest three stay. Uninstalling doesn't delete them.

1. 关闭游戏。/ Close the game.
2. 把新的压缩包全部解压到一个新文件夹，双击里面的 `Setup`。/ Extract the whole new ZIP to a new folder and double-click `Setup` in it.
3. 如果显示的是你的安装位置，按回车。如果没有找到，请输入你当初的安装文件夹（里面有 `Play HD`）；直接按回车会另外安装一份。/ If it shows your install folder, press Enter. If it didn't find it, enter that folder (the one with `Play HD`). Pressing Enter there would install a second copy.

如果更新中途停止了，请再运行一次新压缩包里的 `Setup`。/ If the update was interrupted, run `Setup` from the new ZIP again.

如果已经卸载了旧版，也是同样的步骤，但是还需要 Severed Chains 3.0.0 和 Java 25 的文件夹。以前解包好的游戏数据还在时会直接使用。/ If you have already uninstalled the older build, the steps are the same, but Setup also needs the Severed Chains 3.0.0 and Java 25 folders again. Game data you unpacked earlier is used if it's still there.

## 开始游戏 / Play

打开安装文件夹，双击需要的一项：/ Open the install folder and double-click the one you want:

- `Play HD`：开始游戏，高清人物。/ Play with HD characters.
- `Play Native`：开始游戏，原版人物。/ Play with the original characters.
- `HD Backgrounds`：可选，设置 qmqz 的 4K 资源包（需另外下载）、高清战斗特效、60/120 FPS 和其他选项。/ Optional: qmqz's 4K pack (a separate download), HD battle effects, 60/120 FPS and other settings.
- `Update`：检查并安装新版本。/ Looks for a new version and installs it if you agree.
- `Repair or Verify`：检查文件是否完整。/ Checks that the files are complete.
- `Uninstall`：卸载，保留存档。/ Removes the game and keeps your saves.

Windows 可能会在这些名字后面显示 `.cmd`。/ Windows may show `.cmd` after these names.

玩游戏时请不要关闭黑色窗口，否则游戏会马上关掉。它会自动最小化。/ Keep the black window open while you play. Closing it closes the game at once. It minimizes itself.

## 4K 资源包（可选）/ The 4K pack (optional)

1. 打开 `HD Backgrounds`，点击“下载并安装 4K 资源包”。选择游戏目录以外的新文件夹。验证完成后点“保存”。手动安装可使用窗口上方的链接，按以下步骤操作。/ Open `HD Backgrounds`, click Download & Install 4K Pack and choose a new folder outside Player. Save after verification. For manual installation, use the links at the top, unzip only the outer archive and continue below.
2. 点“浏览”，选择整个 4K 资源包文件夹，也就是里面能看到 `mods` 的那个。不要再进入子文件夹。/ Choose Browse and select the whole pack folder, the one where you can see `mods`. Don't go into a subfolder.
3. 检查完以后打开需要的开关，点“保存”，然后打开 `Play HD`。把鼠标移到开关上，下面会显示它的说明，中英文都有。/ After the check, turn on the switches you want, save, and open `Play HD`. Rest the mouse on a switch to read about it at the bottom, in Chinese and English.

八个开关是：背景、界面和菜单、战斗场景、大地图、探索场景的特效、魔法和光效、BOSS 特效和召唤、战斗画面特效。高清战斗特效（默认开启）以及 60 FPS、120 FPS 战斗（实验性）也在这个窗口里，都不需要资源包。除高清战斗特效外，其余选项在你打开之前都是关闭的，并且只在 `Play HD` 里使用。/ The eight switches are backgrounds, interface and menus, battle arenas, world map, field effects, spells and light, boss effects and summons, and battle screen effects. HD battle effects (on by default) and 60 FPS or 120 FPS battles (experimental) are in the same window and need no pack. Everything except HD Effects is off until you turn it on, and is used only in `Play HD`.

## 修复 / Fixing problems

**安装时解包失败**：请先再运行一次 `Setup`，它会重新解包。这不一定是光盘的问题；如果第二次还是失败，再检查光盘镜像。没解包完的文件夹可以删除：安装程序会显示它的位置，它和安装文件夹在同一个地方，名字以 `.hd-extraction-` 开头。请在 `Setup` 没有运行时删除，不要删除名字以 `Retail Data` 结尾的文件夹，那是解包好的游戏数据。/ **Unpacking failed during Setup:** run `Setup` again first. It starts the unpacking over. Your discs may be fine; check the disc images only if it fails a second time. You can delete the unfinished folder: Setup shows where it is, next to the install folder, and its name starts with `.hd-extraction-`. Delete it while `Setup` isn't running. Don't delete the folder ending in `Retail Data`, which is your finished game data.

**提示游戏数据缺失或损坏**：运行安装位置里的 `Uninstall`（存档会保留），删除提示里显示的文件夹（名字以 `Retail Data` 结尾），然后再运行压缩包里的 `Setup`（需要光盘镜像）。/ **It says game data is missing or damaged:** run `Uninstall` in the install folder (your saves are kept), delete the folder it names (it ends in `Retail Data`), then run `Setup` from the ZIP again (it needs the disc images).

出错时窗口会显示记录文件的位置。反馈问题时请附上这个文件。里面没有 Discord 信息，但可能有你的文件夹名，公开之前请先看一下。/ When something fails, the window shows where the log file is. Attach that file when you report the problem. It has no Discord details, but it can contain your folder names, so look through it before you post it in public.

## 已知问题 / Known limits

- 对话、菜单、物品名和敌人名都是中文。标题图案和战斗画面图片里的文字仍是英文；HP、MP、SP、LV、D'LV 和 EXP 到处都保留英文。/ Dialogue, menus, item names and enemy names are Chinese. The title logo and the words in the battle display's pictures are still English, and HP, MP, SP, LV, D'LV and EXP stay English everywhere.
- 菜单里的部分文字是我们自己翻译的，可能有不自然的地方。/ Some of the menu text is our own translation and may read oddly.
- 存档名和进度名只能用键盘输入英文字母、数字和符号。/ You can only type English letters, numbers and symbols in save and campaign names.
- 如果标题画面要求给旧存档起一个进度名称，请使用英文名；中文名在列表里会显示为一串代码，但存档不受影响。中文的设定方案名也会显示为代码。/ If the title screen asks you to name a group of old saves, use an English name. A Chinese one shows as a code in the list, but the saves still work. Settings presets with Chinese names show as a code too.
- 在输入名称的窗口里，鼠标移到“取消”上会选中它，这时按回车就会取消。如果旧存档没有被归类，下次启动时会再次询问。/ In the name window, moving the mouse over Cancel selects it, so Enter then cancels. If your old saves weren't grouped, the game asks again at the next start.
- 少数场景会显示原版人物模型。/ A few scenes show original character models.
- 新存档的默认名称在输入时显示为英文，之后在存档列表里显示为中文。例如输入时是 `Bale 1`，列表里是“王都 贝尔 1”。/ The suggested name of a new save is in English while you type, and in Chinese in the save list afterwards. For example, `Bale 1` becomes “王都 贝尔 1” in the list.

## 测试情况 / What has been tested

只在一台英文版 Windows 11 电脑上测试过。/ All testing was done on one PC with an English Windows 11.

- **第一张光盘**：正常玩过开头，包括对话、第一场剧情战斗、存档和读取。之后的剧情没有玩过，只用测试工具看过商店和少数几个地方。/ **Disc 1:** the beginning was played normally, with dialogue, the first story battle, saving and loading. The story after that wasn't played. A shop and a few other places were only checked with a test tool.
- **第二至第四张光盘**：只用测试工具直接跳到少数几个地方看过：地图、对话、每张光盘一场战斗，以及存档和读取。也试过从一章进入下一章时的换盘，不需要手动换盘。战斗时用工具改过体力（HP）。BOSS 战只试过第四张光盘的一场，打赢后剧情正常继续。没有按剧情玩过。/ **Discs 2 to 4:** only a few places were checked, by jumping there with a test tool: maps, dialogue, one battle on each disc, and saving and loading. The change to the next disc at the end of a chapter was tried too, and it needs no action from you. The tool changed the HP in these battles. Only one boss battle was tried, on disc 4; after the win the story went on normally. The story wasn't played through.
- **没有测试过**：中文版 Windows、中文的 Windows 用户名、手柄、声音、过场动画、魔法、龙骑士变身、4K 屏幕。/ **Not tested:** a Chinese Windows, a Windows account with a Chinese name, controllers, sound, films, magic, Dragoon forms and a 4K screen.
- **4K 资源包，在游戏里看过的**：标题画面、菜单、一家商店、战斗、战斗结算、对话框和大地图，简体和繁体都看过，中文显示正常。都是用测试工具跳到选好的地方看的，没有在正常游玩中测试。/ **The 4K pack, seen in the game:** title screen, menus, one shop, battles, battle results, dialogue boxes and the world map, in Simplified and Traditional. The Chinese text was fine. These places were reached with a test tool, not in natural play.
- **4K 资源包，战斗场景**：战斗场景的地面和天空单独看过一处，比原版清晰得多，中文不受影响。/ **The 4K pack, battle arenas:** the battle ground and sky were looked at on their own in one place. They are much sharper than the original, and the Chinese text is not affected.
- **4K 资源包，只根据文件判断的**：背景、探索场景的特效、魔法和光效、BOSS 特效和召唤。它们的文件里没有文字，所以不会影响中文。它们只和其他模组全部打开时一起运行过，没有逐个看过。/ **The 4K pack, judged from its files only:** backgrounds, field effects, spells and light, boss effects and summons. Their files hold no text, so they can't change the Chinese. They only ran together with everything else turned on and weren't looked at one by one.
- **4K 资源包，没有看过的**：其他商店、龙骑士变身后的战斗画面、过场动画、飞龙和船的地图。`HD Backgrounds` 里写的测试结果，例如显存和战斗地点，来自英文版的测试。/ **The 4K pack, not seen:** other shops, the battle display in Dragoon form, films, and the maps for flying and sailing. Test results named in `HD Backgrounds`, such as graphics memory and battle places, come from tests with the English version.
- **已知的小问题**：打开“高清界面和菜单”后，存档卡片左上角的边框显示不完整，数字和英文字母的字体也不同。/ **Known small flaws:** with "HD interface and menus" on, the top left corner of the save card's frame is incomplete, and digits and English letters use a different font.
- **不会启用的**：资源包里的人物，以及它的章节标题、Game Over 画面和制作人员名单。那份制作人员名单和中文版的光盘不相配。/ **Never turned on:** the characters in the pack, and its chapter titles, Game Over screen and credits. Those credits don't fit the Chinese discs.
- **60 FPS 战斗**：和中文版一起试过一场战斗。战斗文字、连击技名称和伤害数字都正常，战斗速度没有变。只在一台装有 NVIDIA 显卡的电脑上试过。/ **60 FPS battles:** tried in one battle with the Chinese version. Battle text, attack names and damage numbers were fine, and the battle ran at the same speed. Tried on one PC with an NVIDIA card only.

## 致谢 / Credits

汉化：龙骑士传说吧、意志之路。4K 资源包：qmqz。引擎：Severed Chains（AGPL-3.0）。菜单中光盘里没有的文字由本项目翻译。游戏中的汉字使用落霞孤鹜文楷 GB（LXGW WenKai GB）字体绘制，标题菜单的文字使用 Noto Serif SC 字体绘制，两者均采用 SIL OFL 1.1 许可。繁体中文由 OpenCC 词典（Apache License 2.0，有删改）转换。本程序的源代码在同一处提供，是文件名以 `engine-source.zip` 结尾的压缩包，但不含需要从官方 Severed Chains 3.0.0 取得的 `gfx/intro.mp4` 和 `patches/replacements/chester.tim`。

Chinese translation by 龙骑士传说吧 and 意志之路. 4K pack by qmqz. Engine: Severed Chains (AGPL-3.0). Menu text that isn't on the discs was translated for this project. The Chinese characters in the game were drawn with the LXGW WenKai GB font, and the title menu words with Noto Serif SC (both SIL OFL 1.1). Traditional Chinese is converted with a shortened and changed version of the OpenCC dictionaries (Apache License 2.0). The source for this build is offered in the same place, in the ZIP whose name ends in `engine-source.zip`, except `gfx/intro.mp4` and `patches/replacements/chester.tim`, which come from the official Severed Chains 3.0.0.
