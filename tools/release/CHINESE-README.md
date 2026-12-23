# LOD HD Player 中文光盘实验版 / Experimental build for the Chinese discs

**这是没有正式支持的实验版本。** 只测试过第一张光盘的开头部分。请不要把它的问题报告给 Severed Chains 或汉化组。

**This is an experimental, unsupported build.** Only the start of disc 1 has been tested. Please don't report its problems to Severed Chains or the translators.

## 需要准备 / What you need

- 64 位 Windows，硬盘约 10 GB 可用空间。/ 64-bit Windows and about 10 GB of free space.
- 你自己的四张简体中文汉化版光盘镜像（BIN 格式，SCPS-10119 至 SCPS-10122，龙骑士传说吧 + 意志之路 v1.0）。本程序不包含任何游戏数据。/ Your own four BIN images of the Simplified Chinese fan translation (v1.0). No game data is included here.
- 官方 [Severed Chains 3.0.0 Windows x64](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains/releases/tag/release-3.0.0)，解压到单独的文件夹。/ The official Severed Chains 3.0.0 ZIP, extracted to its own folder.
- [Java 25（Windows x64）](https://docs.aws.amazon.com/corretto/latest/corretto-25-ug/downloads-list.html)。/ Java 25 for Windows x64.

## 安装 / Install

1. 把本压缩包解压到一个新文件夹。/ Extract this ZIP to a new folder.
2. 双击 `Setup.cmd`。/ Double-click `Setup.cmd`.
3. 第一个问题：输入 Severed Chains 3.0.0 文件夹的路径。/ First question: the Severed Chains 3.0.0 folder.
4. 如果询问 Java：输入 Java 25 文件夹的路径。/ If it asks for Java: the Java 25 folder.
5. 输入 `2`，然后输入存放四张光盘镜像的文件夹路径（可以在子文件夹里）。/ Enter `2`, then the folder that holds the four images (subfolders are fine).
6. 直接按回车使用默认的解压位置，然后等待几分钟。/ Press Enter for the default extraction folder, then wait a few minutes.

默认安装到 `%LOCALAPPDATA%\LOD HD Player Chinese`，与普通版互不影响。如果选择普通版的文件夹，安装程序会拒绝。/ It installs to that folder and doesn't touch the normal Player. Setup refuses to use a normal Player folder.

## 更新旧版 / Updating an older build

**不要先卸载。**不需要光盘镜像。如果安装在默认位置，也不会问任何问题。/ **Don't uninstall first.** You don't need the disc images. If it's installed in the default folder, it asks no questions.

1. 关闭游戏。/ Close the game.
2. 把新的压缩包解压到一个新文件夹。/ Extract the new ZIP to a new folder.
3. 双击新文件夹里的 `Setup.cmd`，等它结束。/ Double-click `Setup.cmd` in the new folder and wait until it finishes.

存档会保留。之后照常运行安装位置里的 `Play HD.cmd`。/ Your saves are kept. Then run `Play HD.cmd` in the install folder as usual.

只有当初用 `-InstallRoot` 自选了安装位置时：请在新文件夹里打开命令提示符，用同一位置运行，例如 `.\Setup.cmd -InstallRoot "D:\Games\LOD Chinese"`。否则会在默认位置重新安装一份。/ Only if you chose your own install folder with `-InstallRoot`: open a Command Prompt in the new folder and run Setup with the same folder, for example `.\Setup.cmd -InstallRoot "D:\Games\LOD Chinese"`. Otherwise it starts a separate install in the default folder.

**如果已经卸载了旧版 / If you have already uninstalled the older build:**

1. 在文件资源管理器的地址栏输入 `%LOCALAPPDATA%` 并按回车。依次打开 `LOD HD Player Chinese Retail Data` 和里面的 `files` 文件夹，复制地址栏里的完整路径。/ Type `%LOCALAPPDATA%` in the File Explorer address bar and press Enter. Open `LOD HD Player Chinese Retail Data`, then the `files` folder inside it, and copy the full path from the address bar.
2. 双击新文件夹里的 `Setup.cmd`，像第一次安装那样回答 Severed Chains 和 Java 的问题。/ Double-click `Setup.cmd` in the new folder and answer the Severed Chains and Java questions as in the first install.
3. 先看清楚它问的是什么，再回答。不要输入 `2`。/ Read what it offers before you answer. Don't enter `2`.
   - 如果没有显示文件夹路径：输入 `1`，再粘贴刚才复制的路径。/ If it shows no folder path: enter `1`, then paste the path you copied.
   - 如果显示的正是你复制的路径：输入 `1`，不用粘贴。/ If it shows the path you copied: enter `1`. There is nothing to paste.
   - 如果显示的是另一个文件夹：输入 `3`，再粘贴路径。/ If it shows a different folder: enter `3`, then paste the path.

## 开始游戏 / Play

- `Play HD.cmd`：高清人物。/ HD characters.
- `HD Backgrounds.cmd`：可选，设置 qmqz 的 4K 背景包（需另外下载）。/ Optional: sets up qmqz's 4K background pack, a separate download.

## 修复 / Fixing a damaged install

如果提示游戏数据缺失或损坏：运行安装位置里的 `Uninstall.cmd`（存档会保留），删除 `%LOCALAPPDATA%` 里的 `LOD HD Player Chinese Retail Data` 文件夹，然后运行解压压缩包的文件夹里的 `Setup.cmd`，按上面的“安装”步骤重新安装（输入 `2`，需要光盘镜像）。/ If it says game data is missing or damaged: run `Uninstall.cmd` in the install folder (your saves are kept), delete the `LOD HD Player Chinese Retail Data` folder in `%LOCALAPPDATA%`, then install again with `Setup.cmd` in the folder where you extracted the ZIP, following the Install steps above (enter `2`; it needs the disc images).

## 已知问题 / Known limits

- 对话、菜单、物品名和敌人名都是中文。画在图片里的文字（例如标题图案、GOLD、LV）仍是英文，安装窗口也是英文。/ Dialogue, menus, item names and enemy names are Chinese. Words drawn into pictures, such as the title logo, GOLD and LV, are still English, and so are the setup windows.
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
