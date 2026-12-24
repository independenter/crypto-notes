# -*- coding: utf-8 -*-
"""GM/T 0003-2012 SM2 椭圆曲线公钥密码算法：Python 参考实现（先验证、后转写成 Lean）。

逐条对应条文编号，供 learn/gmt0003-sm2/Gmt0003.lean 转写前核对取值与中间结果。
覆盖：0003.5 §2（推荐曲线参数）、0003.1 §3.2.1/§3.2.3/§3.2.4（曲线、点加、多倍点）、
0003.1 §4.2.2/§4.2.3/§4.2.9（整数 ↔ 字节串、点到字节串）、
0003.2 §5.5/§6.1/§7.1（Z_A、签名生成、签名验证）、
0003.4 §5.4.3/§6.1/§7.1（KDF、加密、解密）。杂凑函数复用 gmt0004-sm3 的参考实现。
运行：python -I sm2_ref.py
"""
import importlib.util
import os


def _load_sm3():
    """按路径加载兄弟工作区的 sm3_ref.py（python -I 隔离模式下脚本目录不在 sys.path 里）。"""
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), os.pardir, os.pardir,
                        "gmt0004-sm3", "ref", "sm3_ref.py")
    spec = importlib.util.spec_from_file_location("sm3_ref", os.path.normpath(path))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.sm3


sm3 = _load_sm3()

# 0003.5 §2：推荐曲线参数（256 位素域）。
# md 转录的参数区有印刷错误（p、n 首组各丢一个字符，a 印成 p，b 两字，x_G 与 y_G 各一处），
# 下列取值由「基点在曲线上 + n·G = O + 两条 KAT」锁定，详见 selftest 末尾。
P = 0xFFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00000000FFFFFFFFFFFFFFFF
A = P - 3
B = 0x28E9FA9E9D9F5E344D5A9E4BCF6509A7F39789F515AB8F92DDBCBD414D940E93
N = 0xFFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFF7203DF6B21C6052B53BBF40939D54123
GX = 0x32C4AE2C1F1981195F9904466A39C9948FE30BBFF2660BE1715A4589334C74C7
GY = 0xBC3736A2F4F6779C59BDCEE36B692153D0A9877CC62A474002DF32E52139F0A0
STD = (P, A, B, N, (GX, GY))            # 0003.1 §5.2.1：系统参数 (p, a, b, n, G)

# 0003.2 附录 A.2 与 0003.4 附录 A.2 示例 2 共用的 256 位测试曲线。
T256 = (0x8542D69E4C044F18E8B92435BF6FF7DE457283915C45517D722EDB8B08F1DFC3,
        0x787968B4FA32C3FD2417842E73BBFEFF2F3C848B6831D7E0EC65228B3937E498,
        0x63E4C6D3B23B0C849CF84241484BFE48F61D59A5B16BA06E6E12D1DA27C5249A,
        0x8542D69E4C044F18E8B92435BF6FF7DD297720630485628D5AE74EE7C32E79B7,
        (0x421DEBD61B62EAB6746434EBC3CC315E32220B3BADD50BDC4C4E6C147FEDD43D,
         0x0680512BCBB42C07D47349D2153B70C4E5D7FDFCBFA36EA1A85841B9E46E09A2))


# 0003.1 §3.2.1：F_p 上的椭圆曲线 y² = x³ + ax + b；无穷远点记 None。
def on_curve(E, Pt):
    p, a, b = E[0], E[1], E[2]
    return Pt is None or (Pt[1] * Pt[1] - (Pt[0] ** 3 + a * Pt[0] + b)) % p == 0


# 0003.1 §3.2.3：椭圆曲线群上的点加（仿射坐标）。
def add(E, Pt, Q):
    p, a = E[0], E[1]
    if Pt is None:
        return Q
    if Q is None:
        return Pt
    (x1, y1), (x2, y2) = Pt, Q
    if x1 == x2 and (y1 + y2) % p == 0:
        return None
    if Pt == Q:
        lam = (3 * x1 * x1 + a) * pow(2 * y1, p - 2, p) % p
    else:
        lam = (y2 - y1) * pow((x2 - x1) % p, p - 2, p) % p
    x3 = (lam * lam - x1 - x2) % p
    return (x3, (lam * (x1 - x3) - y1) % p)


# 0003.1 §3.2.4：多倍点 [k]P（与正库 Standards.iterate 同为自左向右的平方-乘）。
def mul(E, k, Pt):
    R = None
    for bit in bin(k)[2:]:
        R = add(E, R, R)
        if bit == "1":
            R = add(E, R, Pt)
    return R


# 0003.1 §4.2.2：整数 → r 字节串（大端）；§4.2.3：字节串 → 整数。
def i2b(x, r=32):
    return x.to_bytes(r, "big")


def b2i(bs):
    return int.from_bytes(bs, "big")


# 0003.1 §4.2.9：点到字节串，未压缩表示 PC ‖ x ‖ y，PC = 04。
def p2b(Pt, r=32):
    return b"\x04" + i2b(Pt[0], r) + i2b(Pt[1], r)


# 0003.2 §5.5：Z_A = H(ENTL_A ‖ ID_A ‖ a ‖ b ‖ x_G ‖ y_G ‖ x_A ‖ y_A)。
def za(E, ID, PA):
    _, a, b, _, G = E
    entl = (8 * len(ID)).to_bytes(2, "big")
    return sm3(entl + ID + i2b(a) + i2b(b) + i2b(G[0]) + i2b(G[1]) + i2b(PA[0]) + i2b(PA[1]))


# 0003.2 §6.1 A1–A6：签名生成，返回 (e, [k]G, r, s)。k 的重取条件（r = 0 等）不出现于示例，未实现。
def sign(E, PA, dA, ID, M, k):
    n, G = E[3], E[4]
    e = b2i(sm3(za(E, ID, PA) + M))                 # A1–A2
    kG = mul(E, k, G)                                # A3–A4
    r = (e + kG[0]) % n                              # A5
    s = pow(1 + dA, n - 2, n) * (k - r * dA) % n     # A6
    return e, kG, r, s


# 0003.2 §7.1 B1–B5：签名验证，返回 (是否通过, t, [s]G, [t]PA, [s]G + [t]PA)。
def verify(E, PA, e, r, s):
    n, G = E[3], E[4]
    if not (0 < r < n and 0 < s < n):                # B1
        return False, None, None, None, None
    t = (r + s) % n                                  # B3
    if t == 0:
        return False, t, None, None, None
    sG, tPA = mul(E, s, G), mul(E, t, PA)
    P = add(E, sG, tPA)                              # B4
    return P is not None and (e + P[0]) % n == r, t, sG, tPA, P   # B5


# 0003.4 §5.4.3：KDF(Z, klen) = SM3(Z ‖ ct) 依次拼接，ct 从 1 起。
# klen 以比特计；本实现只支持 8 的倍数（取整字节），非整字节截断留待需要时再补。
def kdf(Z, klen):
    out, ct = b"", 1
    for _ in range((klen + 255) // 256):
        out += sm3(Z + ct.to_bytes(4, "big"))
        ct += 1
    return out[:klen // 8]


def xor(xs, ys):
    return bytes(x ^ y for x, y in zip(xs, ys))


# 0003.4 §6.1 A1–A8：加密，返回 (C1, (x2, y2), t, C2, C3, 密文)。A3 的 [h]PB = O 与 A5 的 t 全零检查由调用者负责。
def encrypt(E, PB, M, k):
    n, G = E[3], E[4]
    C1 = mul(E, k, G)                                                # A2
    x2, y2 = mul(E, k, PB)                                           # A4
    t = kdf(i2b(x2) + i2b(y2), 8 * len(M))                           # A5
    C2 = xor(M, t)                                                   # A6
    C3 = sm3(i2b(x2) + M + i2b(y2))                                  # A7
    return C1, (x2, y2), t, C2, C3, p2b(C1) + C3 + C2                # A8


# 0003.4 §7.1 B1–B7：解密。C1 以坐标对给出（字节串 → 点见 split），失败返回 None。
def decrypt(E, dB, C1, C3, C2):
    if C1 is None or not on_curve(E, C1):                            # B1
        return None
    if mul(E, 1, C1) is None:                                        # B2：h = 1，S = [h]C1 = C1 ≠ O
        return None
    x2, y2 = mul(E, dB, C1)                                          # B3
    t = kdf(i2b(x2) + i2b(y2), 8 * len(C2))                          # B4
    if not any(t):
        return None
    Mp = xor(C2, t)                                                  # B5
    if sm3(i2b(x2) + Mp + i2b(y2)) != C3:                            # B6
        return None
    return Mp                                                        # B7


def split(C, o):
    """密文 C = C1 ‖ C3 ‖ C2 → (C1 点, C3, C2)；C1 带 PC = 04 前缀时 o = 1，否则 o = 0。"""
    return (b2i(C[o:o + 32]), b2i(C[o + 32:o + 64])), C[o + 64:o + 96], C[o + 96:]


def hx(bs):
    return bs.hex()


def words(hexstr):
    """'110FCDA5 7615705D …' → (x, y)：去掉空白后前一半是 x、后一半是 y。"""
    h = "".join(hexstr.split())
    return int(h[:len(h) // 2], 16), int(h[len(h) // 2:], 16)


def selftest():
    ok = True

    def check(name, got, want):
        nonlocal ok
        good = got == want
        ok &= good
        print(f"[{'PASS' if good else 'FAIL'}] {name}" + ("" if good else f"\n    got  {got}\n    want {want}"))

    # ---- 推荐曲线 × KatVectors.java（送检材料附录 2）----
    G = STD[4]
    check("0003.5 §2 基点在曲线上（y^2 = x^3 - 3x + b）", on_curve(STD, G), True)
    check("0003.5 §2 n·G = O", mul(STD, N, G), None)
    PA = words("BE579ECC083C82360E7584AF69129942E049DD946EDC5F74F17B2AA76EA9015F"
               " C4E43CF3B0866114148C7A485C3168BF590549CC0AB38280F8766CC31AF89ED0")
    dA = 0x62E6B577DE8C23B338BD684CE7DE6B7F0850BE87AB0876C79D1C151C7AECBEDC
    digest = 0x19A199CA74EBA7E55F54210BC74FF264ADDAEF19C0CA14DA62FC08269BE66BB2
    r = 0xE5D7447152409FD352E59198DCF84450DE0C621A41C117F115B1A5A5453AD3C7
    s = 0xDCA1360581DD0928DDACE49624993737C8C674223DC14C114E7031C5EEAEB9F4
    check("KatVectors 签名：dA·G = PA", mul(STD, dA, G), PA)
    check("KatVectors 签名：验签通过", verify(STD, PA, digest, r, s)[0], True)
    check("KatVectors 签名：杂凑值改 1 比特后验签失败", verify(STD, PA, digest ^ 1, r, s)[0], False)
    check("KatVectors 签名：r = n 时 B1 拒绝", verify(STD, PA, digest, N, s)[0], False)

    PB = words("C332E045A97EEFB5412969456460DAC641447A655BB03283BC83789B9E7F90D0"
               " 9B04A7A4CFBE6F2EBD296B0466FFE2EE7545FC70174168A81DAFD5FC5D19A365")
    dB = 0xBC3F144A42AB4A2691E40549D1237E86378533D520687407FF1CEB831C9B7586
    check("KatVectors 加解密：dB·G = PB", mul(STD, dB, G), PB)
    C = bytes.fromhex("3372B4E6D85CBBF039984E988173BF35C5BFA8B411752B7F97926CE758A1CC57"
                      "3E9906B24F8DE25E2DF3D490C7EA956645BC26033022B033264A52F85E0AD924"
                      "B7B8A21323B11FCAA69E497E211094ED15654C34D1473AEC7A9D94E80D938AAF"
                      "94DB421272185E200BEAC1CB149C4B10")
    C1, C3, C2 = split(C, 0)                      # 送检材料的 C1 不带 PC = 04 前缀
    check("KatVectors 加解密：C1 在曲线上", on_curve(STD, C1), True)
    check("KatVectors 加解密：解密恢复明文",
          decrypt(STD, dB, C1, C3, C2), bytes.fromhex("8BCEC12206315C4CD715ED1C1A72A1DC"))
    check("KatVectors 加解密：篡改 C3 后解密失败", decrypt(STD, dB, C1, bytes([C3[0] ^ 1]) + C3[1:], C2), None)
    check("KatVectors 加解密：C1 不在曲线上时 B1 拒绝", decrypt(STD, dB, (C1[0] ^ 1, C1[1]), C3, C2), None)

    # ---- 测试曲线 × 0003.2 附录 A.2 示例 1（签名全链）----
    G = T256[4]
    check("附录 A 测试曲线：基点在曲线上且 n·G = O", (on_curve(T256, G), mul(T256, T256[3], G)), (True, None))
    dA2 = 0x128B2FA8BD433C6C068C8D803DFF79792A519A55171B1B650C23661D15897263
    PA2 = words("0AE4C7798AA0F119471BEE11825BE46202BB79E2A5844495E97C04FF4DF2548A"
                " 7C0240F88F1CD4E16352A73C17B7F16F07353E53A176D684A9FE0C6BB798E857")
    check("0003.2 附录 A：dA·G = PA", mul(T256, dA2, G), PA2)
    ID, M = b"ALICE123@YAHOO.COM", b"message digest"
    ZA = za(T256, ID, PA2)
    check("0003.2 §5.5 附录 A：Z_A", hx(ZA), "f4a38489e32b45b6f876e3ac2168ca392362dc8f23459c1d1146fc3dbfb7bc9a")
    k = 0x6CB28D99385C175C94F94E934817663FC176D925DD72B727260DBAAE1FB2F96F
    e, kG, r2, s2 = sign(T256, PA2, dA2, ID, M, k)
    check("0003.2 附录 A：e", hx(e.to_bytes(32, "big")),
          "b524f552cd82b8b028476e005c377fb19a87e6fc682d48bb5d42e3d9b9effe76")
    check("0003.2 附录 A：[k]G", kG, words("110FCDA5 7615705D 5E7B9324 AC4B856D 23E6D918 8B2AE477 59514657 CE25D112"
                                           " 1C65D68A 4A08601D F24B431E 0CAB4EBE 084772B3 817E8581 1A8510B2 DF7ECA1A"))
    check("0003.2 附录 A：r", hx(r2.to_bytes(32, "big")),
          "40f1ec59f793d9f49e09dcef49130d4194f79fb1eed2caa55bacdb49c4e755d1")
    check("0003.2 附录 A：(1 + dA)^-1 mod n", hx(pow(1 + dA2, T256[3] - 2, T256[3]).to_bytes(32, "big")),
          "79bfcf3052c80da7b939e0c6914a18cbb2d96d8555256e83122743a7d4f5f956")
    check("0003.2 附录 A：s", hx(s2.to_bytes(32, "big")),
          "6fc6dac32c5d5cf10c77dfb20f7c2eb667a457872fb09ec56327a67ec7deebe7")
    good, t, sG, tPA, total = verify(T256, PA2, e, r2, s2)
    check("0003.2 附录 A：验签 t = (r + s) mod n", hx(t.to_bytes(32, "big")),
          "2b75f07ed7ece7ccc1c8986b991f441ad324d6d619fe06dd63ed32e0c997c801")
    check("0003.2 附录 A：[s]G", sG, words("7DEACE5F D121BC38 5A3C6317 249F413D 28C17291 A60DFD83 B835A453 92D22B0A"
                                           " 2E49D5E5 279E5FA9 1E71FD8F 693A64A3 C4A94611 15A4FC9D 79F34EDC 8BDDEBD0"))
    tPA_hex = "%064X %064X" % tPA
    check("0003.2 附录 A：[t]PA（md 的 x 坐标第 2 组印作 BF2ADGDC，混入字母 G）", tPA_hex, "1657FA75BF2ADCDC3C1F6CF05AB7B45E04D3ACBE8E4085CFA669CB2564F17A9F 19F0115F21E16D2F5C3A485F8575A128BBCDDF80296A62F6AC2EB842DD058E50")
    check("0003.2 附录 A：[s]G + [t]PA = [k]G", total, kG)
    check("0003.2 附录 A：验签通过", good, True)

    # ---- 测试曲线 × 0003.4 附录 A.2 示例 2（加密全链）----
    dB3 = 0x1649AB77A00637BD5E2EFE283FBF353534AA7F7CB89463F208DDBC2920BB0DA0
    PB3 = words("435B39CCA8F3B508C1488AFC67BE491A0F7BA07E581A0E4849A5CF70628A7E0A"
                " 75DDBA78F15FEECB4C7895E2C1CDF5FE01DEBB2CDBADF45399CCF77BBA076A42")
    check("0003.4 附录 A.2 示例 2：dB·G = PB", mul(T256, dB3, G), PB3)
    M3 = b"encryption standard"
    k3 = 0x4C62EEFD6ECFC2B95B92FD6C3D9575148AFA17425546D49018E5388D49DD7B4F
    C1, xy2, t3, C2, C3, Cout = encrypt(T256, PB3, M3, k3)
    check("0003.4 附录 A.2 示例 2：C1 = [k]G", C1, words("245C26FB 68B1DDDD B12C4B6B F9F2B6D5 FE60A383 B0D18D1C 4144ABF1 7F6252E7"
                                                          " 76CB9264 C2A7E88E 52B19903 FDC47378 F605E368 11F5C074 23A24B84 400F01B8"))
    check("0003.4 附录 A.2 示例 2：[k]PB = (x2, y2)", xy2, words("64D20D27 D0632957 F8028C1E 024F6B02 EDF23102 A566C932 AE8BD613 A8E865FE"
                                                                  " 58D225EC A784AE30 0A81A2D4 8281A828 E1CEDF11 C4219099 84026537 5077BF78"))
    check("0003.4 附录 A.2 示例 2：t = KDF(x2 ‖ y2, 152)", hx(t3), "006e30dae231b071dfad8aa379e90264491603")
    check("0003.4 附录 A.2 示例 2：C2", hx(C2), "650053a89b41c418b0c3aad00d886c00286467")
    check("0003.4 附录 A.2 示例 2：C3", hx(C3), "9c3d7360c30156fab7c80a0276712da9d8094a634b766d3a285e07480653426d")
    check("0003.4 附录 A.2 示例 2：密文 C = C1 ‖ C3 ‖ C2", hx(Cout),
          "04" + "245c26fb68b1ddddb12c4b6bf9f2b6d5fe60a383b0d18d1c4144abf17f6252e7"
          "76cb9264c2a7e88e52b19903fdc47378f605e36811f5c07423a24b84400f01b8"
          "9c3d7360c30156fab7c80a0276712da9d8094a634b766d3a285e07480653426d"
          "650053a89b41c418b0c3aad00d886c00286467")
    check("0003.4 附录 A.2 示例 2：[dB]C1 = (x2, y2)", mul(T256, dB3, C1), xy2)
    check("0003.4 附录 A.2 示例 2：解密恢复明文", decrypt(T256, dB3, *split(Cout, 1)), M3)

    # ---- md §2 参数区的印刷错误（departure 证据）----
    md_p = "FFFFFFFE FFFFFFFF FFFFFFFF FFFFFFFF FFFFFFFF 00000000 FFFFFFFF FFFFFFFF"   # 首组原文少一个 F，已补
    md_a = "FFFFFFFE FFFFFFFF FFFFFFFF FFFFFFFF FFFFFFFF 00000000 FFFFFFFF FFFFFFFF"
    md_b = "28E9FA9E 9D9F5E34 4D5A9F1B CF6509A7 F39789F5 45AB8F92 DDBCBD41 4D940E93"
    md_n = "FFFFFFF FFFFFFFF FFFFFFFF FFFFFFFF 7203DF6B 21C6052B 53BBF409 39D54123"
    md_xG = "32C4AE2C 1F198119 5F990446 6A39C994 8FE30BEF F2660BE1 715A4589 334C74C7"
    md_yG = "BC3736A2 F4F6779C 59D0CFE3 6B692153 D0A9877C C62A4740 02DF32E5 2139F0A0"
    num = lambda h: int(h.replace(" ", ""), 16)
    check("md §2：a 与 p 逐字相同（应为 p - 3）", (md_a == md_p, num(md_a) == A), (True, False))
    check("md §2：n 只有 63 个十六进制字符（首组丢一个 F）", len(md_n.replace(" ", "")), 63)
    def groups(x):
        h = "%064X" % x
        return [h[8 * i:8 * i + 8] for i in range(8)]

    bad = (P, A, num(md_b), N, (num(md_xG), num(md_yG)))        # 用 md 的 b、x_G、y_G，其余取规范值
    wrong = []                                   # 每条参数里印错的组
    for line, ref in ((md_b, B), (md_xG, GX), (md_yG, GY)):
        wrong.append([g for g, good_g in zip(line.split(), groups(ref)) if g != good_g])
    check("md §2：b、x_G、y_G 印错的组", wrong, [["4D5A9F1B", "45AB8F92"], ["8FE30BEF"], ["59D0CFE3"]])
    check("md §2：按 md 的 b、x_G、y_G 基点不在曲线上", on_curve(bad, bad[4]), False)
    print("ALL PASS" if ok else "SOME FAILED")
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if selftest() else 1)
