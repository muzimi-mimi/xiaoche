---
name: interactive-diagram
description: 生成美观、离线、单文件的交互式 HTML/SVG 原理图、电路图、波形图与教学图解，并自动提供即时预览。用户要求“画图”“画图解释”“画原理图”“画出等效电路”或“可视化”时必须使用本技能。
---

# 交互式教学图解

## 1. 生成与预览

1. 用 HTML、内联 CSS、矢量 `<svg>` 和原生 JavaScript 生成一个可离线使用的自包含 HTML 文件。禁止依赖外部 CDN、字体、脚本或其他资源。
2. 在当前工作区创建或复用 `./diagrams/`，保存为 `./diagrams/<简短英文名>.html`。
3. 完成下方自检后，若环境支持且用户未禁止弹窗，立即用系统默认浏览器打开成品。Windows 用 `Start-Process -FilePath "<绝对路径>"`，macOS 用 `open "<绝对路径>"`。
4. 在回复中始终附上可点击的 `file:///` 绝对路径链接，例如 `[打开图解](file:///D:/codex/diagrams/bridge.html)`。按实际文件位置生成链接，对空格等字符做 URL 编码。配简明分步解析，把大段说明留在对话中。若无法自动打开，如实说明。

## 2. 统一视觉与交互

每次都用紧凑的三段式卡片。

- **顶部控制栏**保持一行。用高亮按钮切换视图、步骤或状态，例如“直流通路 / 微变等效”“正半周 / 负半周 / +电容滤波”“总览 / ① A1 / ② A2”。右侧放一个简短状态徽章，例如“电压并联负反馈”。窄屏时按钮组横向滚动。
- **中间 SVG 主画布**使用固定比例的 `viewBox`，推荐 `0 0 660 245`。需要并排对照时可用双栏网格 `grid-template-columns: repeat(auto-fit, minmax(300px, 1fr))`。当前部分高亮，非激活部分透明度降至 `0.22`。信号流或电流路径可用流动虚线。关键节点用彩色实心圆点，极性变化用 ⊕ / ⊖ 圆形徽章，多级电路用浅底虚线框分区。
- **底部结论条**只放一行核心公式或一句口诀。切换时用同一个更新函数同步按钮高亮、画布、徽章和结论，加载时初始化默认状态。

## 3. 深浅色与 HTML 骨架

始终用语义 CSS 变量和 `prefers-color-scheme` 自动适配深浅色，避免纯黑文字和纯白背景。按题目填好标题、按钮、SVG 图形、交互逻辑与结论。

```html
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>图解标题</title>
  <style>
    :root {
      --bg: #f1f5f9; --card: #fcfdff; --border: #e2e8f0;
      --fg: #0f172a; --muted: #52637a;
      --primary: #2563eb; --primary-fg: #f8fafc;
      --chart-1: #2563eb; --warning: #d97706; --success: #16a34a; --error: #dc2626;
    }
    @media (prefers-color-scheme: dark) {
      :root {
        --bg: #0b1120; --card: #111827; --border: #1f2937;
        --fg: #f1f5f9; --muted: #94a3b8;
        --primary: #2563eb; --primary-fg: #f8fafc;
        --chart-1: #60a5fa; --warning: #f59e0b; --success: #4ade80; --error: #f87171;
      }
    }
    * { box-sizing: border-box; }
    body { margin: 0; padding: 16px; background: var(--bg); color: var(--fg); font-family: system-ui, -apple-system, sans-serif; }
    .wrap { max-width: 760px; margin: 0 auto; display: flex; flex-direction: column; gap: 10px; }
    .bar { display: flex; flex-wrap: nowrap; align-items: center; justify-content: space-between; gap: 8px; padding-bottom: 8px; border-bottom: 1px solid var(--border); }
    .tabs { display: flex; min-width: 0; gap: 6px; overflow-x: auto; }
    .tab-btn { padding: 5px 10px; border-radius: 6px; font-size: 12px; font-weight: 600; border: 1px solid var(--border); background: var(--card); color: var(--fg); cursor: pointer; white-space: nowrap; }
    .tab-btn.active { background: var(--primary); color: var(--primary-fg); border-color: var(--primary); }
    .badge { flex: none; white-space: nowrap; font-size: 12px; font-family: ui-monospace, monospace; padding: 3px 8px; border-radius: 6px; background: var(--card); border: 1px solid var(--border); color: var(--muted); }
    .canvas { width: 100%; overflow-x: auto; background: var(--card); border: 1px solid var(--border); border-radius: 10px; padding: 8px; }
    svg { width: 100%; min-width: 520px; height: auto; display: block; }
    svg text { font-size: 16px; fill: var(--fg); }
    .tip { padding: 8px 12px; border-radius: 8px; background: var(--card); border: 1px solid var(--border); font-size: 13px; line-height: 1.5; white-space: nowrap; overflow-x: auto; }
    .dimmed { opacity: 0.22; transition: opacity 0.2s; }
    @keyframes flow { from { stroke-dashoffset: 22; } to { stroke-dashoffset: 0; } }
    .flow-line { stroke-dasharray: 7 4; animation: flow 0.9s linear infinite; }
  </style>
</head>
<body>
  <div class="wrap">
    <div class="bar">
      <div class="tabs"><!-- 放置切换按钮 --></div>
      <span id="badge" class="badge">状态标签</span>
    </div>
    <div class="canvas">
      <svg viewBox="0 0 660 245"><!-- 按讲解步骤将图形分组 --></svg>
    </div>
    <div id="tip" class="tip" aria-live="polite">当前模式的核心公式或结论</div>
  </div>
  <script>
    // 绑定按钮事件，更新对应分组、徽章与结论，初始化默认状态。
  </script>
</body>
</html>
```

## 4. SVG 精确绘图

写代码前先规划坐标。

1. 所有 `<text>` 的字号至少为 12，缩放后也要清晰可读。逐个核对 `x`、`y` 和 `text-anchor`（`start`、`middle`、`end`），与元件边框、导线、电源标识及邻近标签至少留出 8～12 px 空白。
2. 导线端点精确落在元件引脚或半径 3～4 的节点圆点上。优先零交叉布线。交叉但不相连时画半圆跳线弧（如 `A 6,6 0 0 1 …`），不留悬空线段。
3. 按图的类型核对工程符号和数值。
   - 运放三角框清楚标出 −、+，核实反相端的上下位置。
   - 三极管 NPN 发射极箭头朝外，PNP 朝内。微变等效电路的 b-e 间为 r_be，c-e 间为菱形受控电流源 βi_b。核对旁路电容 C_e 是否存在、在所分析频段是否有效，再决定是否保留 R_e。
   - 二极管三角底为阳极，竖杠为阴极。整流桥遵循“阴碰阴出正、阳碰阳出负”。
   - 波形与频谱按数学公式计算正弦波峰值、电容充放电曲线和冲激谱线高度，再映射到画布坐标。

## 5. 输出前逐项自检

- 在深浅色和窄屏下查看各状态，确认所有图形、文字都在 `viewBox` 内，无裁切、压线或相互遮挡。
- 逐一点击按钮，检查 `onclick` 或事件监听器关联的 `<g>` / `<div>` 的 `id` 准确匹配，确认高亮、徽章和结论同步切换。
- 核对图中公式、极性、元件数值与分步解答完全一致，断网后仍可交互。
