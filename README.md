<div align="center">

<b>简体中文</b> &nbsp;|&nbsp; <a href="README.en.md">English</a>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/chinese/banner-dark-zh.jpg" />
  <source media="(prefers-color-scheme: light)" srcset="assets/chinese/banner-light-zh.jpg" />
  <img alt="龙骑士传说高清中文版" src="assets/chinese/banner-dark-zh.jpg" width="100%" />
</picture>

<sub><b>Windows 10/11 64 位</b> &nbsp;·&nbsp; 基于 <a href="https://github.com/Legend-of-Dragoon-Modding/Severed-Chains">Severed Chains 3.0.0</a> &nbsp;·&nbsp; <b>v0.0.4 实验版</b> &nbsp;·&nbsp; <a href="LICENSE">AGPL-3.0</a></sub><br />
<sub>非官方、非商业的爱好者项目。不包含任何游戏数据，请使用你自己的中文汉化版光盘镜像。</sub>

</div>

> [!WARNING]
> **这是没有正式支持的实验版本。** 只测试过第一张光盘的开头部分。请不要把它的问题报告给 Severed Chains 或汉化组。

## 有什么

| 高清人物 | 4K 背景 | 中文界面 |
| --- | --- | --- |
| 达特和伙伴们的高清模型 | 可选，使用 **qmqz** 的 4K 背景包 | 对话、菜单、物品名和敌人名都是中文 |

<img src="assets/chinese/title.jpg" alt="中文标题菜单" width="100%" />
<img src="assets/chinese/menus.jpg" alt="中文菜单、商店、战斗和地图" width="100%" />

## 需要准备

- 64 位 Windows，约 10 GB 可用空间
- 你自己的四张简体中文汉化版光盘镜像（BIN 格式，SCPS-10119 至 SCPS-10122，v1.0）
- 官方 [Severed Chains 3.0.0（Windows x64）](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains/releases/tag/release-3.0.0)，解压到单独的文件夹
- [Java 25（Windows x64）](https://docs.aws.amazon.com/corretto/latest/corretto-25-ug/downloads-list.html)

## 安装和游戏

目前还在小范围测试，没有公开下载。拿到压缩包之后：

1. 解压到一个新文件夹，双击 `Setup.cmd`。
2. 按提示输入 Severed Chains 文件夹的路径。如果询问 Java，再输入 Java 25 文件夹的路径。
3. 输入 `2`，再输入存放四张光盘镜像的文件夹路径。
4. 按回车使用默认位置，等待几分钟。
5. 运行安装位置里的 `Play HD.cmd` 开始游戏。

**更新旧版时不要先卸载**，直接运行新版的 `Setup.cmd` 即可，存档会保留。更新、修复和其他情况请看[完整说明](tools/release/CHINESE-README.md)。

## 4K 背景（可选）

4K 背景由 **qmqz** 制作，需要另外下载：[官方下载](https://drive.google.com/drive/folders/1CxU0UhbBCANn4AnsIKWYmYQwGX2cTgZl) · [备用下载（qmqz 已同意）](https://drive.google.com/file/d/116NG_674djfnOzG64J9LFJxvcxrS74uX/view)

解压到游戏文件夹**以外**的地方，然后运行安装位置里的 `HD Backgrounds.cmd` 选择它。

## 已知问题

- 第二至第四张光盘没有测试过，请经常存档。
- 画在图片里的文字（例如标题图案、GOLD、LV）和安装窗口仍是英文。
- 部分菜单文字是我们自己翻译的，可能有不自然的地方，欢迎指正。
- 存档名和进度名只能输入英文字母、数字和符号。
- 不能与英文版共用存档，也没有自动更新。

## 致谢

- **中文翻译：** 龙骑士传说吧、意志之路
- **4K 背景：** qmqz
- **游戏引擎：** [Severed Chains](https://github.com/Legend-of-Dragoon-Modding/Severed-Chains)
- **字体：** 标题菜单和横幅使用 Noto Serif SC（SIL OFL 1.1）绘制

英文版在 [LOD HD Player](https://github.com/daemon2007/LOD-HD-Player)。

<p align="center"><sub><a href="tools/release/CHINESE-README.md">完整说明</a> · <a href="LICENSE">许可证</a> · <a href="CREDITS">素材来源</a> · <a href="THIRD_PARTY.md">第三方声明</a></sub></p>
