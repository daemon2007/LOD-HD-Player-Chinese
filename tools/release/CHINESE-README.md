# LOD HD Player 中文光盘实验版 / Experimental build for the Chinese discs

**这是没有正式支持的实验版本。** 只测试过第一张光盘的开头部分。请不要把它的问题报告给 Severed Chains 或汉化组。

**This is an experimental, unsupported build.** Only the start of disc 1 has been tested. Please don't report its problems to Severed Chains or the translators.

## 需要准备 / What you need

- 64 位 Windows，硬盘约 10 GB 可用空间。/ 64-bit Windows and about 10 GB of free space.
- 你自己的四张简体中文汉化版光盘镜像（BIN 格式，SCPS-10119 至 SCPS-10122，龙骑士传说吧 + 意志之路 v1.0）。本程序不包含任何游戏数据。/ Your own four BIN images of the Simplified Chinese fan translation (v1.0). No game data is included here.
- 官方 [Severed Chains 3.0.0 Windows x64](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains/releases/tag/release-3.0.0)，解压到单独的文件夹。/ The official Severed Chains 3.0.0 ZIP, extracted to its own folder.
- [Java 25（Windows x64）](https://docs.aws.amazon.com/corretto/latest/corretto-25-ug/downloads-list.html)。/ Java 25 for Windows x64.

## 安装 / Install

1. 把本压缩包**全部解压**到一个新文件夹。/ **Extract the whole ZIP** to a new folder.
2. 双击 `Setup.cmd`。/ Double-click `Setup.cmd`.
3. 选择安装位置：直接按回车使用默认位置，或者输入别的文件夹，例如 `D:\Games`。/ Choose where to install: press Enter for the default folder, or enter another one, for example `D:\Games`.
4. 安装程序会在下载文件夹、桌面、文档、它自己旁边，以及各硬盘上名字和游戏有关的文件夹里，查找 Severed Chains 3.0.0、Java 25 和四张光盘镜像。找不到时会请你输入文件夹。/ Setup looks for Severed Chains 3.0.0, Java 25 and the four disc images in Downloads, Desktop, Documents, beside itself, and in folders on your drives with game-related names. If something isn't found, it asks for the folder.
5. 检查显示的内容，按回车开始。解包需要几分钟，请不要关闭窗口。/ Check what it shows and press Enter. Unpacking takes a few minutes. Don't close the window.

输入 `Q` 可以取消。安装程序不会自己下载任何东西。/ Enter `Q` to cancel. Setup never downloads anything by itself.

默认安装到 `%LOCALAPPDATA%\LOD HD Player Chinese`，与普通版互不影响。如果选择普通版的文件夹，安装程序会拒绝。/ The default folder is `%LOCALAPPDATA%\LOD HD Player Chinese`. It doesn't touch the normal Player, and Setup refuses to use a normal Player folder.

## 更新旧版 / Updating an older build

**不要先卸载。**不需要光盘镜像，存档会保留。/ **Don't uninstall first.** You don't need the disc images, and your saves are kept.

1. 关闭游戏。/ Close the game.
2. 把新的压缩包全部解压到一个新文件夹，双击里面的 `Setup.cmd`。/ Extract the whole new ZIP to a new folder and double-click `Setup.cmd` in it.
3. 如果显示的是你的安装位置，按回车。如果没有找到，请输入你当初的安装文件夹（里面有 `Play HD.cmd`）；直接按回车会另外安装一份。/ If it shows your install folder, press Enter. If it didn't find it, enter that folder (the one with `Play HD.cmd`). Pressing Enter there would install a second copy.

如果已经卸载了旧版，也是同样的步骤。以前解包好的游戏数据还在时会直接使用。/ If you have already uninstalled the older build, the steps are the same. Game data you unpacked earlier is used if it's still there.

## 开始游戏 / Play

- `Play HD.cmd`：高清人物。/ HD characters.
- `Play Native.cmd`：原版人物。/ Original characters.
- `HD Backgrounds.cmd`：可选，设置 qmqz 的 4K 背景包（需另外下载）。/ Optional: sets up qmqz's 4K background pack, a separate download.

玩游戏时请不要关闭黑色窗口，否则游戏会马上关掉。它会自动缩小。/ Keep the black window open while you play. Closing it closes the game at once. It minimizes itself.

## 修复 / Fixing a damaged install

如果提示游戏数据缺失或损坏：运行安装位置里的 `Uninstall.cmd`（存档会保留），删除提示里显示的文件夹（名字以 `Retail Data` 结尾），然后再运行压缩包里的 `Setup.cmd`（需要光盘镜像）。/ If it says game data is missing or damaged: run `Uninstall.cmd` in the install folder (your saves are kept), delete the folder it names (it ends in `Retail Data`), then run `Setup.cmd` from the ZIP again (it needs the disc images).

出错时窗口会显示记录文件的位置。需要帮忙时请发送这个文件，里面没有 Discord 信息，但可能有你的文件夹名。/ When something fails, the window shows where the log file is. Send that file if you need help. It has no Discord details, but it can contain your folder names.

## 已知问题 / Known limits

- 对话、菜单、物品名和敌人名都是中文。画在图片里的文字（例如标题图案、GOLD、LV）仍是英文。/ Dialogue, menus, item names and enemy names are Chinese. Words drawn into pictures, such as the title logo, GOLD and LV, are still English.
- 菜单里的部分文字是我们自己翻译的，可能有不自然的地方。/ Some of the menu text is our own translation and may read oddly.
- 存档名和进度名只能用键盘输入英文字母、数字和符号。/ You can only type English letters, numbers and symbols in save and campaign names.
- 如果标题画面要求给旧存档起一个进度名称，请使用英文名；中文名在列表里会显示为一串代码，但存档不受影响。中文的设定方案名也会显示为代码。/ If the title screen asks you to name a group of old saves, use an English name. A Chinese one shows as a code in the list, but the saves still work. Settings presets with Chinese names show as a code too.
- 在输入名称的窗口里，鼠标移到“取消”上会选中它，这时按回车就会取消。如果旧存档没有被归类，下次启动时会再次询问。/ In the name window, moving the mouse over Cancel selects it, so Enter then cancels. If your old saves weren't grouped, the game asks again at the next start.
- 第二至第四张光盘没有测试过。请经常存档。/ Discs 2 to 4 are untested. Save often.
- 少数场景会显示原版人物模型。/ A few scenes show original character models.
- 不能与英文版共用存档，也没有自动更新。/ Saves aren't shared with the English version, and there are no automatic updates.

## 致谢 / Credits

中文翻译：龙骑士传说吧、意志之路。4K 背景：qmqz。引擎：Severed Chains（AGPL-3.0）。标题菜单的文字使用 Noto Serif SC 字体（SIL OFL 1.1）绘制。本版本的源代码随附在文件名以 `engine-source.zip` 结尾的压缩包中，但不含需要从官方 Severed Chains 3.0.0 取得的 `gfx/intro.mp4` 和 `patches/replacements/chester.tim`。

Chinese translation by 龙骑士传说吧 and 意志之路. 4K backgrounds by qmqz. Engine: Severed Chains (AGPL-3.0). The title menu words were drawn with the Noto Serif SC font (SIL OFL 1.1). The source for this build is in the accompanying ZIP whose name ends in `engine-source.zip`, except `gfx/intro.mp4` and `patches/replacements/chester.tim`, which come from the official Severed Chains 3.0.0.
