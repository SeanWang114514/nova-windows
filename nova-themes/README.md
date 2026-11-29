# Nova Mono 黑白主题（深色 / 浅色）

给 [Nova 星语输入法](https://github.com/nova-ime/nova-windows) 做的两套**纯黑白**主题：

| 文件 | 主题编号 | 对应 |
| --- | --- | --- |
| `mono-dark.yaml` | `mono-dark` | 深色（跟随系统深色时用） |
| `mono-light.yaml` | `mono-light` | 浅色（跟随系统浅色时用） |

![预览](preview/hero.png)

<sub>左：Mono 深色　右：Mono 浅色。样例就是 Nova 设置里的主题预览内容（词块树 + 普通候选列表）。</sub>

## 装

主题是**纯数据**，不用编译。两种办法挑一个：

**A. 脚本（推荐）**

```powershell
# 只复制主题文件
powershell -ExecutionPolicy Bypass -File .\install.ps1

# 复制 + 直接把「跟随系统」的深/浅色都指向 Mono
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Apply
```

**B. 手动**

把 `mono-dark.yaml`、`mono-light.yaml` 复制到：

```
%APPDATA%\Nova\nova_themes\
```

（如果设过 `HKCU\Software\Nova\RimeUserDir`，就是 `<那个目录>\nova_themes\`。）

然后打开 **Nova 设置 → 外观 / 主题**，选「Mono 深色」或「Mono 浅色」。主题文件改完不用重启，面板一秒内自己重读。

## 跟随系统

Nova 的「跟随系统」用两个注册表值决定深/浅各用哪套：

```
HKCU\Software\Nova
  NovaTheme       = auto            主题编号，或 auto（跟随系统）
  NovaThemeDark   = mono-dark       跟随系统深色时用哪套
  NovaThemeLight  = mono-light      跟随系统浅色时用哪套
```

`install.ps1 -Apply` 会把后两个指到 Mono。想退回原版：`NovaThemeDark = dark`、`NovaThemeLight = light`，或者直接删掉这两个值。

## 改了什么

改造前是**五色词块**（蓝 / 紫 / 橙 / 绿 + 黄色焦点），颜色本身就是状态提示，但一片彩色：

![改造前后](preview/compare.png)

改造后只动 `colors` 和 `shape`，**不动布局代码、不动字母行、不动词块树结构**：

1. **颜色换成灰度阶梯**。四种词块状态不再靠色相，靠明度：越亮（深色主题）/ 越深（浅色主题）= 越该看一眼。
2. **焦点词块反白**，成为整块面板唯一的最强对比（深色 13.4:1 / 浅色 11.4:1）。这是从雾凇拼音的 proof 反色块学来的：不去加粗、不去加下划线，因为那会让整行字宽和基线抖动。反白没有用到纯白/纯黑，原因见下面的「取舍」。
3. **收紧几何**：行高 `1.5 → 1.35`、词块高 `1.6 → 1.35`、间距 `12 → 8`、留白 `10 → 8`、底板圆角 `10 → 8`。原本偏松，接近 1.35 之后更像成品输入法。
4. **词频比例没开**（`show_share` 是布局层的事，主题管不到）。黑白里那根比例条是纯噪音，需要的话在方案里调。

参考的其他输入法：Windows 11 微软拼音（最克制：浅底 + 焦点浅灰圆角块 + 序号弱灰）、微信输入法（无边框感、大间距、中等字重）、搜狗（彩色胶囊渐变，已过时，只取「简约白」这一层）、雾凇拼音（反色块）。

## 数据

深色（Lab L* / 与词块文字的对比度）：

| 词块 | 颜色 | L* | 文字对比度 |
| --- | --- | --- | --- |
| 普通 blue | `#3a3a3a` | 24 | 9.7 |
| 选过的 green | `#474747` | 30 | 7.9 |
| 改过的 purple | `#525252` | 35 | 6.7 |
| 拿不准的 orange | `#666666` | 43 | 4.9 |
| 焦点 focus | `#dcdcdc` | 88 | 13.4（反白） |

浅色：

| 词块 | 颜色 | L* | 文字对比度 |
| --- | --- | --- | --- |
| 普通 blue | `#dedede` | 88 | 12.9 |
| 选过的 green | `#d6d6d6` | 86 | 12.0 |
| 改过的 purple | `#cbcbcb` | 82 | 10.7 |
| 拿不准的 orange | `#b4b4b4` | 73 | 8.4 |
| 焦点 focus | `#3a3a3a` | 24 | 11.4（反白） |

主题引擎自带的全部对比度检查（`nova_ui_theme_check`）两套都过：词块文字 ≥3、焦点 ≥4.5、正文/备选格 ≥4.5、正文/底板 ≥4.5、次要文字/备选格 ≥3。

## 两个必须知道的取舍

**1. 面板没有底板，词块是浮在应用背景上的。**

Nova 的候选面板是透明窗口（`WeaselPanel::DoPaint` 里 `Clear(0,0,0,0)`），只有普通候选列表画底板，词块树那部分不画。所以词块要同时能压在白色应用（Word）和黑色应用（VS Code 深色）上看清楚，灰度只能取中间调，不能像彩色主题那样随便挑。

![四种背景](preview/matrix.png)

焦点块也受这条约束：反白**没有用纯白 / 纯黑**，而是 `#dcdcdc` / `#3a3a3a`。纯白焦点压在白色应用（Word 浅色）上只有 1.05:1，块会整个化掉、只剩一行深色字；`#dcdcdc` 是 1.37:1，仍然看得出是一个块。浅色主题同理：纯黑焦点压在 VS Code 深色上会化掉，`#3a3a3a` 不会。代价是焦点对比从 17.3 降到 13.4，依然是面板里最强的一处对比，远高于 4.5 的焦点要求。这种「深色主题 + 白色应用」的错配在 Windows 深色 + 浅色 Word 下很常见，所以按最坏情况取。

**2. 主题编辑器会提示「几种词块颜色太像」。**

引擎里有个 CIE Lab 检查（`kToneDistance = 15`）：任意两种词块颜色的 Lab 距离小于 15 就提示「不容易分清」。纯灰度在「文字对比度 ≥3」的约束下最多只能排出约 20 个 L* 单位的跨度，四种状态两两都拉开 15 是做不到的（红绿蓝那种色相差异不占 L* 预算）。

实测两套各有 5 对落在 15 以下（深色：blue/green 5.7、purple/green 4.7、blue/purple 10.5、purple/orange 8.3、orange/green 13.0）。

这只是**主题编辑器窗口底部**的提示（`WeaselDeployer` 的 `refresh_problems`），选中主题正常打字时看不到，也不影响加载。想要它消失，就得把四种状态拉成 `#3a3a3a → #4f4f4f → #666666 → #7d7d7d` 这样的硬阶梯，代价是「拿不准」那个块会明显变亮、整体没那么沉。两边只能选一边，这里选了好看的那边。

## 文件

```
nova-themes/
  mono-dark.yaml     深色主题
  mono-light.yaml    浅色主题
  install.ps1        复制到用户目录（可选 -Apply 设注册表）
  preview/           hero.png  compare.png  matrix.png
```

## 许可

主题文件跟 Nova 本体一致：GPL-3.0。
