# 酒鬼女神，堂堂脱离纸片人！

《酒鬼女神》（Drunken Goddess Reflux）吧台视角 Mod · V4.2 · 非官方二次创作

站在吧台前，她会像原来一样看着你。走到吧台边，她会露出侧身。绕到身后，就能看到她背着手站在柜台里的样子。侧面和背面的立绘朝向固定，回到正面后恢复原版跟随。

![从玩家左侧、正后方和右侧看到的三张立绘](preview.png)

**[下载完整 Mod · V4.2](https://github.com/dasherboy1996-tech/jiugui-nvshen/raw/refs/heads/main/FamDirectionTest-v4.2.zip)**　适用于 Windows Steam 正式版的探索模式。首次安装可直接使用这个压缩包。

## 安装

1. 关闭游戏。在 Steam 库中右键游戏，选择「管理 → 浏览本地文件」，再打开 `PUKEY_GODDESS_SHOT_TRICK\Binaries\Win64`。
2. 准备好 [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/experimental-latest)。本次实测使用 v4.0.0 Experimental（69732ea2）。初次安装请选择普通版 `UE4SS_v…zip`，解压到上面的 Win64 目录，确保能看到 `dwmapi.dll` 和 `ue4ss` 文件夹。
3. 初装 UE4SS 时，按 [同游戏的安装说明](https://github.com/Gaiser147/PUKEY-Mods/blob/main/docs/installation.md) 关闭三个可能引发崩溃的示例模组。在 `ue4ss\Mods\mods.txt` 中将 `CheatManagerEnablerMod`、`ConsoleEnablerMod`、`ConsoleCommandsMod` 的值设为 0。如有对应的 `mods.json` 启用项或文件夹内的 `enabled.txt`，也请同步停用这三项。
4. 解压本页的 Mod 压缩包，把整个 `FamDirectionTest` 文件夹复制进 `Win64\ue4ss\Mods`。安装后的脚本路径应为 `Win64\ue4ss\Mods\FamDirectionTest\Scripts\main.lua`。如已装旧版，先把旧文件夹移到 Mods 目录外备份，再放入新版。

## 进游戏后怎么用

在探索模式里，等她出现在吧台后再标定。每次重新启动游戏或重新载入吧台场景后，按顺序操作。

| 按键 | 在哪里按 | 效果 |
| --- | --- | --- |
| **F7** | 站在吧台正中央，正对她 | 记录正面中心 |
| **F6** | 沿吧台走到希望开始看到侧身的位置 | 同时设定左右边界 |
| **F8** | 任意位置 | 停止切换，恢复游戏原版立绘和跟随 |

如果侧身出现得太早，就往吧台外侧再走一点按 F6。出现得太晚，就往中间靠一点按 F6。回到正面时有一小段缓冲，防止在边界附近反复切换。

## 版本与卸载

V4.2 使用 V4.1 的水平朝向脚本，配合三张 1110 × 2156 透明贴图。此版调整了右腿前倾、双膝交叠和尾巴弧线。侧面与背面为静态立绘，斜看时会有透视变窄的效果。

要卸载，请关闭游戏，将 `FamDirectionTest` 文件夹移出 `ue4ss\Mods`。若按键无响应，可在 `Win64\ue4ss\UE4SS.log` 中搜索 `[FamDirectionTest]`，确认已加载 v4.1 脚本并依次出现 `Front marked` 和 `Side boundary marked`。

角色与原作相关权利归 Alliance Arts Inc. 及相应权利人所有，角色原设计为 odyk。新增贴图为 AI 辅助绘制的同人作品。吧台材质定位参考了 [Gaiser147 的 PUKEY-Mods](https://github.com/Gaiser147/PUKEY-Mods)。本项目与官方无关联。
