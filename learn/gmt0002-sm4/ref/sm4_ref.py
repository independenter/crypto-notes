# -*- coding: utf-8 -*-
"""GM/T 0002-2012 SM4 分组密码算法：Python 参考实现（先验证、后转写成 Lean）。

逐条对应条文编号，供 learn/gmt0002-sm4/Gmt0002.lean 转写前核对取值与中间结果。
运行：python -I sm4_ref.py
"""

import random

M = 0xFFFFFFFF

# 6.2(1) S 盒：按原文 16×16 排印（行 = 高 4 位，列 = 低 4 位）。
# 注意：GM-Standards 的 md 转录在第 1 行第 6 列（16）印作 64、第 4 行第 3 列（43）印作 EC，
# 均为 OCR 错误；下表为 GB/T 32907-2016 的值（04 / FC），由附录 A 全部中间值验证。
SBOX = bytes.fromhex(
    "d690e9fecce13db716b614c228fb2c05"
    "2b679a762abe04c3aa44132649860699"
    "9c4250f491ef987a33540b43edcfac62"
    "e4b31ca9c908e89580df94fa758f3fa6"
    "4707a7fcf37317ba83593c19e6854fa8"
    "686b81b27164da8bf8eb0f4b70569d35"
    "1e240e5e6358d1a225227c3b01217887"
    "d40046579fd327524c3602e7a0c4c89e"
    "eabf8ad240c738b5a3f7f2cef96115a1"
    "e0ae5da49b341a55ad933230f58cb1e3"
    "1df6e22e8266ca60c02923ab0d534e6f"
    "d5db3745defd8e2f03ff6a726d6c5b51"
    "8d1baf92bbddbc7f11d95c411f105ad8"
    "0ac13188a5cd7bbd2d74d012b8e5b4b0"
    "8969974a0c96777e65b9f109c56ec684"
    "18f07dec3adc4d2079ee5f3ed7cb3948")

# 7.3(2) 系统参数 FK。
FK = (0xA3B1BAC6, 0x56AA3350, 0x677D9197, 0xB27022DC)


# 3 符号 <<<i：32 位循环左移。
def rotl(x, i):
    return ((x << i) | (x >> (32 - i))) & M


# 6.2(1) 非线性变换 τ：4 个并行的 S 盒。
def tau(a, sbox=SBOX):
    return (sbox[(a >> 24) & 0xFF] << 24) | (sbox[(a >> 16) & 0xFF] << 16) | \
           (sbox[(a >> 8) & 0xFF] << 8) | sbox[a & 0xFF]


# 6.2(2) 线性变换 L。
def L(b):
    return b ^ rotl(b, 2) ^ rotl(b, 10) ^ rotl(b, 18) ^ rotl(b, 24)


# 6.2 合成置换 T = L ∘ τ。
def T(a, sbox=SBOX):
    return L(tau(a, sbox))


# 7.3(1) 线性变换 L' 与合成置换 T'。
def Lp(b):
    return b ^ rotl(b, 13) ^ rotl(b, 23)


def Tp(a, sbox=SBOX):
    return Lp(tau(a, sbox))


# 6.1 轮函数 F。
def F(x0, x1, x2, x3, rk, sbox=SBOX):
    return x0 ^ T(x1 ^ x2 ^ x3 ^ rk, sbox)


# 7.3(3) 固定参数 CK：ck_{i,j} = (4i + j) × 7 mod 256。
# 原文印作 mod 356，为印刷错误（mod 256 才与文中列出的 32 个 CK 值逐项一致）。
def ck(i):
    return tuple((4 * i + j) * 7 % 256 for j in range(4))


CK = tuple(int.from_bytes(bytes(ck(i)), "big") for i in range(32))

CK_TEXT = [int(x, 16) for x in """00070E15 1C232A31 383F464D 545B6269 70777E85 8C939AA1 A8AFB6BD C4CBD2D9
E0E7EEF5 FC030A11 181F262D 343B4249 50575E65 6C737A81 888F969D A4ABB2B9
C0C7CED5 DCE3EAF1 F8FF060D 141B2229 30373E45 4C535A61 686F767D 848B9299
A0A7AEB5 BCC3CAD1 D8DFE6ED F4FB0209 10171E25 2C333A41 484F565D 646B7279""".split()]


# 7.3 密钥扩展算法：返回 (rk_0, …, rk_31)。
def key_expansion(mk, sbox=SBOX):
    K = [mk[i] ^ FK[i] for i in range(4)]
    rk = []
    for i in range(32):
        K.append(K[i] ^ Tp(K[i + 1] ^ K[i + 2] ^ K[i + 3] ^ CK[i], sbox))
        rk.append(K[i + 4])
    return rk


# 附录 A.2 的百万次迭代在纯 Python 下约 4 分钟，加 T 表快速路径（T0..T3 把 S 盒与 L 合成查表）。
# 快速路径先用 3 条向量与 encrypt_words 逐位比对（见 selftest），一致后才用于跑百万次。
def build_ttables():
    return [[L(rotl(x, 8 * (3 - i))) for x in SBOX] for i in range(4)]


_TT = build_ttables()


def encrypt_words_fast(key_words, pt_words, rk=None):
    if rk is None:
        rk = key_expansion(key_words)
    x0, x1, x2, x3 = pt_words
    t0, t1, t2, t3 = _TT
    for rk_i in rk:
        a = (x1 ^ x2 ^ x3 ^ rk_i) & 0xFFFFFFFF
        ta = (t0[(a >> 24) & 0xFF] ^ t1[(a >> 16) & 0xFF] ^ t2[(a >> 8) & 0xFF] ^ t3[a & 0xFF]) & 0xFFFFFFFF
        x0, x1, x2, x3 = x1, x2, x3, (x0 ^ ta) & 0xFFFFFFFF
    return (x3, x2, x1, x0)


# 7.1 加密算法：32 次迭代 + 反序变换 R。返回 (密文 4 字, 全部中间状态 X_0..X_35)。
def encrypt_words(mk, pt, sbox=SBOX):
    rk = key_expansion(mk, sbox)
    X = list(pt)
    for i in range(32):
        X.append(F(X[i], X[i + 1], X[i + 2], X[i + 3], rk[i], sbox))
    # 原文印作 (X36, X34, X35, X32)，为笔误；附录 A 的密文对应 (X35, X34, X33, X32)。
    return (X[35], X[34], X[33], X[32]), X


# 7.2 解密算法：结构同加密，轮密钥逆序 (rk_31, …, rk_0)。
def decrypt_words(mk, ct):
    rk = key_expansion(mk)
    X = list(ct)
    for i in range(32):
        X.append(F(X[i], X[i + 1], X[i + 2], X[i + 3], rk[31 - i]))
    return (X[35], X[34], X[33], X[32])


def words_of(bs):
    return tuple(int.from_bytes(bs[4 * i:4 * i + 4], "big") for i in range(4))


def bytes_of(ws):
    return b"".join(w.to_bytes(4, "big") for w in ws)


def encrypt(key, pt):
    return bytes_of(encrypt_words(words_of(key), words_of(pt))[0])


def decrypt(key, ct):
    return bytes_of(decrypt_words(words_of(key), words_of(ct)))


def selftest():
    ok = True

    def check(name, got, want):
        nonlocal ok
        good = got == want
        ok &= good
        print(f"[{'PASS' if good else 'FAIL'}] {name}" + ("" if good else f"\n    got  {got}\n    want {want}"))

    # 6.2 注：Sbox(EF) = 84。
    check("6.2 注 Sbox(EF)=84", SBOX[0xEF], 0x84)
    # 7.3(3)：CK 公式 mod 256 与文中列出的 32 个值一致；mod 356 不一致。
    check("7.3(3) CK 公式 = 文中 CK 表", list(CK), CK_TEXT)
    check("7.3(3) mod 356 与 CK 表不一致（原文印刷错误）",
          any((4 * i + j) * 7 % 356 != CK_TEXT[i] >> (24 - 8 * j) & 0xFF for i in range(32) for j in range(4)), True)

    key = pt = bytes.fromhex("0123456789ABCDEFFEDCBA9876543210")
    ct, X = encrypt_words(words_of(key), words_of(pt))
    rk = key_expansion(words_of(key))
    # 附录 A.1：32 个轮密钥。
    rk_text = [int(x, 16) for x in """F12186F9 41662B61 5A6AB19A 7BA92077 367360F4 776A0C61 B6BB89B3 24763151
A520307C B7584DBD C30753ED 7EE55B57 6988608C 30D895B7 44BA14AF 104495A1
D120B428 73B55FA3 CC874966 92244439 E89E641F 98CA015A C7159060 99E1FD2E
B79BD80C 1D2115B0 0E228AEB F1780C81 428D3654 62293496 01CF72E5 9124A012""".split()]
    check("附录 A.1 全部 32 个轮密钥", rk, rk_text)
    # 附录 A.1：每轮输出状态 X[4]..X[35]。
    x_text = [int(x, 16) for x in """27FAD345 A18B4CB2 11C1E22A CC13E2EE F87C5BD5 33220757 77F4C297 7A96F2EB
27DAC07F 42DD0F19 B8A5DA02 907127FA 8B952B83 D42B7C59 2FFC5831 F69E6888
AF2432C4 ED1EC85E 55A3BA22 124B18AA 6AE7725F F4CBA1F9 1DCDFA10 2FF60603
EFF24FDC 6FE46B75 893450AD 7B938F4C 536E4246 86B3E94F D206965E 681EDF34""".split()]
    check("附录 A.1 全部 32 个中间状态 X[4..35]", X[4:], x_text)
    check("附录 A.1 密文", bytes_of(ct), bytes.fromhex("681EDF34D206965E86B3E94F536E4246"))
    check("7.2 解密回代", decrypt(key, encrypt(key, pt)), pt)

    # 快速路径与参考实现逐位一致（2 条向量 + 50 组随机），一致后才用于跑百万次。
    random.seed(4)
    fast_bad = 0
    for k_, m_ in [(key, pt),
                   (bytes.fromhex("95F28D1231BB9EE5F01DDF2E3148CF41"),
                    bytes.fromhex("86D8B22769B1E2A02A2E66642C7CC5AE"))] + \
                  [(random.randbytes(16), random.randbytes(16)) for _ in range(50)]:
        if bytes_of(encrypt_words_fast(words_of(k_), words_of(m_))) != encrypt(k_, m_):
            fast_bad += 1
    check("T 表快速路径 == encrypt_words（2 向量 + 50 随机）", fast_bad, 0)

    # 附录 A.2：固定密钥反复加密 1 000 000 次（T 表快速路径，轮密钥只展开一次）。
    import sys
    print("[....] 附录 A.2 一百万次迭代（T 表快速路径）")
    kws = words_of(key)
    rk0 = key_expansion(kws)
    x = pt
    for i in range(1_000_000):
        x = bytes_of(encrypt_words_fast(kws, words_of(x), rk0))
        if (i + 1) % 100_000 == 0:
            sys.stdout.write("\r       进度: %d/100 万 (%d%%)" % ((i + 1) // 100_000, (i + 1) // 10_000))
            sys.stdout.flush()
    sys.stdout.write("\r" + " " * 40 + "\r")
    check("附录 A.2 一百万次迭代", x, bytes.fromhex("595298C7C6FD271F0402F804C33D3F66"))

    # 独立来源：送检材料附录 2 的 SM4-ECB 自检向量（KatVectors.java）。
    check("KatVectors SM4-ECB", encrypt(bytes.fromhex("95F28D1231BB9EE5F01DDF2E3148CF41"),
                                        bytes.fromhex("86D8B22769B1E2A02A2E66642C7CC5AE")),
          bytes.fromhex("5ED05EC9EEDE041DFB1C9FAA04872C18"))

    # 用 md 转录表（含两处 OCR 错）会得到错误密文——departure 1 的证据。
    bad = bytearray(SBOX)
    bad[0x16], bad[0x43] = 0x64, 0xEC
    wrong = bytes_of(encrypt_words(words_of(key), words_of(pt), bytes(bad))[0])
    check("md 转录的 S 盒（64/EC）得到的密文", wrong, bytes.fromhex("1FC1042F3084B62D56C4A9E18CA05C69"))
    check("md 转录的 S 盒得不到附录 A 的密文", wrong != bytes_of(ct), True)
    print("ALL PASS" if ok else "SOME FAILED")
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if selftest() else 1)
