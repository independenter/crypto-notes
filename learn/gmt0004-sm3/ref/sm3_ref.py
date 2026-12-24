# -*- coding: utf-8 -*-
"""GM/T 0004-2012 SM3 密码杂凑算法：Python 参考实现（先验证、后转写成 Lean）。

逐条对应条文编号，供 learn/gmt0004-sm3/Gmt0004.lean 转写前核对取值与中间结果。
注意：GM-Standards 的 md 转录在第 6→7 页交界丢失了 5.3.2(b) 的 W_j 公式与 5.3.3 的
SS1/SS2/TT1/TT2 及轮更新公式；本实现按附录 A 的中间值表逐位还原，并由
GB/T 32905 附录 A 与送检材料自检向量（两条独立来源）验证。
运行：python -I sm3_ref.py
"""

# 4.1 初始值 IV。
IV = (0x7380166F, 0x4914B2B9, 0x172442D7, 0xDA8A0600, 0xA96F30BC, 0x163138AA, 0xE38DEE4D, 0xB0FB0E4E)


# 3 符号 <<k：32 位循环左移。
def rotl(x, k):
    k %= 32
    return ((x << k) | (x >> (32 - k))) & 0xFFFFFFFF if k else x


# 4.2 常量 T_j。
def T(j):
    return 0x79CC4519 if j < 16 else 0x7A879D8A


# 4.3 布尔函数 FF_j、GG_j。
def FF(j, x, y, z):
    return (x ^ y ^ z) if j < 16 else ((x & y) | (x & z) | (y & z))


def GG(j, x, y, z):
    return (x ^ y ^ z) if j < 16 else ((x & y) | ((~x & 0xFFFFFFFF) & z))


# 4.4 置换函数 P0、P1。
def P0(x):
    return x ^ rotl(x, 9) ^ rotl(x, 17)


def P1(x):
    return x ^ rotl(x, 15) ^ rotl(x, 23)


# 5.2 填充：末尾添 1，再添 k 个 0 使 l + 1 + k ≡ 448 (mod 512)，再添 64 位长度。
def pad(m):
    k = (447 - 8 * len(m)) % 512          # 比特数：满足 l+1+k ≡ 448 (mod 512) 的最小非负整数
    return m + b"\x80" + b"\x00" * ((k - 7) // 8) + (8 * len(m)).to_bytes(8, "big")


# 5.3.2 消息扩展：返回 W_0..W_67。
def expand(block):
    W = [int.from_bytes(block[4 * i:4 * i + 4], "big") for i in range(16)]
    for j in range(16, 68):
        W.append(P1(W[j - 16] ^ W[j - 9] ^ rotl(W[j - 3], 15)) ^ rotl(W[j - 13], 7) ^ W[j - 6])
    return W


# 5.3.3 压缩函数 CF：返回 (V^(i+1), 逐轮寄存器 j=0..63)。
def CF(V, block):
    W = expand(block)
    Wp = [W[j] ^ W[j + 4] for j in range(64)]
    A, B, C, D, E, F, G, H = V
    rows = []
    for j in range(64):
        SS1 = rotl((rotl(A, 12) + E + rotl(T(j), j % 32)) & 0xFFFFFFFF, 7)
        SS2 = SS1 ^ rotl(A, 12)
        TT1 = (FF(j, A, B, C) + D + SS2 + Wp[j]) & 0xFFFFFFFF
        TT2 = (GG(j, E, F, G) + H + SS1 + W[j]) & 0xFFFFFFFF
        D, C, B, A = C, rotl(B, 9), A, TT1
        H, G, F, E = G, rotl(F, 19), E, P0(TT2)
        rows.append((A, B, C, D, E, F, G, H))
    return tuple((x ^ y) & 0xFFFFFFFF for x, y in zip(V, (A, B, C, D, E, F, G, H))), rows


# 5.3.1 迭代压缩 + 5.4 杂凑值。
def sm3(m, trace=False):
    P = pad(m)
    V = IV
    traces = []
    for i in range(len(P) // 64):
        V, rows = CF(V, P[64 * i:64 * i + 64])
        traces.append(rows)
    out = b"".join(x.to_bytes(4, "big") for x in V)
    return (out, traces) if trace else out


def words_of(hexstr):
    return [int(x, 16) for x in hexstr.split()]


def hexs(xs):
    return " ".join("%08x" % x for x in xs)


def load_anchors():
    """按路径加载同目录的 anchors.py（python -I 隔离模式下脚本目录不在 sys.path 里）。"""
    import importlib.util
    import os
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "anchors.py")
    spec = importlib.util.spec_from_file_location("sm3_anchors", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def selftest():
    anchors = load_anchors()
    ok = True

    def check(name, got, want):
        nonlocal ok
        good = got == want
        ok &= good
        print(f"[{'PASS' if good else 'FAIL'}] {name}" + ("" if good else f"\n    got  {got}\n    want {want}"))

    # 4.2 常量。
    check("4.2 T_j", [T(0), T(15), T(16), T(63)], [0x79CC4519] * 2 + [0x7A879D8A] * 2)

    # 5.2 填充：附录 A.1.2 与 A.2.2。
    check("5.2 填充 A.1.2（abc）", pad(b"abc"), bytes.fromhex("61626380" + "00" * 56 + "00000018"))
    check("5.2 填充 A.2.2（abcd×16）", pad(b"abcd" * 16),
          b"abcd" * 16 + bytes.fromhex("80000000" + "00" * 56 + "00000200"))
    allpads = all(len(pad(b"\x5a" * L)) % 64 == 0 and int.from_bytes(pad(b"\x5a" * L)[-8:], "big") == 8 * L
                  and pad(b"\x5a" * L)[:L] == b"\x5a" * L and pad(b"\x5a" * L)[L] == 0x80 for L in range(0, 400))
    check("5.2 填充 长度 0..399 全部合法", allpads, True)

    # 附录 A.1：消息 "abc"。
    out, tr = sm3(b"abc", trace=True)
    check("附录 A.1.5 杂凑值 = GB/T 32905 附录 A 公开值", out.hex(),
          "66c7f0f462eeedd9d1f2d46bdc10e4e24167c4875cf2f7a2297da02b8f4ba8e0")
    W = expand(pad(b"abc")[:64])
    check("附录 A.1.3 W_0..W_67", hexs(W), anchors.W)
    Wp = [W[j] ^ W[j + 4] for j in range(64)]
    check("附录 A.1.3 W'_0..W'_63", hexs(Wp), anchors.WP)
    flat = [x for r in tr[0] for x in r]
    check("附录 A.1.4 第 0..2 轮寄存器", hexs(flat[0:24]), anchors.R1_J012)
    check("5.3.3 轮更新 B←A（第 j 轮的 A = 第 j+1 轮的 B，63 处）",
          all(tr[0][j][0] == tr[0][j + 1][1] for j in range(63)), True)
    check("5.3.3 轮更新 C←B<<<9、G←F<<<19（63 处）",
          all(tr[0][j + 1][2] == rotl(tr[0][j][1], 9) and tr[0][j + 1][6] == rotl(tr[0][j][5], 19)
              for j in range(63)), True)
    check("5.3.3 V^(i+1) = ABCDEFGH ⊕ V^(i)", out.hex(), b"".join((x ^ y).to_bytes(4, "big") for x, y in zip(tr[0][63], IV)).hex())
    # md 的 A.1.4 第 63 轮行有 3 格 OCR 错：C（c5d696bc→c6d696bc）、D（069ac2e2→069ae2e2）、F（1ac3cf08→4ac3cf08）。
    md63 = "1547e69b 2bfa5f60 c5d696bc 069ac2e2 e808f43b 1ac3cf08 caf04e66 3fb0a6ae".split()
    check("md A.1.4 第 63 轮行恰有 C、D、F 三处 OCR 错", [i for i in range(8) if md63[i] != "%08x" % flat[63 * 8 + i]], [2, 3, 5])

    # 附录 A.2：512 比特消息 "abcd"×16。
    out2, tr2 = sm3(b"abcd" * 16, trace=True)
    check("附录 A.2.5 杂凑值", out2.hex(),
          "debe9ff92275b8a138604889c18e5a4d6fdb70e5387e5765293dcba39c0c5732")
    flat1 = [x for r in tr2[0] for x in r]
    check("附录 A.2.4 第 1 块逐轮寄存器（64 轮 × 8）", hexs(flat1), anchors.R2_BLOCK1)
    # md 的 A.2.3 第 1 块 W 表丢了 W_8..W_15 一行，只能取 W_16..W_67；W' 表完好。
    W2 = expand(pad(b"abcd" * 16)[:64])
    check("附录 A.2.3 第 1 块 W_16..W_67", hexs(W2[16:]), anchors.W2_FROM16)
    check("附录 A.2.3 第 1 块 W'_0..W'_63", hexs(w ^ v for w, v in zip(W2, W2[4:])), anchors.WP2_BLOCK1)

    # 独立来源：送检材料附录 2 的 SM3 自检向量（KatVectors.java）。
    check("KatVectors SM3 自检", sm3(bytes.fromhex("8088C96CFFC32D3FC8E2A3A67A58E051")).hex(),
          "7085751f9c159ff2bf5be399cea5bc2786c68dca4656ffcff00024e2ad0302f9")
    check("KatVectors GB/T 32905 附录A", sm3(bytes.fromhex("616263")).hex(),
          "66c7f0f462eeedd9d1f2d46bdc10e4e24167c4875cf2f7a2297da02b8f4ba8e0")
    print("ALL PASS" if ok else "SOME FAILED")
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if selftest() else 1)
