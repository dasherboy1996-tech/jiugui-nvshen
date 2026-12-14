# 酒鬼女神，堂堂脱离纸片人！

《酒鬼女神》（Drunken Goddess Reflux）非官方 Mod。

**[下载三合一更新包](https://github.com/dasherboy1996-tech/jiugui-nvshen/raw/refs/heads/main/Fam-Trio-4.8-1.1-0.9.zip)** · 可单独安装，包含脚本源码和中文说明。

## 尾巴摇摆、逃跑追逐与无尽酒局

**畅饮会暂停本次游戏的存档写入。** 先保存正常进度，备份存档。结束畅饮后请完全退出游戏再重开，回到标题画面不会解除保护。

### 安装

1. Windows Steam 版需先安装 [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/experimental-latest)。关闭游戏，在 Steam 中浏览本地文件，找到 `PUKEY_GODDESS_SHOT_TRICK\Binaries\Win64\ue4ss\Mods`。
2. 完整解压压缩包到独立目录。需要尾巴时双击 `Build-Tail.cmd`，等到绿色的 `OK - 240 frames`。它会用 Windows PowerShell 和随包 C# 源码在解压目录生成动画，预留约 400 MB 空间。只装追逐或畅饮可跳过这一步。
3. 从解压后的 `Mods` 中选取需要的文件夹，放入游戏的 `ue4ss\Mods`。请勿多套一层 Mods。升级前先将同名旧目录移出并保留，需要时复制旧的 `bar-calibration-*.txt` 到新转向目录。卸载时退出游戏，移出对应文件夹，恢复旧版即可。
4. 已装点击互动 v0.3 的玩家可备份 `FamDarling\Scripts\main.lua`，再用 `Source\Darling-compatible.lua` 替换它并改名为 `main.lua`，让尾巴在点击互动时让出贴图。未安装点击互动可略过。

| 模块 | 玩法 |
| --- | --- |
| FamDirectionTest 4.8 | 在吧台正中看向女神按 F7，移到希望切换侧身的位置按 F6 保存。F4 开关摆尾，F5 重标，F8 恢复原版或重新启用。正面会加大摆幅，侧面和背面也会摆动。 |
| FamEscape 1.1 | 对决中点右下角「逃跑」，离座后用 WASD 移动。窥视、走廊脚步和被抓演出后返回酒局。F3 仅用于中断，已结算的酒量不会因此撤销。 |
| FamEndless 0.9 测试版 | 在吧台对话时点「畅饮」，看到保护提示后再选「和梵一决胜负」进入原版对决。双方突破酒量上限，跳过道具与诡计，醉酒效果逐层增加。J 开关随机选酒，喝酒仍由玩家操作。本版针对选酒及 Esc 卡住做了修复，仍需更多实测。 |

畅饮测试键仅在对局中有效。K 切换动画，U 重播，L 切换醉酒特效，P 退出预览。遇到保护失败提示请退出游戏，勿继续对局。

畅饮通过随包的 `guard.ps1` 在本地备份并以只读共享方式保持打开 GameData.sav 和 SystemData.sav，直至游戏进程结束。备份位于 `FamEndless\Backups`，请保留。没有正常存档的玩家请先游玩并存档，重启后再试。游戏更新或其他 Mod 可能影响兼容性。

非官方同人 Mod，角色与游戏素材权利归 Alliance Arts Inc. 及相应权利人所有。


<details>
<summary>点击互动 v0.3、旧版转向 V4.2 与详细前置说明</summary>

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

</details>
