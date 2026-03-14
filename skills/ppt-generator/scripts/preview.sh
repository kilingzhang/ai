#!/bin/bash
# 自动定位并打开最新生成的 PPT
# 支持从任意目录运行，自动查找 output/ 目录

# 找到脚本所在的 skill 根目录
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_DIR="$SKILL_DIR/../../output"

# 如果相对路径不存在，尝试当前工作目录下的 output/
if [ ! -d "$OUTPUT_DIR" ]; then
    OUTPUT_DIR="$(pwd)/output"
fi

if [ ! -d "$OUTPUT_DIR" ]; then
    echo "错误：找不到 output/ 目录（已尝试 $OUTPUT_DIR）"
    echo "请确认已生成 PPT，或在项目根目录下运行此脚本。"
    exit 1
fi

FILE=$(ls -t "$OUTPUT_DIR"/presentation_*.html 2>/dev/null | head -n 1)

if [ -z "$FILE" ]; then
    echo "未发现生成的 PPT 文件（在 $OUTPUT_DIR 中查找）。"
    exit 1
fi

echo "正在预览: $FILE"

if [[ "$OSTYPE" == "darwin"* ]]; then
    open "$FILE"
elif command -v xdg-open &>/dev/null; then
    xdg-open "$FILE"
elif command -v wslview &>/dev/null; then
    wslview "$FILE"
else
    echo "请手动用浏览器打开: $FILE"
fi
