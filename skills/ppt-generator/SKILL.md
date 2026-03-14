---
name: ppt-generator
description: 将讲稿转换为极简乔布斯风格的 HTML PPT。支持"抽卡模式"，一次生成多个版本供选择。当用户需要制作演示文稿、生成幻灯片、创建 presentation、做 slides，或者提到"乔布斯风格"、"极简 PPT"、"抽卡模式"、"帮我做个演讲"时，主动触发此 skill，不要等用户明确说出 skill 名称。
---

# PPT Generator - Jobs Style

将讲稿转换为极简乔布斯风格的 HTML PPT。支持"抽卡模式"，一次生成多个风格版本供用户选择。

## 讲稿解析原则

拿到讲稿（`.md`、`.txt` 或直接粘贴的文字均可）后，先做结构分析，再映射到 slide 类型：

- **段落边界**：空行、标题级别变化、或语义上的"转折"都代表换 slide
- **内容裁剪**：每张 slide 最多展示 **10–15 个汉字**的主信息，多余的放到辅助说明或直接丢弃（演讲 slide 的核心是提炼，不是搬运）
- **节奏感**：一般每分钟演讲对应 1–2 张 slide；15 分钟讲稿不超过 25 张
- **讲者备注**：如果用户提供了备注，作为 `<details>` 折叠块附在 slide 底部，不影响视觉

## Slide 类型系统

乔布斯演讲有固定的节奏套路，生成时按照以下类型搭配使用：

### 1. 开篇页（Title）
大标题 + 一句副标题，极简留白。
```html
<div class="slide">
  <h1 class="text-8xl font-black mb-6">产品名称</h1>
  <p class="text-2xl text-gray-400">改变一切的那一天</p>
</div>
```

### 2. 金句页（Quote）
单行金句，字数 ≤ 10，用斜体或加粗强调。这是情绪最高点。
```html
<div class="slide">
  <h1 class="text-7xl font-black italic">简单，是终极复杂。</h1>
</div>
```

### 3. 数字页（Stat）
一个巨大数字 + 渐变色 + 极短说明。用于震撼感数据。
```html
<div class="slide">
  <h1 class="text-9xl font-black highlight">1000</h1>
  <p class="text-3xl text-gray-300 mt-4">首歌，装进口袋里</p>
</div>
```

### 4. 对比页（Before/After）
左右或上下两列，Before → After，制造反差。
```html
<div class="slide">
  <div class="flex gap-16 items-center">
    <div class="text-center opacity-40">
      <p class="text-5xl font-bold line-through">笨重</p>
      <p class="text-xl text-gray-500 mt-2">传统方案</p>
    </div>
    <div class="text-5xl text-gray-400">→</div>
    <div class="text-center">
      <p class="text-5xl font-bold highlight">优雅</p>
      <p class="text-xl text-gray-400 mt-2">我们的方案</p>
    </div>
  </div>
</div>
```

### 5. 过渡页（Transition）
纯文字，用于章节切换或铺垫悬念，留白感强。
```html
<div class="slide">
  <p class="text-4xl text-gray-400 italic">还有一件事……</p>
</div>
```

### 6. 列表页（List）
最多 3 条，每条简短，适合罗列要点（尽量少用，不超过总 slide 的 20%）。
```html
<div class="slide">
  <h2 class="text-5xl font-black mb-10">三个原则</h2>
  <ul class="text-3xl text-gray-300 space-y-6 text-left">
    <li>→ 简单</li>
    <li>→ 专注</li>
    <li>→ 精准</li>
  </ul>
</div>
```

## 抽卡模式：版本差异化策略

`--copies` 参数（默认 3）控制生成几个版本。每个版本在**叙事策略**上不同，而不只是改改词语：

| 版本 | 策略 | 适合场景 |
|------|------|----------|
| A（逻辑型） | 以数据和推理为主线，用 Stat 页和 Before/After 页驱动说服 | 投资人、技术评审 |
| B（情感型） | 以故事和金句为主线，多用 Quote 页，少用数字 | 用户大会、团队激励 |
| C（悬念型） | 多用过渡页和反问句，制造"揭晓"节奏 | 发布会、媒体发布 |

如果 `--copies > 3`，从第 4 个版本起可以混搭策略或调整 slide 顺序。

## Workflow

1. **解析讲稿**：识别结构，提炼每段核心信息（≤15 字），判断对应 slide 类型
2. **确认数量**：根据内容长度估算 slide 数，告知用户（如需调整可以说）
3. **生成 PPT**：读取 `templates/base.html`，填充 `{{TITLE}}` 和 `{{SLIDES_CONTENT}}`，在 `output/` 目录生成 `presentation_A.html`、`presentation_B.html` 等（用字母而非数字，对应版本策略）
4. **预览**：生成完成后，自动运行 `scripts/preview.sh`（脚本会自适应路径），或提示用户自行打开

## Template

读取并使用 `templates/base.html`，替换两个占位符：
- `{{TITLE}}`：演讲标题
- `{{SLIDES_CONTENT}}`：所有 `<div class="slide">...</div>` 拼接

模板已内置：纯黑背景、渐变高亮、键盘导航、页码显示、Scroll snap 分页。

## Usage Example

```bash
# 基本使用（默认生成 A/B/C 三版）
/ppt-generator --input my-script.md

# 指定生成份数
/ppt-generator --input my-script.md --copies 5

# 也可以直接粘贴讲稿内容，不需要文件
/ppt-generator 下面是我的讲稿：[粘贴内容]
```

## Files Structure

```
ppt-generator/
├── SKILL.md           # This file
├── scripts/
│   └── preview.sh     # 自动定位并打开最新生成的 PPT
└── templates/
    └── base.html      # HTML 基础模板
```
