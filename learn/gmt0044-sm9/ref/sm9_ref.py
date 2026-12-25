# -*- coding: utf-8 -*-
"""GM/T 0044-2016 SM9 标识密码算法：纯 Python（仅标准库）参考实现。
=================================================================
「先用 Python 参考实现验证、再转写成 Lean」流程第一步。
条款出处以注释标注；参数取《SM9 第5部分：参数定义》PDF 文本层
（pdftotext -layout 提取），逐值经本实现的独立计算交叉验证。

运行：python -I sm9_ref.py   -> 执行 selftest()

验证状态摘要（细节见 NOTES.md，以 selftest 输出为准）：
* PASS：SM3、H1/H2、KDF、MAC、SM4；域塔 Fq2/Fq4/Fq12（Fq[w]/(w^12+2)，
  u=w^6, v=w^3）、扭曲线 E': y^2=x^3+5u、分量高维在前序列化——被
  第5部分附录 A/D 印刷数据的 mu_N 成员性逐位锁定；
* PASS：签名主密钥链 ks/t1/t2/dsA/S/r/l 与附录 A、加密链 ke/deB/QB/
  K/C2/C3/K'/M'（KDF 流密码 + SM4 分组两分支）与附录 D；
* PASS（结构性质）：配对 mu_N 成员、e^N=1、非退化；实现内 Tate 金标准
  双线性通过；
* FAIL（如实）：配对计算值 != 第5部分示例印刷的 g/w/t/u。已穷举
  Tate/ate(q^i)/B.6.2 修正项全部符号 x 全部合法扭曲线嵌入分支 x 多组
  循环指标，均未命中；示例数据本身双线性自洽（u*t==w'、g^h==t 在本地
  域复算成立）。完整排查记录见 NOTES.md。
"""
import struct

# =====================================================================
# 0. 系统参数（第5部分 §1 系统参数，p.2）
# =====================================================================
T_PARAM = 0x600000000058F98A
TR = 0xD8000000019062ED0000B98B0CB27659          # tr(t) = 6t^2+1
Q = 0xB640000002A3A6F1D603AB4FF58EC74521F2934B1A7AEEDBE56F9B27E351457D
B_PARAM = 5
N = 0xB640000002A3A6F1D603AB4FF58EC74449F2934B18EA8BEEE56EE19CD69ECF25
CF = 1
K_EMB = 12
CID = 0x12
EID = 0x04

P1 = (0x93DE051D62BF718FF5ED0704487D01D6E1E4086909DC3280E8C4E4817C66DDDD,
      0x21FE8DDA4F21E607631065125C395BBC1C1C00CBFA6024350C464CD70A3EA616)
# Fq2 元素 = (高维 u 系数, 常数)，第5部分 §2「左边是高维」
P2 = ((0x85AEF3D078640C98597B6027B441A01FF1DD2C190F5E93C454806C11D8806141,
       0x3722755292130B08D2AAB97FD34EC120EE265948D19C17ABF9B7213BAF82D65B),
      (0x17509B092E845C1266BA0D262CBEE6ED0736A96FA347C8BD856DC76B84EBEB96,
       0xA7CF28D519BE3DA65F3170153D278FF247EFBA98A71A08116215BBA5C999A7C7))
BP2 = (5, 0)   # 扭曲线 E': y^2 = x^3 + 5u；beta = u = sqrt(-2)（第5部分 §1；P2 反推 y^2-x^3=5u 精确成立）

# =====================================================================
# 1. SM3（GM/T 0004-2012 §4-5；KAT: SM3("abc") = 66c7f0f4...）
# =====================================================================
_SM3_IV = (0x7380166F, 0x4914B2B9, 0x172442D7, 0xDA8A0600,
           0xA96F30BC, 0x163138AA, 0xE38DEE4D, 0xB0FB0E4E)


def _rotl32(x, k):
    return ((x << k) | (x >> (32 - k))) & 0xFFFFFFFF


def _sm3_cf(v, block):
    w = list(struct.unpack(">16I", block))
    for j in range(16, 68):                       # 5.3.2 消息扩展
        x = w[j-16] ^ w[j-9] ^ _rotl32(w[j-3], 15)
        w.append((x ^ _rotl32(x, 15) ^ _rotl32(x, 23)) ^ _rotl32(w[j-13], 7) ^ w[j-6])
    a, b, c, d, e, f, g, h = v
    for j in range(64):                           # 5.3.3 压缩函数
        # 4.2 T_j：常量需按轮移位 T_j = T <<< (j mod 32)（与已过 KAT 的
        # gmt0004-sm3/ref/sm3_ref.py 一致，否则第 1 轮起即分叉）
        t = _rotl32(0x79CC4519 if j < 16 else 0x7A879D8A, j % 32)
        if j < 16:
            ff = a ^ b ^ c; gg = e ^ f ^ g
        else:
            ff = (a & b) | (a & c) | (b & c)      # 4.3 FF/GG
            gg = (e & f) | ((~e & 0xFFFFFFFF) & g)
        ss1 = _rotl32((_rotl32(a, 12) + e + t) & 0xFFFFFFFF, 7)
        ss2 = ss1 ^ _rotl32(a, 12)
        tt1 = (ff + d + ss2 + (w[j] ^ w[j+4])) & 0xFFFFFFFF   # W'[j]=W[j]^W[j+4]
        tt2 = (gg + h + ss1 + w[j]) & 0xFFFFFFFF
        d = c; c = _rotl32(b, 9); b = a; a = tt1
        h = g; g = _rotl32(f, 19); f = e
        e = tt2 ^ _rotl32(tt2, 9) ^ _rotl32(tt2, 17)          # 4.4 P0
    return tuple(vi ^ r for vi, r in zip(v, (a, b, c, d, e, f, g, h)))


def sm3(msg: bytes) -> bytes:
    """SM3 杂凑（GM/T 0004-2012 §5）"""
    l = len(msg) * 8
    m = msg + b"\x80"
    m += b"\x00" * ((56 - len(m)) % 64) + struct.pack(">Q", l)   # 5.2 填充
    v = _SM3_IV
    for i in range(0, len(m), 64):
        v = _sm3_cf(v, m[i:i+64])
    return struct.pack(">8I", *v)


# =====================================================================
# 2. H1/H2/KDF/MAC
# =====================================================================
def _hash_func(prefix, z: bytes, n: int) -> int:
    """密码函数（0044.2 §5.4.2.2/§5.4.2.3；0044.4 §5.4.2.2/3 同构）：
    ct=0x00000001；hlen=8*ceil(5*log2(n)/32)；Ha_i=H_v(prefix||Z||ct)；
    左截 hlen 比特转整数；结果 = (Ha mod (n-1))+1"""
    hlen = 8 * ((5 * n.bit_length() + 31) // 32)
    out = b""
    cnt = 1
    need = hlen
    while need > 0:
        out += sm3(bytes([prefix]) + z + struct.pack(">I", cnt))
        need -= 256
        cnt += 1
    return (int.from_bytes(out[: hlen // 8], "big") % (n - 1)) + 1


def h1(z, n=N): return _hash_func(0x01, z, n)    # 0044.2 §5.4.2.2
def h2(z, n=N): return _hash_func(0x02, z, n)    # 0044.2 §5.4.2.3


def kdf(z: bytes, klen_bits: int) -> bytes:
    """密钥派生函数（0044.3 §5.4.3）：Ha_i = H_v(Z||ct)，左截 klen 比特"""
    out = b""; cnt = 1; need = klen_bits
    while need > 0:
        out += sm3(z + struct.pack(">I", cnt))
        need -= 256; cnt += 1
    return out[: (klen_bits + 7) // 8]


def mac(k2: bytes, z: bytes) -> bytes:
    """消息认证码（0044.4 §5.4.5）：K = H_v(Z || K2)"""
    return sm3(z + k2)


# =====================================================================
# 3. 域塔与序列化（第5部分 §2）：
#    Fq2=Fq[u]/(u^2+2), Fq4=Fq2[v]/(v^2-u), Fq12=Fq4[w]/(w^3-v)
#    即 Fq12 = Fq[w]/(w^12+2)，u=w^6, v=w^3；分量序列化高维在前
# =====================================================================
def f2_add(x, y): return ((x[0]+y[0]) % Q, (x[1]+y[1]) % Q)
def f2_sub(x, y): return ((x[0]-y[0]) % Q, (x[1]-y[1]) % Q)
def f2_neg(x): return ((-x[0]) % Q, (-x[1]) % Q)


def f2_mul(x, y):
    a1, a0 = x; b1, b0 = y
    return ((a1*b0 + a0*b1) % Q, (a0*b0 - 2*a1*b1) % Q)


def f2_inv(x):
    a1, a0 = x
    d = pow((a0*a0 + 2*a1*a1) % Q, Q-2, Q)      # 0044.1 附录 C.1.2
    return ((-a1*d) % Q, (a0*d) % Q)


def f2_pow(x, n):
    r = (0, 1)
    while n:
        if n & 1: r = f2_mul(r, x)
        x = f2_mul(x, x); n >>= 1
    return r


def f2_frob(x):  # pi_q(u) = -u（0044.1 B.5.2 Frobenius 在塔上）
    return ((-x[0]) % Q, x[1])


F2_ZERO = (0, 0)


def f2_on_curve(pt, bp=BP2):
    x, y = pt
    return f2_sub(f2_mul(y, y), f2_mul(x, f2_mul(x, x))) == bp


def f2_dbl(pt):     # 0044.1 §4.3 e)
    if pt is None: return None
    x, y = pt
    if y == F2_ZERO: return None
    lam = f2_mul(f2_mul((0, 3), f2_mul(x, x)), f2_inv(f2_add(y, y)))
    x3 = f2_sub(f2_mul(lam, lam), f2_add(x, x))
    return (x3, f2_sub(f2_mul(lam, f2_sub(x, x3)), y))


def f2_addp(p, q2):  # 0044.1 §4.3 d)
    if p is None: return q2
    if q2 is None: return p
    x1, y1 = p; x2, y2 = q2
    if x1 == x2:
        if f2_add(y1, y2) == F2_ZERO: return None
        return f2_dbl(p)
    lam = f2_mul(f2_sub(y2, y1), f2_inv(f2_sub(x2, x1)))
    x3 = f2_sub(f2_sub(f2_mul(lam, lam), x1), x2)
    return (x3, f2_sub(f2_mul(lam, f2_sub(x1, x3)), y1))


def f2_mulp(pt, k):  # 0044.1 附录 A.2 算法一
    r = None; a = pt
    while k:
        if k & 1: r = f2_addp(r, a)
        a = f2_dbl(a); k >>= 1
    return r


# ---- Fq12 扁平：列表下标 = w^i 次数，w^12 = -2 ----
def f12_trim(a):
    while a and a[-1] == 0: a.pop()
    return a


def f12_add(a, b):
    n = max(len(a), len(b)); r = [0]*n
    for i in range(n):
        if i < len(a): r[i] = a[i]
        if i < len(b): r[i] = (r[i] + b[i]) % Q
    return f12_trim(r)


def f12_sub(a, b):
    n = max(len(a), len(b)); r = [0]*n
    for i in range(n):
        if i < len(a): r[i] = a[i]
        if i < len(b): r[i] = (r[i] - b[i]) % Q
    return f12_trim(r)


def f12_neg(a): return [(-c) % Q for c in a]


def f12_mul(a, b):
    if not a or not b: return []
    r = [0]*(len(a)+len(b)-1)
    for i, ai in enumerate(a):
        if ai:
            for j, bj in enumerate(b):
                r[i+j] = (r[i+j] + ai*bj) % Q
    for d in range(len(r)-1, 11, -1):
        c = r[d]
        if c:
            r[d] = 0
            r[d-12] = (r[d-12] - 2*c) % Q
    return f12_trim(r)


def f12_divmod(a, b):
    a = f12_trim(a[:]); b = f12_trim(b[:])
    if not b: raise ZeroDivisionError("f12")
    db = len(b)-1; ib = pow(b[db], Q-2, Q)
    qu = [0]*max(len(a)-db, 1)
    while a and len(a)-1 >= db:
        shift = len(a)-1-db
        c = a[-1]*ib % Q
        qu[shift] = c
        for i in range(db+1):
            a[shift+i] = (a[shift+i] - c*b[i]) % Q
        f12_trim(a)
    return f12_trim(qu), a


def f12_xgcd(a, b):
    r0, r1 = f12_trim(a[:]), f12_trim(b[:])
    s0, s1 = [1], []
    while r1:
        qu, rem = f12_divmod(r0, r1)
        r0, r1 = r1, rem
        s0, s1 = s1, f12_sub(s0, f12_mul(qu, s1))
    return r0, s0


def f12_inv(a):
    g, s = f12_xgcd(a, [2] + [0]*11 + [1])     # 模多项式 w^12+2（0044.1 附录 C.1.2）
    if len(g) != 1 or g[0] == 0: raise ZeroDivisionError("f12_inv")
    ic = pow(g[0], Q-2, Q)
    return [c*ic % Q for c in s]


def f12_pow(a, e):
    r = [1]; b = f12_trim(a[:])
    while e:
        if e & 1: r = f12_mul(r, b)
        b = f12_mul(b, b); e >>= 1
    return r


def f12_is_one(a):
    return len(a) >= 1 and a[0] == 1 and all(v == 0 for v in a[1:])


def f12_eq(a, b):
    n = max(len(a), len(b))
    for i in range(n):
        x = a[i] if i < len(a) else 0
        y = b[i] if i < len(b) else 0
        if x != y: return False
    return True


def f12_frob(a, i):
    # w^(q^i) = c_i*w（q ≡ 1 mod 12），Fq 系数不变
    c = pow((-2) % Q, (Q**i - 1)//12, Q)
    r = []; pw = 1
    for d in range(12):
        v = a[d] if d < len(a) else 0
        r.append(v*pw % Q)
        pw = pw*c % Q
    return f12_trim(r)


def f2_to_f12(x):
    r = [0]*12
    r[0] = x[1]; r[6] = x[0]                   # u = w^6
    return f12_trim(r)


# 塔读法 A = a*w^2 + b*w + c；12 个 Fq 分量（高维在前）对应扁平次数：
_ORD12 = [11, 5, 8, 2, 10, 4, 7, 1, 9, 3, 6, 0]


def f12_serialise(a):
    """Fq12 -> 96 字节（0044.1 §6.2.6 + 第5部分 §2 高维在前）"""
    return b"".join((a[d] if d < len(a) else 0).to_bytes(32, "big") for d in _ORD12)


def f12_from_hex96(b: bytes):
    r = [0]*12
    for k in range(12):
        r[_ORD12[k]] = int.from_bytes(b[32*k:32*k+32], "big")
    return f12_trim(r)


def f12_parse_hex(strs):
    r = [0]*12
    for k, s in enumerate(strs):
        r[_ORD12[k]] = int(s, 16)
    return f12_trim(r)


def f2_serialise(x):
    return x[0].to_bytes(32, "big") + x[1].to_bytes(32, "big")


def f2_parse(b):
    return (int.from_bytes(b[:32], "big"), int.from_bytes(b[32:], "big"))


def g1_serialise(pt):
    """G1 点 -> 64 字节（0044.1 §6.2.8 情形1：X1||Y1）"""
    return pt[0].to_bytes(32, "big") + pt[1].to_bytes(32, "big")


def g1_parse(b):
    return (int.from_bytes(b[:32], "big"), int.from_bytes(b[32:], "big"))


def g2_serialise(pt):
    """G2 点 -> 128 字节（x||y，各为 64 字节 Fq2）"""
    return f2_serialise(pt[0]) + f2_serialise(pt[1])


def g2_parse(b):
    return (f2_parse(b[:64]), f2_parse(b[64:]))


def final_exp(a):
    """0044.1 B.4/B.6.2 g)：f^((q^12-1)/N)。
    e = (q^12-1)/N = (q^6-1)(q^2+1)h，h = Phi12(q)/N；
    a^e = ((sigma6(a)/a)^h)^(q^2+1)（sigma_i 为 q^i-Frobenius，C.1.1 二进制幂）"""
    if not hasattr(final_exp, "_h"):
        assert (Q**4 - Q**2 + 1) % N == 0
        final_exp._h = (Q**4 - Q**2 + 1)//N
    t = f12_mul(f12_frob(a, 6), f12_inv(a))
    t = f12_pow(t, final_exp._h)
    return f12_mul(f12_frob(t, 2), t)


# =====================================================================
# 4. E(Fq) 群运算（0044.1 §4.3；a=0）
# =====================================================================
def ec_dbl(pt):
    if pt is None: return None
    x, y = pt
    if y % Q == 0: return None
    lam = 3*x*x % Q * pow(2*y % Q, Q-2, Q) % Q
    x3 = (lam*lam - 2*x) % Q
    return (x3, (lam*(x-x3) - y) % Q)


def ec_addp(p, q2):
    if p is None: return q2
    if q2 is None: return p
    x1, y1 = p; x2, y2 = q2
    if x1 == x2:
        if (y1+y2) % Q == 0: return None
        return ec_dbl(p)
    lam = (y2-y1) * pow((x2-x1) % Q, Q-2, Q) % Q
    x3 = (lam*lam - x1 - x2) % Q
    return (x3, (lam*(x1-x3) - y1) % Q)


def ec_mul(pt, k):
    r = None; a = pt
    while k:
        if k & 1: r = ec_addp(r, a)
        a = ec_dbl(a); k >>= 1
    return r


def ec_on_curve(pt):
    x, y = pt
    return (y*y - (x*x*x + B_PARAM)) % Q == 0


# =====================================================================
# 5. 双线性对（0044.1 附录 B.2 线函数 + B.6.2 R-ate）
#    B.6.2 文字把 Q1=pi_q(Q)、Q2=pi_q2(Q) 写在 E' 上，但坐标 Frobenius 后
#    的点不在 E' 上（文本松散处，详见 NOTES.md）。本实现取数学自洽解释：
#    phi: E'->E, (x,y)->(x/alpha, y/beta')，alpha=w^2（alpha^3=u）、
#    beta'=w^3（beta'^2=u）；修正点为 E 上的 pi_q(phi(Q))=[q]phi(Q)、
#    pi_q2(phi(Q))=[q^2]phi(Q)（已数值验证属 q-特征线）。
#    已知限制：值 != 第5部分示例 g/w/t/u（详见 NOTES.md）。
# =====================================================================
_OM2 = [0, 0, 1]
_OM3 = [0, 0, 0, 1]
_INV_CACHE = {}


def _inv_const(c):
    key = tuple(c)
    if key not in _INV_CACHE:
        _INV_CACHE[key] = f12_inv(c)
    return _INV_CACHE[key]


def _phi(tw):
    return (f12_mul(f2_to_f12(tw[0]), _inv_const(_OM2)),
            f12_mul(f2_to_f12(tw[1]), _inv_const(_OM3)))


def _e12_dbl(pt):
    if pt is None: return None
    x, y = pt
    if f12_eq(y, [0]): return None
    lam = f12_mul(f12_mul([3], f12_mul(x, x)), f12_inv(f12_add(y, y)))
    x3 = f12_sub(f12_mul(lam, lam), f12_add(x, x))
    return (x3, f12_sub(f12_mul(lam, f12_sub(x, x3)), y))


def _e12_add(p, q2):
    if p is None: return q2
    if q2 is None: return p
    x1, y1 = p; x2, y2 = q2
    if f12_eq(x1, x2):
        if f12_eq(f12_add(y1, y2), [0]): return None
        return _e12_dbl(p)
    lam = f12_mul(f12_sub(y2, y1), f12_inv(f12_sub(x2, x1)))
    x3 = f12_sub(f12_sub(f12_mul(lam, lam), x1), x2)
    return (x3, f12_sub(f12_mul(lam, f12_sub(x1, x3)), y1))


def _e12_mul(pt, k):
    r = None; a = pt
    while k:
        if k & 1: r = _e12_add(r, a)
        a = _e12_dbl(a); k >>= 1
    return r


def _line_eval(u, v, p):
    """0044.1 附录 B.2 线函数（E(Fq12) 上点 U、V 的直线在 P 取值）：
    b) 切线 g_{V,V}(Q)=lam1(x_Q-x_V)-y_Q+y_V，lam1=3x_V^2/2y_V（a=0）
    c) 弦   g_{U,V}(Q)=lam2(x_Q-x_V)-y_Q+y_V，lam2=(y_U-y_V)/(x_U-x_V)
    d) 垂直 g_{V,-V}(Q)=x_Q-x_V"""
    if u is None or v is None: return [1]
    xu, yu = u; xv, yv = v; px, py = p
    if f12_eq(xu, xv):
        if f12_eq(f12_add(yu, yv), [0]):
            return f12_sub(px, xv)
        lam = f12_mul(f12_mul([3], f12_mul(xv, xv)), f12_inv(f12_add(yv, yv)))
    else:
        lam = f12_mul(f12_sub(yu, yv), f12_inv(f12_sub(xu, xv)))
    return f12_sub(f12_sub(f12_mul(lam, px), f12_mul(lam, xv)), f12_sub(py, yv))


def rate_pairing(p_int, q_tw):
    """R-ate 对（GM/T 0044.1 附录 B.6.2）：a=6t+2 二进制循环
    f = f^2*g_{T,T}(P)、T=[2]T；a_i=1 时 f=f*g_{T,Q}(P)、T=T+Q；
    修正 d)-f)：Q1=pi_q(Q)、Q2=pi_q2(Q)，f=f*g_{T,Q1}(P)、T+=Q1；
    f=f*g_{T,-Q2}(P)、T-=Q2；g) f^((q^12-1)/N)。"""
    p = ([p_int[0]], [p_int[1]])
    qe = _phi(q_tw)
    f = [1]; t_tw = q_tw
    for bit in bin(6*T_PARAM + 2)[3:]:
        v = _phi(t_tw)
        f = f12_mul(f12_mul(f, f), _line_eval(v, v, p))
        t_tw = f2_dbl(t_tw)
        if bit == "1":
            f = f12_mul(f, _line_eval(_phi(t_tw), qe, p))
            t_tw = f2_addp(t_tw, q_tw)
    q1 = _e12_mul(qe, Q % N)
    q2 = _e12_mul(qe, (Q*Q) % N)
    te = _phi(t_tw)
    f = f12_mul(f, _line_eval(te, q1, p))
    te = _e12_add(te, q1)
    f = f12_mul(f, _line_eval(te, (f12_neg(q2[0]), f12_neg(q2[1])), p))
    return final_exp(f)


def tate_pairing(p_int, q_tw):
    """约化 Tate 对（0044.1 B.4）：f_{N,P}(phi(Q))^((q^12-1)/N)。
    实现自校验的金标准（本实现中双线性已数值验证，见 selftest）。"""
    alpha_inv = _inv_const(_OM2); betap_inv = _inv_const(_OM3)
    xq = f12_mul(f2_to_f12(q_tw[0]), alpha_inv)
    yq = f12_mul(f2_to_f12(q_tw[1]), betap_inv)
    t = p_int; f = [1]
    for bit in bin(N)[3:]:
        x, y = t
        lam = 3*x*x % Q * pow(2*y % Q, Q-2, Q) % Q
        g = f12_sub(f12_sub(f12_mul([lam], xq), [lam*x % Q]), f12_sub(yq, [y]))
        f = f12_mul(f12_mul(f, f), g)
        x3 = (lam*lam - 2*x) % Q
        t = (x3, (lam*(x-x3) - y) % Q)
        if bit == "1":
            x1, y1 = t; xp, yp = p_int
            lam = (y1-yp) * pow((x1-xp) % Q, Q-2, Q) % Q
            g = f12_sub(f12_sub(f12_mul([lam], xq), [lam*xp % Q]), f12_sub(yq, [yp]))
            f = f12_mul(f, g)
            x3 = (lam*lam - x1 - xp) % Q
            t = (x3, (lam*(x1-x3) - y1) % Q)
    return final_exp(f)


# =====================================================================
# 6. SM4（GM/T 0002-2012；第5部分附录 D 分组分支）
# =====================================================================
# S 盒数据表（GM/T 0002-2012 §6.2 直接给出，无生成公式；逐值取自标准表）
# S 盒数据表（GM/T 0002-2012 §6.2）。注意：output_gmt 的 md 转录该表存在
# 21 处 OCR 错（行4C3 EC->FC、行6C6 64->04、行6B/7 两行整段错位），
# 本表按逐位验证过的正确值嵌入（与 GM/T 0002 附录 A 示例 X4..X35 全部吻合）。
# S 盒数据表（GM/T 0002-2012 §6.2）。注：output_gmt 的 md 转录该表有 21 处 OCR 错
# （行4C3 EC->FC、行6C6 64->04、行6B/7 两行整段错位），本表为逐位验证过的正确值
# （与 GM/T 0002 附录 A 示例全部中间值吻合）。
# S 盒数据表（GM/T 0002-2012 §6.2）。注：output_gmt 的 md 转录该表存在多处 OCR 错
# （行1C6 64->04、行4C3 EC->FC、行6C6-C8、行7 整行等），本表取自已过 KAT 的
# learn/gmt0002-sm4/ref/sm4_ref.py（与 GM/T 0002 附录 A 示例全部中间值吻合）。
SM4_SBOX = [
    0xD6,0x90,0xE9,0xFE,0xCC,0xE1,0x3D,0xB7,0x16,0xB6,0x14,0xC2,0x28,0xFB,0x2C,0x05,
    0x2B,0x67,0x9A,0x76,0x2A,0xBE,0x04,0xC3,0xAA,0x44,0x13,0x26,0x49,0x86,0x06,0x99,
    0x9C,0x42,0x50,0xF4,0x91,0xEF,0x98,0x7A,0x33,0x54,0x0B,0x43,0xED,0xCF,0xAC,0x62,
    0xE4,0xB3,0x1C,0xA9,0xC9,0x08,0xE8,0x95,0x80,0xDF,0x94,0xFA,0x75,0x8F,0x3F,0xA6,
    0x47,0x07,0xA7,0xFC,0xF3,0x73,0x17,0xBA,0x83,0x59,0x3C,0x19,0xE6,0x85,0x4F,0xA8,
    0x68,0x6B,0x81,0xB2,0x71,0x64,0xDA,0x8B,0xF8,0xEB,0x0F,0x4B,0x70,0x56,0x9D,0x35,
    0x1E,0x24,0x0E,0x5E,0x63,0x58,0xD1,0xA2,0x25,0x22,0x7C,0x3B,0x01,0x21,0x78,0x87,
    0xD4,0x00,0x46,0x57,0x9F,0xD3,0x27,0x52,0x4C,0x36,0x02,0xE7,0xA0,0xC4,0xC8,0x9E,
    0xEA,0xBF,0x8A,0xD2,0x40,0xC7,0x38,0xB5,0xA3,0xF7,0xF2,0xCE,0xF9,0x61,0x15,0xA1,
    0xE0,0xAE,0x5D,0xA4,0x9B,0x34,0x1A,0x55,0xAD,0x93,0x32,0x30,0xF5,0x8C,0xB1,0xE3,
    0x1D,0xF6,0xE2,0x2E,0x82,0x66,0xCA,0x60,0xC0,0x29,0x23,0xAB,0x0D,0x53,0x4E,0x6F,
    0xD5,0xDB,0x37,0x45,0xDE,0xFD,0x8E,0x2F,0x03,0xFF,0x6A,0x72,0x6D,0x6C,0x5B,0x51,
    0x8D,0x1B,0xAF,0x92,0xBB,0xDD,0xBC,0x7F,0x11,0xD9,0x5C,0x41,0x1F,0x10,0x5A,0xD8,
    0x0A,0xC1,0x31,0x88,0xA5,0xCD,0x7B,0xBD,0x2D,0x74,0xD0,0x12,0xB8,0xE5,0xB4,0xB0,
    0x89,0x69,0x97,0x4A,0x0C,0x96,0x77,0x7E,0x65,0xB9,0xF1,0x09,0xC5,0x6E,0xC6,0x84,
    0x18,0xF0,0x7D,0xEC,0x3A,0xDC,0x4D,0x20,0x79,0xEE,0x5F,0x3E,0xD7,0xCB,0x39,0x48,
]
_SM4_FK = (0xA3B1BAC6, 0x56AA3350, 0x677D9197, 0xB27022DC)     # 7.2.1
SM4_CK = [tuple((4*i+j)*7 % 256 for j in range(4)) for i in range(32)]  # 7.2.2


def _sm4_tau(x):
    return ((SM4_SBOX[(x >> 24) & 0xFF] << 24) | (SM4_SBOX[(x >> 16) & 0xFF] << 16) |
            (SM4_SBOX[(x >> 8) & 0xFF] << 8) | SM4_SBOX[x & 0xFF])


def _sm4_l(x):     # 7.2.1
    return x ^ _rotl32(x, 2) ^ _rotl32(x, 10) ^ _rotl32(x, 18) ^ _rotl32(x, 24)


def _sm4_lkey(x):  # 7.2.2
    return x ^ _rotl32(x, 13) ^ _rotl32(x, 23)


def sm4_key_schedule(key: bytes):
    mk = struct.unpack(">4I", key)
    k = [mk[i] ^ _SM4_FK[i] for i in range(4)]
    rk = []
    for i in range(32):
        x = k[1] ^ k[2] ^ k[3] ^ struct.unpack(">I", bytes(SM4_CK[i]))[0]
        nxt = k[0] ^ _sm4_lkey(_sm4_tau(x))
        k = [k[1], k[2], k[3], nxt]
        rk.append(nxt)
    return rk


def sm4_block(rk, block, decrypt=False):
    x = list(struct.unpack(">4I", block))
    keys = rk[::-1] if decrypt else rk
    for i in range(32):
        x = [x[1], x[2], x[3], x[0] ^ _sm4_l(_sm4_tau(x[1] ^ x[2] ^ x[3] ^ keys[i]))]
    return struct.pack(">4I", *x[::-1])


def sm4_ecb_encrypt(key, data):
    rk = sm4_key_schedule(key)
    return b"".join(sm4_block(rk, data[i:i+16]) for i in range(0, len(data), 16))


def sm4_ecb_decrypt(key, data):
    rk = sm4_key_schedule(key)[::-1]
    return b"".join(sm4_block(rk, data[i:i+16]) for i in range(0, len(data), 16))


# =====================================================================
# 7. SM9 签名（GM/T 0044.2-2016）
# =====================================================================
def sm9_sign_keygen(ks):
    return f2_mulp(P2, ks)                       # 0044.2 §5.3：Ppub-s=[ks]P2


def sm9_sign_privkey(ks, ida, hid):
    """0044.2 §5.3：t1=H1(IDA||hid,N)+ks；t2=ks*t1^-1；dsA=[t2]P1"""
    hh = h1(ida + bytes([hid]), N)
    t1 = (hh + ks) % N
    if t1 == 0: raise ValueError("t1=0")
    t2 = ks * pow(t1, N-2, N) % N
    return t1, t2, ec_mul(P1, t2)


def sm9_sign(ks, r, ida, hid, msg):
    """0044.2 §6.1 A1-A7"""
    ppub = sm9_sign_keygen(ks)
    _, _, ds = sm9_sign_privkey(ks, ida, hid)
    g = rate_pairing(P1, ppub)                   # A1
    w = f12_pow(g, r)                            # A3
    h = h2(msg + f12_serialise(w), N)            # A4
    l = (r - h) % N                              # A5
    if l == 0: raise ValueError("l=0")
    s = ec_mul(ds, l)                            # A6
    return h, s, dict(g=g, w=w, l=l, ppub=ppub, ds=ds)


def sm9_verify(ppub, ida, hid, msg, h, s):
    """0044.2 §7.1 B1-B9"""
    if not (1 <= h <= N-1): return False         # B1
    if not ec_on_curve(s) or ec_mul(s, N) is not None: return False   # B2（§4.5）
    g = rate_pairing(P1, ppub)                   # B3
    t = f12_pow(g, h)                            # B4
    h1v = h1(ida + bytes([hid]), N)              # B5
    p2 = ec_addp(f2_mulp(P2, h1v), ppub)         # B6
    u = rate_pairing(s, p2)                      # B7
    w2 = f12_mul(u, t)                           # B8
    return h2(msg + f12_serialise(w2), N) == h   # B9


# =====================================================================
# 8. SM9 密钥封装与公钥加密（GM/T 0044.4-2016）
# =====================================================================
def sm9_enc_keygen(ke):
    return ec_mul(P1, ke)                        # 0044.4 §5.3：Ppub-e=[ke]P1


def sm9_enc_privkey(ke, idb, hid):
    """0044.4 §5.3：t1=H1(IDB||hid,N)+ke；t2=ke*t1^-1；deB=[t2]P2 ∈ G2"""
    hh = h1(idb + bytes([hid]), N)
    t1 = (hh + ke) % N
    t2 = ke * pow(t1, N-2, N) % N
    return t1, t2, f2_mulp(P2, t2)


def sm9_encrypt(ppub_e, r, idb, hid, msg, k2_len_bits=256):
    """0044.4 §7.1.1 A1-A8（基于 KDF 的序列密码分支 a)）"""
    hh = h1(idb + bytes([hid]), N)
    qb = ec_addp(ec_mul(P1, hh), ppub_e)         # A1
    c1 = ec_mul(qb, r)                           # A3
    g = rate_pairing(ppub_e, P2)                 # A4：g=e(Ppub-e,P2)
    w = f12_pow(g, r)                            # A5
    mlen = len(msg)*8
    k = kdf(g1_serialise(c1) + f12_serialise(w) + idb, mlen + k2_len_bits)  # A6
    k1, k2 = k[:len(msg)], k[len(msg):]
    c2 = bytes(a ^ b for a, b in zip(msg, k1))   # A6 2)
    c3 = mac(k2, c2)                             # A7
    return c1 + c3 + c2, dict(qb=qb, c1=c1, g=g, w=w, k=k, k1=k1, k2=k2, c2=c2, c3=c3)


def sm9_decrypt(priv_de, idb, cipher, k2_len_bits=256):
    """0044.4 §7.2.1 B1-B5"""
    c1 = g1_parse(cipher[:64]); c3 = cipher[64:96]; c2 = cipher[96:]
    if not ec_on_curve(c1) or ec_mul(c1, N) is not None:
        raise ValueError("C1 not in G1")         # B1
    w = rate_pairing(c1, priv_de)                # B2：w'=e(C1,deB)
    k = kdf(g1_serialise(c1) + f12_serialise(w) + idb, len(c2)*8 + k2_len_bits)  # B3
    m = bytes(a ^ b for a, b in zip(c2, k[:len(c2)]))
    if mac(k[len(c2):], c2) != c3:
        raise ValueError("C3 check failed")      # B4
    return m                                     # B5


# =====================================================================
# 9. 锚点（第5部分附录 A/D，PDF 文本层提取+计算交叉验证）与自检
# =====================================================================
def _x(s): return int(s.replace(" ", ""), 16)


A_SIG = dict(
    ks=_x("0130E78459D78545CB54C587E02CF480CE0B66340F319F348A1D5B1F2DC5F4"),
    h1=_x("2ACC468C3926B0BDB2767E99FF26E084DE9CED8DBC7D5FBF418027B667862FAB"),
    t1=_x("2ACD7773BD808842F841D35F87070D795F6AF8F3F08C915E760A451186B3F59F"),
    t2=_x("291FE3CAC8F58AD2DC462C8D4D578A94DAFD5624DDC28E328D2936688A86CF1A"),
    dsA=(0xA5702F05CF1315305E2D6EB64B0DEB923DB1A0BCF0CAFF90523AC8754AA69820,
         0x78559A844411F9825C109F5EE3F52D720DD01785392A727BB1556952B2B013D3),
    ppub=((0x9F64080B3084F733E48AFF4B41B565011CE0711C5E392CFB0AB1B6791B94C408,
           0x29DBA116152D1F786CE843ED24A3B573414D2177386A92DD8F14D65696EA5E32),
          (0x69850938ABEA0112B57329F447E3A0CBAD3E2FDB1A77F335E89E1408D0EF1C25,
           0x41E00A53DDA532DA1A7CE027B7A46F741006E85F5CDFF0730E75C05FB4E3216D)),
    M_hex="4368696E65736520494253207374616E64617264",
    w_hex=[
        "81377B8FDBC2839B4FA2D0E0F8AA6853BBBE9E9C4099608F8612C6078ACD7563",
        "815AEBA217AD502DA0F48704CC73CABB3C06209BD87142E14CBD99E8BCA1680F",
        "30DADC5CD9E207AEE32209F6C3CA3EC0D800A1A42D33C73153DED47C70A39D2E",
        "8EAF5D179A1836B359A9D1D9BFC19F2EFCDB829328620962BD3FDF15F2567F58",
        "A543D25609AE943920679194ED30328BB33FD15660BDE485C6B79A7B32B01398",
        "3F012DB04BA59FE88DB889321CC2373D4C0C35E84F7AB1FF33679BCA575D6765",
        "4F8624EB435B838CCA77B2D0347E65D5E46964412A096F4150D8C5EDE5440DDF",
        "0656FCB663D24731E80292188A2471B8B68AA993899268499D23C89755A1A897",
        "44643CEAD40F0965F28E1CD2895C3D118E4F65C9A0E3E741B6DD52C0EE2D25F5",
        "898D60848026B7EFB8FCC1B2442ECF0795F8A81CEE99A6248F294C82C90D26BD",
        "6A814AAF475F128AEF43A128E37F80154AE6CB92CAD7D1501BAE30F750B3A9BD",
        "1F96B08E97997363911314705BFB9A9DBB97F75553EC90FBB2DDAE53C8F68E42"],
    h=_x("823C4B21E4BD2DFE1ED92C606653E996668563152FC33F55D7BFBB9BD9705ADB"),
    l=_x("3406F1643496DFF8385C82CF5F4442B0123E89ABAF898013FB13AE36D9799108"),
    r_printed="033C8616B06704813203DFD00965022ED15975C662337AED648835DC4B1CBE",
    S=(0x73BF96923CE58B6AD0E13E9643A406D8EB98417C50EF1B29CEF9ADB48B6D598C,
       0x856712F1C2E0968AB7769F42A99586AED139D5B8B3E15891827CC2ACED9BAA05),
    P=((0x511F2C823C7484DDFC16BBC53AAD33B78D2429AFCF7F8AD8B72261B4E1FFCF79,
        0x7B234E1D623A172AAA89164AF3E828B4D0E49CE6EC5C7FE92E657272250CBAF6),
       (0x4831DD313EC39FDA59F3E14FEBCFF7848D11875D805662D26969CF705D46ED70,
        0x73B542A69058F4601AC19F237203686368FEC436C13C2B0761F9F9B6E14A36E4)),
    t_hex=[
        "B59486D6F3AE4649ADF387C5A22790E42B98051A339B3403B17B1F2B38259EFE",
        "1632C30AA86001F52EEFED517AA672D70F03AF3EE9197017EDA431436CFBDACE",
        "2F635B5B0243F6F4876A1D9149EAFAB71060EA4352DE6D4A83B5F8F3DF73EFF0",
        "3A27F33E024339B83F16E58AE524A5FAA3E7FD009568A9FF23752BC8DD85B704",
        "08208E26734BC66731AEE530692B3AE277EA70D6BBAF8F485295D067E67B3B4F",
        "1DBDDD78126E962E950CEBB385C3F7A3E0A5597F9C3B9FB3F5DAC3DAA85FD016",
        "189E64A3C0A0D87611A83AEC8F3A3688C0ABF2F64860CF331463ACB3A4AABB04",
        "6E3FA26F762D1A2371601BE00DA702B1A726273CE843D991CE5C2EABAB2EAC6F",
        "A5BCFFD540EE56B5A26CCDA566FD8ABC3615CB7DEA8F240E0BF4615816C2B23E",
        "A074A0AA62A26C283F11543CECDEA5242113FE2E982CCBDA2D495EF6C05550A6",
        "2E3F160C96C160595A1034B5156920668A7BEE5E82E0B8BE06963FDDBDEB5AAE",
        "0DCF9EA28617B5965313B917D556DA0D3A557C4112CE1C4A06B327D7DC18273D"],
    u_hex=[
        "A97A171304A0316FC8BA21B911289C4371E73B7D2163AC5B44F3B52588EB69A1",
        "1838972BF0CA86E17147468A869A3261FCC27993AA50E36727918ED5ABD71C0C",
        "291663C49DF9B4A82B122412B749BF144341F2E22564506145E0B77173496F50",
        "ABB3B115E006FAE8EC3CB133F411DF05B32CFA157716082DEEDF7BDB188966DF",
        "5FCC7DBDFC714FC8989E0331838142275EAE6B6309BAD1DEFE28263AD66E6780",
        "48697F5C62EE4342325A9EF03775A52F1C0B9D5FB08D99E8D65A436B8A9AF05E",
        "5C53DC7E4D8A0B7557920B21FA5F2E75B38C4445F0CF9153AC4127240530F5D5",
        "01BBD7B34565F80CCB4528093CE9FAFDF6AD84FD620F3B5BC324DA19BB665151",
        "4AE8D62318D2BA35F9494189100BCD82F1B1399B0B14867700D3D7A243D02D3A",
        "701409A66ED452DEC4586735CF3631379501DC756466F6F18E3BC002722531AE",
        "7B9A10CEB34F11956A04E3064663D87B844B452C3D81C91A8223938D1A9ABBC4",
        "753A274B8E9E35AF503B7C2E39ABB32BC8674FC8EC012D8BEBDFFF2FE0985F85"],
)

A_ENC = dict(
    ppub_e=(0x787ED7B8A51F3AB84E0A66003F32DA5C720B17ECA7137D39ABC66E3C80A892FF,
            0x769DE61791E5ADC4B9FF85A31354900B202871279A8C49DC3F220F644C57A7B1),
    hid=0x03,
    IDB=b"Bob",
    h1=_x("9CB1F6288CE0E51043CE72344582FFC301E0A812A7F5F2004B85547A24B82716"),
    t1=_x("9CB3E416C459D9523CAD160E3F8DCC1109CEDEDBE78FFA61D67A01FFF3964338"),
    t2=_x("864E4D8391948B37535ECFA44C3F8D4E545ADA502FF8229C7C32F529AF406E06"),
    deB=((0x94736ACD2C8C8796CC4785E938301A139A059D3537B6414140B2D31EECF41683,
          0x115BAE85F5D8BC6C3DBD9E5342979ACCCF3C2F4F28420B1CB4F8C0B59A19B158),
         (0x7AA5E47570DA7600CD760A0CF7BEAF71C447F3844753FE74FA7BA92CA7D3B55F,
          0x27538A62E7F7BFB51DCE08704796D94C9D56734F119EA44732B50E31CDEB75C1)),
    QB=(0x709D165808B0A43E2574E203FA885ABCBAB16A240C4C1916552E7C43D09763B8,
        0x693269A6BE2456F43333758274786B6051FF87B7F198DA4BA1A2C6E336F51FCC),
    M_hex="4368696E65736520494245207374616E64617264",
    C1=(0x2445471164490618E1EE20528FF1D545B0F14C8BCAA44544F03DAB5DAC07D8FF,
        0x42FFCA97D57CDDC05EA405F2E586FEB3A6930715532B8000759F13059ED59AC0),
    g_hex=[
        "9746FC5B231CEDF36F835C47893D63C6FF652BCB92375CE3C2AB256D1FD56413",
        "232A2F80CFBAE061F196BB99213D50306648AC33CDC78E8F8A1563FFBF3BD3EB",
        "68E8A16C0AC905F692904ABCC004B1ACF12106BD0A15B6E708D76E72B9288EF2",
        "9436A60C403F4F8BAC4DD3E393E25419E634FC2B3DAF247F6092A802F60D5C58",
        "A140EAEF3893D574CB83C01D951A53F51975760BE57F3BBD89817498D2158352",
        "95A2BCCE25359D033FC654BD6A9E462E5BD0686FF6DDD7455F71FFF15AFFD3F0",
        "B04320190B1E90CEDF6AC570147A23AE6F0EAE45034E6C62124DD6E8978F78AD",
        "A504E3B43C1DD36794217FA1B05AC046C4131854C3D3E3A5B5967A64A861F0A2",
        "897F7B35D1C0E21D84D75CFFAC08C73E744A16A47EE76E28A0B03849888D10FF",
        "24443BB424B12C41EAF6D34D925205901F5CBA59CFEBA35224660DB3848B0BF5",
        "0825403FB3F681AB2B036DBBA25483D5CB98BD56F3DF95F0A7A705A2F6FD804B",
        "9CE7BC68062182CF5D9F4A98C5A4ED1F3B4CE4EA817D19ED7EF2CE98E6F5864D"],
    w_hex=[
        "63253798B7535975A90F202561FC54570FEE88BF69E3B7A512697069E59E1F5D",
        "42D54B984AF01D710BA0030C18738F6B14E4DF472ACAF89399228D85AF117904",
        "B426DFF040C49F9A43BCD7FD7D757B7D1D8D7311C08FC3B57616C5EE137785A3",
        "28D19396DBDFAC50EEE62B1C7F994BB6F9BD9EFB2221A1BE1B6EB3E8F71485B4",
        "A3EEF46E1B99F614D7BD7F57574BA7EBB502AF0BDABA0787C5C4DBC56A344A25",
        "A06790B605CEA0BBAF34776D6B1FC0198A02D05BBAAC6F64A555AB2CA576F0DA",
        "B405CBBF22197B94FD18D27DA0B0E52C8754EE94279634691FEA6E13FFD0584E",
        "AA2A94A7E2259B671896302B4275AE3E8CF2010098D5BEAF19D0A6E60354E1C5",
        "5C97E64F848B06D39BA8828FF59502C081D3DAE68F35F7E6448DB96D220A0FBA",
        "02BE03C51BF062B6F564AE0BFB42DCA36E71D387512E3BCCCA3379B73EC47176",
        "52BE92FB9E78BA9E1D80A156065804935742DBD2B967543011AAC53333909FBF",
        "5FADEC14A2FBD15248E77467442A69698246FB0314C7A8246D952219DD2144ED"],
    klen_bits=0x1A0,   # 0x01A0 已是比特数（mlen 0xA0 + K2_len 0x100）
    K_hex="58373260F067EC48667C21C144F8BC33CD3049788651FFD5F738003E51DF3117"
          "4D0E4E402FD87F4581B612F74259DB574F67ECE6",
    K1_hex="58373260F067EC48667C21C144F8BC33CD304978",
    C2_hex="1B5F5B0E951489682F3E64E1378CDD5DA9513B1C",
    K2_hex="8651FFD5F738003E51DF31174D0E4E402FD87F4581B612F74259DB574F67ECE6",
    C3_hex="BA672387BCD6DE5016A158A52BB2E7FC429197BCAB70B25AFEE37A2B9DB9F367",
    K1_sm4_hex="58373260F067EC48667C21C144F8BC33",
    M_pad_hex="4368696E65736520494245207374616E646172640C0C0C0C0C0C0C0C0C0C0C0C",
    C2_sm4_hex="E05B6FAC6F11B965268C994F00DBA7A8BB00FD60583546CBDF4649250863F10A",
    K2_sm4_hex="CD3049788651FFD5F738003E51DF31174D0E4E402FD87F4581B612F74259DB57",
    C3_sm4_hex="FD3C98DD92C44C68332675A370CCEEDE31E0C5CD209C257601149D12B394A2BE",
)


def selftest():
    results = []

    def check(name, ok, detail=""):
        results.append((name, bool(ok)))
        print(f"[{'PASS' if ok else 'FAIL'}] {name}" + (f"  {detail}" if detail and not ok else ""))

    A = A_SIG
    D = A_ENC
    M_sig = bytes.fromhex(A["M_hex"])
    w_bytes = bytes.fromhex("".join(A["w_hex"]))
    t_bytes = bytes.fromhex("".join(A["t_hex"]))
    W = f12_from_hex96(w_bytes)
    Tt = f12_parse_hex(A["t_hex"])
    Uu = f12_parse_hex(A["u_hex"])

    # S01 SM3 KAT（GM/T 0004 附录 A 示例1）
    check("S01 SM3('abc') KAT",
          sm3(b"abc").hex() == "66c7f0f462eeedd9d1f2d46bdc10e4e24167c4875cf2f7a2297da02b8f4ba8e0")
    # S02 H1（0044.2 §5.4.2.2；附录 A h1）
    check("S02 H1(IDA||hid,N) == 附录A h1", h1(b"Alice\x01", N) == A["h1"])
    # S03 H2（0044.2 §5.4.2.3；附录 A h）
    check("S03 H2(M||w,N) == 附录A h", h2(M_sig + w_bytes, N) == A["h"])
    # S04 参数（第5部分 §1）
    def _prime(n):
        for p in (2,3,5,7,11,13,17,19,23,29,31,37):
            if n % p == 0: return n == p
        d = n-1; r = 0
        while d % 2 == 0: d //= 2; r += 1
        for a in (2,3,5,7,11,13,17,19,23,29,31,37):
            x = pow(a, d, n)
            if x in (1, n-1): continue
            for _ in range(r-1):
                x = x*x % n
                if x == n-1: break
            else: return False
        return True
    check("S04 q(t)/N(t)/tr/素性/N|Φ12(q)",
          Q == 36*T_PARAM**4 + 36*T_PARAM**3 + 24*T_PARAM**2 + 6*T_PARAM + 1 and
          N == 36*T_PARAM**4 + 36*T_PARAM**3 + 18*T_PARAM**2 + 6*T_PARAM + 1 and
          TR == 6*T_PARAM*T_PARAM + 1 and N == Q + 1 - TR and
          _prime(Q) and _prime(N) and (Q**4 - Q**2 + 1) % N == 0)
    # S05-S06 生成元（0044.1 §7.2 g)/h)）
    check("S05 P1∈E 且 [N]P1=O", ec_on_curve(P1) and ec_mul(P1, N) is None)
    check("S06 P2∈E' 且 [N]P2=O", f2_on_curve(P2) and f2_mulp(P2, N) is None)
    # S07 签名密钥链（0044.2 §5.3）
    check("S07a [ks]P2 == Ppub-s", f2_mulp(P2, A["ks"]) == A["ppub"])
    check("S07b t1 == H1+ks", (A["h1"] + A["ks"]) % N == A["t1"])
    check("S07c [t2]P1 == dsA", ec_mul(P1, A["t2"]) == A["dsA"])
    check("S07d [h1]P2+Ppub-s == P（验证侧 B6）",
          f2_addp(f2_mulp(P2, A["h1"]), A["ppub"]) == A["P"])
    # S08-S09 签名链
    r_rec = (A["l"] + A["h"]) % N
    check("S08 r=l+h 且整数等于印刷 r 串（含前导 0）",
          int(A["r_printed"], 16) == r_rec)
    check("S09 S == [l]dsA（A6）", ec_mul(A["dsA"], A["l"]) == A["S"])
    # S10 塔自检：Fq12 单位元/塔结构
    # S10 塔自检：Fq12 单位元、w^12=-2（ω·ω^11 = ω^12 = -2）
    check("S10 Fq12 单位元与 w^12=-2",
          f12_is_one([1]) and f12_eq(f12_mul([0, 1], f12_pow([0, 1], 11)), [-2 % Q]))
    # S11 配对结构性质（0044.1 §7.2 i)）
    g_mine = rate_pairing(P1, P2)
    check("S11 e(P1,P2)≠1 且 e^N=1", gN_ok if (gN_ok := f12_is_one(f12_pow(g_mine, N))) and not f12_is_one(g_mine) else False)
    t1v = tate_pairing(P1, P2)
    t2v = tate_pairing(ec_dbl(P1), P2)
    check("S11b Tate 金标准双线性", f12_eq(t2v, f12_mul(t1v, t1v)))
    # S12 配对值比对（如实）
    g_rec = f12_pow(W, pow(r_rec, N-2, N))     # g = w^(r^-1)，w/r 均已验证
    check("S12 实现配对值 == 示例 g（由 w^(r^-1) 恢复）", f12_eq(g_mine, g_rec),
          "未命中：穷举记录见 NOTES.md")
    # S13 示例数据自洽（数据侧双线性）
    check("S13 示例自洽: g^h==t 且 u*t==w'",
          f12_eq(f12_pow(g_rec, A["h"]), Tt) and f12_eq(f12_mul(Uu, Tt), W))
    # S14-S19 附录 D
    check("S14 H1(IDB||hid=03,N) == 附录D h1", h1(D["IDB"] + bytes([D["hid"]]), N) == D["h1"])
    ke = D["t2"] * D["t1"] % N
    check("S15a ke=t2·t1 恢复且 [ke]P1==Ppub-e", ec_mul(P1, ke) == D["ppub_e"])
    check("S15b [t2]P2 == deB", f2_mulp(P2, D["t2"]) == D["deB"])
    check("S15c QB == [H1]P1+Ppub-e（A1）",
          ec_addp(ec_mul(P1, D["h1"]), D["ppub_e"]) == D["QB"])
    M = bytes.fromhex(D["M_hex"])
    c1 = D["C1"]
    w_bytes_d = bytes.fromhex("".join(D["w_hex"]))
    check("S16 K == KDF(C1||w||IDB,klen)（A6）",
          kdf(g1_serialise(c1) + w_bytes_d + D["IDB"], D["klen_bits"]) == bytes.fromhex(D["K_hex"]))
    K = bytes.fromhex(D["K_hex"])
    Mlen = len(M)
    check("S16b K1/K2 切分", K[:Mlen].hex().upper() == D["K1_hex"] and K[Mlen:].hex().upper() == D["K2_hex"])
    c2 = bytes(a ^ b for a, b in zip(M, K[:Mlen]))
    check("S17a C2 == M⊕K1", c2.hex().upper() == D["C2_hex"])
    check("S17b C3 == SM3(C2||K2)（A7 MAC）",
          mac(K[Mlen:], c2).hex().upper() == D["C3_hex"])
    k1s = bytes.fromhex(D["K1_sm4_hex"])
    mpad = bytes.fromhex(D["M_pad_hex"])
    check("S17c SM4-ECB: Enc(K1,Mpad)==C2'（分支 b）",
          sm4_ecb_encrypt(k1s, mpad).hex().upper() == D["C2_sm4_hex"])
    check("S17d SM4-ECB 解密回达", sm4_ecb_decrypt(k1s, sm4_ecb_encrypt(k1s, mpad)) == mpad)
    check("S17e C3' == MAC(K2',C2')（分支 b）",
          mac(bytes.fromhex(D["K2_sm4_hex"]), sm4_ecb_encrypt(k1s, mpad)).hex().upper() == D["C3_sm4_hex"])
    # 解密链（B3/B4）：w' 取示例印刷值（配对值未复现，见 S12）
    kd = kdf(g1_serialise(c1) + w_bytes_d + D["IDB"], len(c2)*8 + 256)
    check("S18 解密链: M'==M 且 u==C3（w' 取印刷值）",
          bytes(a ^ b for a, b in zip(c2, kd[:len(c2)])) == M and
          mac(kd[len(c2):], c2).hex().upper() == D["C3_hex"])
    # S19 配对值（附录 D g/w）
    check("S19 附录D g、w 印刷值 μ_N 成员",
          f12_is_one(f12_pow(f12_parse_hex(D["g_hex"]), N)) and
          f12_is_one(f12_pow(f12_parse_hex(D["w_hex"]), N)))
    # S20-S21 KatVectors 落曲线实证（标准参数性判定）
    ks_pub = bytes.fromhex(
        "3C8D6F201325962A1A3998FEFC5F21BFBA868CEE02DB4CACAFEFCC875C823AD1"
        "340E29CE8AD3E6116D07081221A6209DCB1D6F395CD6E2C62D568098A10A90F8"
        "18D15CD1F4965CCAFDF53E83012776A0956F70DCAA6AB16C6FD6FC24320B3D34"
        "76F8C6753BAB88664C23E7869AD14741F5E1A24F51179383AD96B4D1EF14324A")
    ks_priv = bytes.fromhex(
        "66442F63B32F2B6038612A1C252EF5EAF2FAFB11A42CAD3208D03E076A9E5C0A"
        "3436A48FF10FB889F3998AC9087C7DC8CB557AD878119B895C2D5AF2BA6DF5A1")
    ok20 = (f2_on_curve(g2_parse(ks_pub)) and f2_mulp(g2_parse(ks_pub), N) is None and
            ec_on_curve(g1_parse(ks_priv)) and ec_mul(g1_parse(ks_priv), N) is None)
    check("S20 KAT签名: pubKey∈G2,[N]=O；privKey∈G1,[N]=O（标准参数）", ok20)
    ke_pub = bytes.fromhex(
        "863A6616AC9EDED38AADFE06E9F94C77D80BE82EBB0D48503B261B1141EB52F8"
        "A0D8599CF2CAFD51C989FDD9127F0A50B309AF630F01CD5A5CC3A986D18C8F68")
    ke_priv = bytes.fromhex(
        "490E99C25EF0E03AF7D210D9D38E72EE1789B58421201C31CB71C577E4DEECCE"
        "092AA188B68B11B614CDE33627F5C1DE33FFD3B5A06FAD5C3DA203653C37BF52"
        "49A6B8885093729F2C1FDDADC637DD9210B0CBD8B07BB3B8823A3EF0B413CD37"
        "41122FC108F1C826A081A42369634A4E20B502753916B20940FEEA33B13797")
    ok21a = ec_on_curve(g1_parse(ke_pub)) and ec_mul(g1_parse(ke_pub), N) is None
    ok21b = f2_on_curve(g2_parse(ke_priv)) and f2_mulp(g2_parse(ke_priv), N) is None
    check("S21a KAT加密: pubKey∈G1(QB) 且 [N]=O（标准参数）", ok21a)
    check("S21b KAT加密: privKey∈G2(deB) 且 [N]=O（标准参数）", ok21b,
          "落不上 E'（四种分量序组合均试过）；该向量 privKey/密文长度亦有缺陷，见 NOTES.md")
    # S22 汇总
    n_pass = sum(1 for _, ok in results if ok)
    print(f"\n== selftest: {n_pass}/{len(results)} PASS ==")
    return results


if __name__ == "__main__":
    selftest()

