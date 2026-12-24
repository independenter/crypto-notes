# -*- coding: utf-8 -*-
"""从 GM/T 0004-2012 的 md 转录里机械提取附录 A 的中间值表，生成 anchors.py。

人工抄写长表必错（本文件诞生前，手抄的期望值连错三次），所以期望值一律由脚本提取。
只用经比对确认无 OCR 错误的表（逐格结论见 NOTES.md）：
示例 1 的 W、W' 与逐轮表的前三轮（j=0,1,2）；示例 2 第 1 块的 W[16..67]、W' 与全部逐轮值。
运行：python -I extract_anchors.py "<md 路径>" anchors.py
"""
import html
import re
import sys

src, dst = sys.argv[1], sys.argv[2]
md = open(src, encoding="utf-8").read()
tables = []
for m in re.finditer(r"<table.*?</table>", md, flags=re.S):
    tables.append([html.unescape(c).strip() for c in re.findall(r"<td>(.*?)</td>", m.group(0), flags=re.S)])


def rows9(c):
    """9 列的逐轮表（首列是 j）去掉 j 列。"""
    return [c[r + 1:r + 9] for r in range(0, len(c) - 8, 9)]


def text(cells):
    return " ".join(cells)


# 表的编号见 NOTES.md「表格布局」。
W1 = tables[1][:68]                                   # A.1.3 W_0..W_67（表尾另有 4 个空格）
WP1 = tables[2]                                       # A.1.3 W'_0..W'_63
R1 = rows9(tables[3][18:]) + rows9(tables[4])[:1]    # A.1.4 逐轮 j=0,1,2（去掉表头与初值行；j=2 在续页首行）
W2 = tables[8][8:56] + tables[8][56:60]               # A.2.3 第 1 块 W_16..W_67（md 丢了 W_8..W_15 一行）
WP2 = tables[8][64:128]                               # A.2.3 第 1 块 W'_0..W'_63
R2 = rows9(tables[9][18:]) + rows9(tables[10])        # A.2.4 第 1 块逐轮（去掉表头与初值行）
assert (len(W1), len(WP1), len(R1), len(W2), len(WP2), len(R2)) == (68, 64, 3, 52, 64, 64), \
    (len(W1), len(WP1), len(R1), len(W2), len(WP2), len(R2))
assert tables[8][56:64][4:] == [""] * 4 and len(tables[8]) == 128, tables[8][56:64]

with open(dst, "w", encoding="utf-8") as f:
    f.write("# 由 extract_anchors.py 生成，勿手改。来源：GM/T 0004-2012 md 附录 A（仅取经比对无 OCR 错的表）。\n")
    f.write("W = %r\n" % text(W1))
    f.write("WP = %r\n" % text(WP1))
    f.write("R1_J012 = %r\n" % text([x for r in R1 for x in r]))
    f.write("W2_FROM16 = %r\n" % text(W2))
    f.write("WP2_BLOCK1 = %r\n" % text(WP2))
    f.write("R2_BLOCK1 = %r\n" % text([x for r in R2 for x in r]))
print("written", dst)
