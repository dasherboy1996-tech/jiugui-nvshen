# 酒鬼女神，堂堂脱离纸片人！

《酒鬼女神》（Drunken Goddess Reflux）非官方 Mod。两个完整包可单独使用，也可以一起安装。

**[下载点击互动 v0.3](https://github.com/dasherboy1996-tech/jiugui-nvshen/raw/refs/heads/main/FamDarling-v0.3.zip)**　·　[查看互动脚本](FamDarling-v0.3.lua)　·　[下载吧台转向 V4.2](https://github.com/dasherboy1996-tech/jiugui-nvshen/raw/refs/heads/main/FamDirectionTest-v4.2.zip)

## 女神点击互动 · FamDarling v0.3

在喝酒对决的等待阶段、提议阶段或有女神立绘的剧情对话中，点击她的头部或上半身。她会轮流做出惊讶和弹跳变形两种反应，并说一声「Darling」。动画约一秒后自动恢复，等动作结束就能再次点击。

| 操作 | 效果 |
| --- | --- |
| 鼠标左键 | 点击女神。游戏也会收到左键，可能同时推进台词 |
| 鼠标中键（按下滚轮） | 点击女神，推荐在剧情对话中使用 |
| F9 | 跳过点击位置检查，试播一次 |
| F10 | 开关点击互动。关闭后仍能按 F9 试播 |

**安装**　适用于 Windows Steam 版，需先安装 UE4SS。关闭游戏，在 Steam 库中右键游戏，选择「管理 → 浏览本地文件」。解压后，将整个 `FamDarling` 文件夹放入 `PUKEY_GODDESS_SHOT_TRICK\Binaries\Win64\ue4ss\Mods`，确认能看到 `FamDarling\Scripts\main.lua` 和 `FamDarling\enabled.txt`。首次安装 UE4SS 可参考下方的前置说明。

这个包可以单独安装，也能与吧台转向 Mod 共用，无需标定。更新旧版时先把原 `FamDarling` 文件夹移出 Mods 备份。卸载时只需移出 `FamDarling`。

**播放范围**　原作台词播放时，互动语音音量降为 55%。喝酒、干杯、结算等演出会优先播放。压缩包不含游戏原声，语音由本机游戏提供。若没有反应，可在 `Win64\ue4ss\UE4SS.log` 中搜索 `[FamDarling]`，检查是否显示 `0.3 ready`。

## 吧台转向 · FamDirectionTest V4.2

站在吧台前，她会像原来一样看着你。走到吧台边，她会露出侧身。绕到身后，就能看到她背着手站在柜台里的样子。侧面和背面的立绘朝向固定，回到正面后恢复原版跟随。

![从玩家左侧、正后方和右侧看到的三张立绘](preview.png)

**[下载完整 Mod · V4.2](https://github.com/dasherboy1996-tech/jiugui-nvshen/raw/refs/heads/main/FamDirectionTest-v4.2.zip)**　适用于 Windows Steam 正式版的探索模式。首次安装可直接使用这个压缩包。

### UE4SS 前置与吧台转向安装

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

### 版本与卸载

V4.2 使用 V4.1 的水平朝向脚本，配合三张 1110 × 2156 透明贴图。此版调整了右腿前倾、双膝交叠和尾巴弧线。侧面与背面为静态立绘，斜看时会有透视变窄的效果。

要卸载，请关闭游戏，将 `FamDirectionTest` 文件夹移出 `ue4ss\Mods`。若按键无响应，可在 `Win64\ue4ss\UE4SS.log` 中搜索 `[FamDirectionTest]`，确认已加载 v4.1 脚本并依次出现 `Front marked` 和 `Side boundary marked`。

角色与原作相关权利归 Alliance Arts Inc. 及相应权利人所有，角色原设计为 odyk。吧台侧身和背身贴图为 AI 辅助绘制的同人作品。吧台材质定位参考了 [Gaiser147 的 PUKEY-Mods](https://github.com/Gaiser147/PUKEY-Mods)。本项目与官方无关联。
