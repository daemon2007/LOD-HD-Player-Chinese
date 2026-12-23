# LOD HD Player 简体中文光盘版（测试版） / LOD HD Player for the Simplified Chinese discs (beta)

用 LOD HD Player 玩《龙骑士传说》简体中文汉化版：高清人物、可选的 4K 背景、中文菜单。

Play the Simplified Chinese fan translation of The Legend of Dragoon with LOD HD Player: HD characters, optional 4K backgrounds and Chinese menus.

- **这是非官方的测试版。**它与索尼、Severed Chains 和汉化组都没有关系，请不要向他们报告问题，请到下载本程序的地方反馈。/ **This is an unofficial beta.** It isn't connected with Sony, Severed Chains or the translators. Please don't report its problems to them, but where you downloaded it.
- **需要你自己的四张中文光盘镜像。**这里不包含游戏数据，也不提供下载链接。/ **You need your own four Chinese disc images.** No game files are included or linked here.
- **没有自动更新。**/ **There are no automatic updates.**
- **与英文版是两个独立的程序。**即使版本号相同，也不能互相更新或共用存档。/ **It is separate from the English version.** Even with the same version number, one can't update the other, and saves aren't shared.
- **没有从头到尾通关测试过。**请经常存档，并看看下面的“测试情况”。/ **Nobody has played it from start to finish.** Save often, and see "What has been tested" below.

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

**Windows 的警告：**这些文件没有数字签名，所以 Windows 可能会显示“Windows 已保护你的电脑”。请点“更多信息”，再点“仍要运行”。如果显示的是“无法验证发布者”，请点“运行”。只有从本项目的发布页面下载的文件才这样做。不需要关闭 Windows 的任何保护功能。/ **Windows warnings:** the files are unsigned, so Windows may show "Windows protected your PC". Click **More info → Run anyway**. If it says the publisher could not be verified, click **Run**. Only do this for a download from this project's own release page. You don't need to turn off any Windows protection.

**安装后请保留 Severed Chains 3.0.0 和 Java 25 的文件夹。**游戏要用这个 Java，卸载后重新安装时两个都需要。/ **Keep the Severed Chains 3.0.0 and Java 25 folders after installing.** The game uses that Java, and you need both if you uninstall and install again.

输入 `Q` 可以取消。安装程序不会自己下载任何东西。/ Enter `Q` to cancel. Setup never downloads anything by itself.

安装程序和各个窗口会按 Windows 的显示语言使用简体或繁体中文，并附英文。在安装程序的任何问题处输入 `T` 可以切换。游戏里的文字都是简体。/ Setup and the other windows use Simplified or Traditional Chinese, following your Windows display language, with English alongside. Enter `T` at any Setup question to switch. The game's own text is Simplified.

繁體中文使用者：安裝程式和各個視窗會跟隨 Windows 的顯示語言。如果顯示的是簡體，請在安裝程式的任何問題處輸入 `T`。

默认安装到 `%LOCALAPPDATA%\LOD HD Player Chinese`，与普通版互不影响。如果选择普通版的文件夹，安装程序会拒绝。/ The default folder is `%LOCALAPPDATA%\LOD HD Player Chinese`. It doesn't touch the normal Player, and Setup refuses to use a normal Player folder.

## 更新旧版 / Updating an older build

**不要先卸载。**不需要光盘镜像，存档会保留。/ **Don't uninstall first.** You don't need the disc images, and your saves are kept.

1. 关闭游戏。/ Close the game.
2. 把新的压缩包全部解压到一个新文件夹，双击里面的 `Setup`。/ Extract the whole new ZIP to a new folder and double-click `Setup` in it.
3. 如果显示的是你的安装位置，按回车。如果没有找到，请输入你当初的安装文件夹（里面有 `Play HD`）；直接按回车会另外安装一份。/ If it shows your install folder, press Enter. If it didn't find it, enter that folder (the one with `Play HD`). Pressing Enter there would install a second copy.

如果已经卸载了旧版，也是同样的步骤，但是还需要 Severed Chains 3.0.0 和 Java 25 的文件夹。以前解包好的游戏数据还在时会直接使用。/ If you have already uninstalled the older build, the steps are the same, but Setup also needs the Severed Chains 3.0.0 and Java 25 folders again. Game data you unpacked earlier is used if it's still there.

## 开始游戏 / Play

打开安装文件夹，双击需要的一项：/ Open the install folder and double-click the one you want:

- `Play HD`：开始游戏，高清人物。/ Play with HD characters.
- `Play Native`：开始游戏，原版人物。/ Play with the original characters.
- `HD Backgrounds`：可选，设置 qmqz 的 4K 背景包（需另外下载）。/ Optional: sets up qmqz's 4K background pack, a separate download.
- `Repair or Verify`：检查文件是否完整。/ Checks that the files are complete.
- `Uninstall`：卸载，保留存档。/ Removes the game and keeps your saves.

Windows 可能会在这些名字后面显示 `.cmd`。/ Windows may show `.cmd` after these names.

玩游戏时请不要关闭黑色窗口，否则游戏会马上关掉。它会自动最小化。/ Keep the black window open while you play. Closing it closes the game at once. It minimizes itself.

## 4K 背景（可选）/ 4K backgrounds (optional)

1. 双击 `HD Backgrounds`，用右上角的链接下载背景包，把主压缩包解压到游戏文件夹以外的地方。里面各地区的 ZIP 不用解压。/ Double-click `HD Backgrounds`, download the pack with the link at the top right, and extract the main archive outside the game folder. Keep the area ZIPs inside it closed.
2. 点“浏览”，选择整个背景包文件夹，也就是里面能看到 `mods` 的那个。不要再进入子文件夹。/ Choose Browse and select the whole pack folder, the one where you can see `mods`. Don't go into a subfolder.
3. 检查完以后勾选需要的背景，点“保存”，然后打开 `Play HD`。/ After the check, tick the backgrounds you want, save, and open `Play HD`.

## 修复 / Fixing problems

**安装时解包失败：**请先再运行一次 `Setup`，它会重新解包。这不一定是光盘的问题；如果第二次还是失败，再检查光盘镜像。没解包完的文件夹可以删除：安装程序会显示它的位置，它和安装文件夹在同一个地方，名字以 `.hd-extraction-` 开头。请在 `Setup` 没有运行时删除，不要删除名字以 `Retail Data` 结尾的文件夹，那是解包好的游戏数据。/ **Unpacking failed during Setup:** run `Setup` again first. It starts the unpacking over. Your discs may be fine; check the disc images only if it fails a second time. You can delete the unfinished folder: Setup shows where it is, next to the install folder, and its name starts with `.hd-extraction-`. Delete it while `Setup` isn't running. Don't delete the folder ending in `Retail Data`, which is your finished game data.

**提示游戏数据缺失或损坏：**运行安装位置里的 `Uninstall`（存档会保留），删除提示里显示的文件夹（名字以 `Retail Data` 结尾），然后再运行压缩包里的 `Setup`（需要光盘镜像）。/ **It says game data is missing or damaged:** run `Uninstall` in the install folder (your saves are kept), delete the folder it names (it ends in `Retail Data`), then run `Setup` from the ZIP again (it needs the disc images).

出错时窗口会显示记录文件的位置。反馈问题时请附上这个文件。里面没有 Discord 信息，但可能有你的文件夹名，公开之前请先看一下。/ When something fails, the window shows where the log file is. Attach that file when you report the problem. It has no Discord details, but it can contain your folder names, so look through it before you post it in public.

## 已知问题 / Known limits

- 对话、菜单、物品名和敌人名都是中文。画在图片里的文字（例如标题图案、GOLD、LV）仍是英文。/ Dialogue, menus, item names and enemy names are Chinese. Words drawn into pictures, such as the title logo, GOLD and LV, are still English.
- 菜单里的部分文字是我们自己翻译的，可能有不自然的地方。/ Some of the menu text is our own translation and may read oddly.
- 存档名和进度名只能用键盘输入英文字母、数字和符号。/ You can only type English letters, numbers and symbols in save and campaign names.
- 如果标题画面要求给旧存档起一个进度名称，请使用英文名；中文名在列表里会显示为一串代码，但存档不受影响。中文的设定方案名也会显示为代码。/ If the title screen asks you to name a group of old saves, use an English name. A Chinese one shows as a code in the list, but the saves still work. Settings presets with Chinese names show as a code too.
- 在输入名称的窗口里，鼠标移到“取消”上会选中它，这时按回车就会取消。如果旧存档没有被归类，下次启动时会再次询问。/ In the name window, moving the mouse over Cancel selects it, so Enter then cancels. If your old saves weren't grouped, the game asks again at the next start.
- 少数场景会显示原版人物模型。/ A few scenes show original character models.
- 新存档的默认名称在输入时显示为英文，之后在存档列表里显示为中文。例如输入时是 `Bale 1`，列表里是“王都 贝尔 1”。/ The suggested name of a new save is in English while you type, and in Chinese in the save list afterwards. For example, `Bale 1` becomes “王都 贝尔 1” in the list.

## 测试情况 / What has been tested

只在一台英文版 Windows 11 电脑上测试过。/ All testing was done on one PC with an English Windows 11.

- **第一张光盘：**正常玩过开头，包括对话、第一场剧情战斗、存档和读取。之后的剧情没有玩过，只用测试工具看过商店和少数几个地方。/ **Disc 1:** the beginning was played normally, with dialogue, the first story battle, saving and loading. The story after that wasn't played. A shop and a few other places were only checked with a test tool.
- **第二至第四张光盘：**只用测试工具直接跳到少数几个地方看过：地图、对话、每张光盘一场战斗，以及存档和读取。也试过从一章进入下一章时的换盘，不需要手动换盘。战斗时用工具改过体力（HP）。首领战只试过第四张光盘的一场，打赢后剧情正常继续。没有按剧情玩过。/ **Discs 2 to 4:** only a few places were checked, by jumping there with a test tool: maps, dialogue, one battle on each disc, and saving and loading. The change to the next disc at the end of a chapter was tried too, and it needs no action from you. The tool changed the HP in these battles. Only one boss battle was tried, on disc 4; after the win the story went on normally. The story wasn't played through.
- **没有测试过：**中文版 Windows、中文的 Windows 用户名、手柄、声音、过场动画、魔法、龙骑士变身、4K 屏幕。4K 包里除了背景，还有高清的标题画面、菜单、战斗文字、对话框、人物、战斗场景、特效和世界地图。`HD Backgrounds` 不会启用这些内容，也没有和中文版一起测试过。/ **Not tested:** a Chinese Windows, a Windows account with a Chinese name, controllers, sound, films, magic, Dragoon forms and a 4K screen. Besides backgrounds, the 4K pack has HD versions of the title screen, menus, battle text, dialogue boxes, characters, battle areas, effects and the world map. `HD Backgrounds` doesn't turn those on, and they weren't tested with the Chinese version.

## 致谢 / Credits

汉化：龙骑士传说吧、意志之路。4K 背景：qmqz。引擎：Severed Chains（AGPL-3.0）。菜单中光盘里没有的文字由本项目翻译。游戏中的汉字使用落霞孤鹜文楷 GB（LXGW WenKai GB）字体绘制，标题菜单的文字使用 Noto Serif SC 字体绘制，两者均采用 SIL OFL 1.1 许可。本程序的源代码在同一处提供，是文件名以 `engine-source.zip` 结尾的压缩包，但不含需要从官方 Severed Chains 3.0.0 取得的 `gfx/intro.mp4` 和 `patches/replacements/chester.tim`。

Chinese translation by 龙骑士传说吧 and 意志之路. 4K backgrounds by qmqz. Engine: Severed Chains (AGPL-3.0). Menu text that isn't on the discs was translated for this project. The Chinese characters in the game were drawn with the LXGW WenKai GB font, and the title menu words with Noto Serif SC (both SIL OFL 1.1). The source for this build is offered in the same place, in the ZIP whose name ends in `engine-source.zip`, except `gfx/intro.mp4` and `patches/replacements/chester.tim`, which come from the official Severed Chains 3.0.0.
