# 各份文档

前几张表给出每份文档的证据，接着给出所读文本以及外部来源触及不到的部分，最后给出本库的边界。[table.py](tools/table.py) 根据笔记中的文件和 [results](results/) 中的记录生成除最后一张以外的各表。

## 证据

<!-- sizes -->

|  | 规模 |  |
| --- | --: | --- |
| 定义代码行数 | 42,204 | 不含引理与定理 |
| 条款数 | 5,536 | 2,833 条已定义或已证明，1,514 条 guidance，950 条 elsewhere，239 条 omitted |
| 定理数 | 4,887 | 条款表指名的定理 |
| 向量行数 | 866,672 | 按文档求和，其中部分文档共用文件；624,110 行来自 ACVP、CAVP 与 Wycheproof |
| 变异体数 | 196,559 | 195,194 个被抓住，1,365 个得到解释 |
| 已证明与外部规格相等的文档 | 34 | 由 1,462 条定理（含引理）证明 |
| 有第二文本的文档 | 71 | 其中 15 份与首份文本至少五分之一的代码行相同 |

<!-- end -->

A 至 D 档的表格链接到定义、条款表及其向量与来源。*Theorems* 是条款表指名的定理数。*Vectors* 统计完整文件中的不同行数，每行是一次调用及其预期结果；笔记中保存了这些文件的样本。*Mutants* 下括号中的数字是在 `survivors.tsv` 中得到解释的变异体数，并链接到原因。

最后三列列出外部来源。"Text" 指文档自身的例子；*Published vectors* 下的某个库指随其测试保存的取值。方括号中的说明把来源限定到某一部分。"=" 之后的规格是已证明相等的。只覆盖某个构造之下的模式的证明不计入档位；Cryptol 与 HACL* 只做运行，同样不计入（往往[只覆盖部分操作](references/README.md#specifications-in-other-languages)）。

语言名称代表其标准库。Python 包为 cryptography 及其 cryptography_vectors 集合、PyCryptodome、ecdsa、aioquic 和 jwcrypto。Rust 的 crate 有 keccak、aegis、sframe、p256 及其同类、curve25519-dalek、ed448-goldilocks、ark-vrf、akd、privacypass、frost 和 opaque-ke。Go 的模块有 x/crypto、CIRCL、gnark-crypto 和 curve25519-voi。noble 用 JavaScript，Bouncy Castle 用 Java，Digest::SHA 用 Perl，Botan 与 mlspp 用 C++。PARI 是数论系统，CCTV 是 C2SP 的社区测试向量集合。这些及其他项目的来源与版本随向量一并给出。

<!-- documents -->

**A. 已证明与外部规格相等，并在已发布向量和外部实现上测试过**（34）

| 文档 | 条款 | 定理 | 向量 | 变异体 | 已发布向量 | 实现 | 规格 |
| --- | --: | --: | --: | --: | --- | --- | --- |
| [FIPS 180-4](lean/Standards/Fips180.lean)，SHA-1、SHA-2 | [72](lean/Standards/Fips180/clauses.tsv) | 52 | [9,520](vectors/Fips180/) | 3,700（[3](lean/Standards/Fips180/survivors.tsv)） | 文本、ACVP、CAVP、RFC 6234 | Python、Digest::SHA | = [verified-garbage](references/verified-garbage/Agree/Fips180.lean)、[wychelean](references/wychelean/Agree/Fips180.lean)；Cryptol、HACL* |
| [FIPS 202](lean/Standards/Fips202.lean)，SHA-3、SHAKE | [61](lean/Standards/Fips202/clauses.tsv) | 73 | [52,288](vectors/Fips202/) | 2,293（[12](lean/Standards/Fips202/survivors.tsv)） | 文本、ACVP、CAVP、NIST 示例、XKCP、Botan、Rooterberg | Python、PyCryptodome、keccak | = [verified-garbage](references/verified-garbage/Agree/Fips202.lean)、[SymCrypt](references/symcrypt/Agree/Fips202.lean)、[wychelean](references/wychelean/Agree/Fips202.lean)；Cryptol、HACL* |
| [RFC 9861](lean/Standards/Rfc9861.lean)，TurboSHAKE、KangarooTwelve | [27](lean/Standards/Rfc9861/clauses.tsv) | 53 | [3,738](vectors/Rfc9861/) | 1,722（[6](lean/Standards/Rfc9861/survivors.tsv)） | 文本、noble-hashes（KT128）、VDAF 草案（TurboSHAKE128） | PyCryptodome、noble | = [wychelean](references/wychelean/Agree/Rfc9861.lean)（TurboSHAKE） |
| [RFC 7693](lean/Standards/Rfc7693.lean)，BLAKE2 | [27](lean/Standards/Rfc7693/clauses.tsv) | 26 | [2,307](vectors/Rfc7693/) | 1,871（[8](lean/Standards/Rfc7693/survivors.tsv)） | 文本、cryptography_vectors、BLAKE2/BLAKE2、Botan、OpenSSL | Python、x/crypto、RFC 附带代码 | = [verified-garbage](references/verified-garbage/Agree/Rfc7693.lean)；Cryptol、HACL* |
| [FIPS 198-1](lean/Standards/Fips198.lean)，HMAC | [13](lean/Standards/Fips198/clauses.tsv) | 14 | [14,389](vectors/Fips198/) | 423（[4](lean/Standards/Fips198/survivors.tsv)） | ACVP、Wycheproof、RFC 2202、RFC 4231 | Python | = [verified-garbage](references/verified-garbage/Agree/Fips198.lean)；Cryptol、HACL* |
| [RFC 2104](lean/Standards/Rfc2104.lean)，HMAC | [7](lean/Standards/Rfc2104/clauses.tsv) | 10 | [14,525](vectors/Rfc2104/) | 233 | 文本、ACVP、Wycheproof、RFC 2202、RFC 4231 | Python | = [verified-garbage](references/verified-garbage/Agree/Rfc2104.lean)；Cryptol、HACL* |
| [RFC 5869](lean/Standards/Rfc5869.lean)，HKDF | [24](lean/Standards/Rfc5869/clauses.tsv) | 7 | [6,411](vectors/Rfc5869/) | 194（[2](lean/Standards/Rfc5869/survivors.tsv)） | 文本、ACVP、Wycheproof | OpenSSL | = [verified-garbage](references/verified-garbage/Agree/Rfc5869.lean)；Cryptol、HACL* |
| [SP 800-132](lean/Standards/Sp800132.lean)，PBKDF | [24](lean/Standards/Sp800132/clauses.tsv) | 14 | [268](vectors/Sp800132/) | 1,014（[1](lean/Standards/Sp800132/survivors.tsv)） | ACVP、Wycheproof | Python | = [verified-garbage](references/verified-garbage/Agree/Sp800132.lean) |
| [RFC 8018](lean/Standards/Rfc8018.lean)，PKCS #5 | [44](lean/Standards/Rfc8018/clauses.tsv) | 36 | [2,283](vectors/Rfc8018/) | 2,278（[1](lean/Standards/Rfc8018/survivors.tsv)） | ACVP、Wycheproof、RFC 6070、RFC 9879 | OpenSSL、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Rfc8018.lean)（PBKDF2、HMAC、AES-CBC） |
| [RFC 7914](lean/Standards/Rfc7914.lean)，scrypt | [18](lean/Standards/Rfc7914/clauses.tsv) | 17 | [688](vectors/Rfc7914/) | 1,092（[6](lean/Standards/Rfc7914/survivors.tsv)） | 文本、Botan、scrypt-js、Rooterberg | OpenSSL、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Rfc7914.lean)；Cryptol |
| [RFC 9106](lean/Standards/Rfc9106.lean)，Argon2 | [48](lean/Standards/Rfc9106/clauses.tsv) | 46 | [777](vectors/Rfc9106/) | 3,355（[5](lean/Standards/Rfc9106/survivors.tsv)） | 文本、cryptography_vectors、phc-winner-argon2、Botan、OpenSSL | x/crypto、cryptography | = [verified-garbage](references/verified-garbage/Agree/Rfc9106.lean) |
| [FIPS 197](lean/Standards/Fips197.lean)，AES | [97](lean/Standards/Fips197/clauses.tsv) | 63 | [7,094](vectors/Fips197/) | 1,505（[7](lean/Standards/Fips197/survivors.tsv)） | 文本、ACVP、CAVP | OpenSSL、cryptography | = [verified-garbage](references/verified-garbage/Agree/Fips197.lean)、[SymCrypt](references/symcrypt/Agree/Fips197.lean)、[wychelean](references/wychelean/Agree/Fips197.lean)；Cryptol、HACL* |
| [SP 800-38A](lean/Standards/Sp80038a.lean)，ECB、CBC、CFB、OFB、CTR | [82](lean/Standards/Sp80038a/clauses.tsv) | 76 | [30,666](vectors/Sp80038a/) | 2,000（[6](lean/Standards/Sp80038a/survivors.tsv)） | 文本、ACVP、CAVP、Wycheproof | OpenSSL、cryptography、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Sp80038a.lean)；Cryptol、HACL* |
| [SP 800-38B](lean/Standards/Sp80038b.lean)，CMAC | [26](lean/Standards/Sp80038b/clauses.tsv) | 25 | [1,854](vectors/Sp80038b/) | 440（[1](lean/Standards/Sp80038b/survivors.tsv)） | 文本、ACVP、Wycheproof | cryptography、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Sp80038b.lean)；Cryptol |
| [RFC 4493](lean/Standards/Rfc4493.lean)，AES-CMAC | [18](lean/Standards/Rfc4493/clauses.tsv) | 11 | [1,573](vectors/Rfc4493/) | 453（[4](lean/Standards/Rfc4493/survivors.tsv)） | 文本、ACVP、CAVP、Wycheproof、Rooterberg、Botan、LibTomCrypt | cryptography | = [verified-garbage](references/verified-garbage/Agree/Rfc4493.lean)；Cryptol |
| [SP 800-38C](lean/Standards/Sp80038c.lean)，CCM | [37](lean/Standards/Sp80038c/clauses.tsv) | 47 | [21,939](vectors/Sp80038c/) | 2,238（[22](lean/Standards/Sp80038c/survivors.tsv)） | 文本、ACVP、CAVP、Wycheproof | cryptography、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Sp80038c.lean) |
| [SP 800-38D](lean/Standards/Sp80038d.lean)，GCM、GMAC | [51](lean/Standards/Sp80038d/clauses.tsv) | 37 | [84,074](vectors/Sp80038d/) | 1,895（[12](lean/Standards/Sp80038d/survivors.tsv)） | ACVP、CAVP、Wycheproof | cryptography | = [verified-garbage](references/verified-garbage/Agree/Sp80038d.lean)；Cryptol |
| [RFC 5116](lean/Standards/Rfc5116.lean)，AEAD 接口、AES-GCM、AES-CCM | [32](lean/Standards/Rfc5116/clauses.tsv) | 38 | [15,976](vectors/Rfc5116/) | 1,262（[2](lean/Standards/Rfc5116/survivors.tsv)） | ACVP、CAVP、Wycheproof | cryptography | = [verified-garbage](references/verified-garbage/Agree/Rfc5116.lean)（四种算法）；Cryptol |
| [RFC 5297](lean/Standards/Rfc5297.lean)，AES-SIV | [36](lean/Standards/Rfc5297/clauses.tsv) | 26 | [4,639](vectors/Rfc5297/) | 2,264（[10](lean/Standards/Rfc5297/survivors.tsv)） | 文本、Wycheproof、Rooterberg、OpenSSL、Botan | cryptography、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Rfc5297.lean)；Cryptol |
| [RFC 7253](lean/Standards/Rfc7253.lean)，OCB | [16](lean/Standards/Rfc7253/clauses.tsv) | 22 | [2,591](vectors/Rfc7253/) | 1,795（[1](lean/Standards/Rfc7253/survivors.tsv)） | 文本、Rooterberg、OpenSSL、go-crypto | cryptography、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Rfc7253.lean) |
| [RFC 8439](lean/Standards/Rfc8439.lean)，ChaCha20、Poly1305 | [37](lean/Standards/Rfc8439/clauses.tsv) | 41 | [1,259](vectors/Rfc8439/) | 1,528（[10](lean/Standards/Rfc8439/survivors.tsv)） | 文本、Wycheproof、BoringSSL、OpenSSL | cryptography、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Rfc8439.lean)、[wychelean](references/wychelean/Agree/Rfc8439.lean)；Cryptol、HACL* |
| [RFC 8452](lean/Standards/Rfc8452.lean)，AES-GCM-SIV | [19](lean/Standards/Rfc8452/clauses.tsv) | 30 | [1,796](vectors/Rfc8452/) | 1,381（[2](lean/Standards/Rfc8452/survivors.tsv)） | 文本、ACVP、Wycheproof、Rooterberg、BoringSSL、Botan | cryptography | = [verified-garbage](references/verified-garbage/Agree/Rfc8452.lean)；Cryptol |
| [SP 800-186](lean/Standards/Sp800186.lean)，椭圆曲线 | [124](lean/Standards/Sp800186/clauses.tsv) | 215 | [2,351](vectors/Sp800186/) | 7,485（[98](lean/Standards/Sp800186/survivors.tsv)） | 文本、ACVP、CAVP、Wycheproof、BoringSSL、Botan | cryptography、Bouncy Castle | = [verified-garbage](references/verified-garbage/Agree/Sp800186.lean)（素域上的 Weierstrass 曲线）；Cryptol、HACL* |
| [SEC 1](lean/Standards/Sec1.lean)，ECDH、ECMQV、ECDSA、ECIES | [141](lean/Standards/Sec1/clauses.tsv) | 143 | [48,955](vectors/Sec1/) | 7,520（[93](lean/Standards/Sec1/survivors.tsv)） | ACVP、CAVP、Wycheproof、BoringSSL、Botan | OpenSSL、Bouncy Castle | = [verified-garbage](references/verified-garbage/Agree/Sec1.lean)（素域上的 ECDH 与 ECDSA）；Cryptol、HACL* |
| [FIPS 186-5](lean/Standards/Fips186.lean)，RSA、ECDSA、EdDSA、素数 | [94](lean/Standards/Fips186/clauses.tsv) | 235 | [44,152](vectors/Fips186/) | 7,770（[144](lean/Standards/Fips186/survivors.tsv)） | ACVP、CAVP、Wycheproof、CCTV、BoringSSL、Botan | cryptography、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Fips186.lean)（ECDSA、EdDSA、使用概率素数的 RSA）；Cryptol、HACL* |
| [RFC 6979](lean/Standards/Rfc6979.lean)，确定性 DSA 与 ECDSA | [49](lean/Standards/Rfc6979/clauses.tsv) | 59 | [3,783](vectors/Rfc6979/) | 1,836（[4](lean/Standards/Rfc6979/survivors.tsv)） | 文本、ACVP、CAVP、CCTV | cryptography、PyCryptodome、ecdsa、RFC 附带代码 | = [verified-garbage](references/verified-garbage/Agree/Rfc6979.lean)（素域上的 ECDSA）；Cryptol、HACL* |
| [RFC 7748](lean/Standards/Rfc7748.lean)，X25519、X448 | [20](lean/Standards/Rfc7748/clauses.tsv) | 62 | [3,422](vectors/Rfc7748/) | 1,505（[13](lean/Standards/Rfc7748/survivors.tsv)） | 文本、ACVP、Wycheproof | cryptography、PARI | = [verified-garbage](references/verified-garbage/Agree/Rfc7748.lean)、[wychelean](references/wychelean/Agree/Rfc7748.lean)；Cryptol、HACL* |
| [RFC 8032](lean/Standards/Rfc8032.lean)，Ed25519、Ed448 | [49](lean/Standards/Rfc8032/clauses.tsv) | 122 | [13,136](vectors/Rfc8032/) | 3,183（[18](lean/Standards/Rfc8032/survivors.tsv)） | 文本、ACVP、Wycheproof、CCTV | cryptography、PyCryptodome、RFC 附带代码 | = [verified-garbage](references/verified-garbage/Agree/Rfc8032/)（五种方案中的两种）；HACL* |
| [RFC 8017](lean/Standards/Rfc8017.lean)，PKCS #1 | [58](lean/Standards/Rfc8017/clauses.tsv) | 98 | [22,016](vectors/Rfc8017/) | 3,235（[20](lean/Standards/Rfc8017/survivors.tsv)） | ACVP、CAVP、Wycheproof、RSA Laboratories、BoringSSL | OpenSSL、PyCryptodome | = [verified-garbage](references/verified-garbage/Agree/Rfc8017.lean)（两个素因子）；Cryptol、HACL* |
| [SP 800-56A Rev. 3](lean/Standards/Sp80056a.lean)，Diffie-Hellman 与 MQV 方案 | [179](lean/Standards/Sp80056a/clauses.tsv) | 114 | [19,499](vectors/Sp80056a/) | 3,968（[18](lean/Standards/Sp80056a/survivors.tsv)） | ACVP、CAVP、Wycheproof | OpenSSL、Bouncy Castle | = [verified-garbage](references/verified-garbage/Agree/Sp80056a/)（Diffie-Hellman）；Cryptol、HACL* |
| [RFC 3526](lean/Standards/Rfc3526.lean)，MODP 群 | [13](lean/Standards/Rfc3526/clauses.tsv) | 37 | [18](vectors/Rfc3526/) | 659 | 文本、cryptography_vectors | OpenSSL | = [verified-garbage](references/verified-garbage/Agree/Rfc3526.lean) |
| [RFC 7919](lean/Standards/Rfc7919.lean)，FFDHE 群 | [35](lean/Standards/Rfc7919/clauses.tsv) | 33 | [91](vectors/Rfc7919/) | 1,378（[2](lean/Standards/Rfc7919/survivors.tsv)） | 文本 | OpenSSL | = [verified-garbage](references/verified-garbage/Agree/Rfc7919.lean)；HACL* |
| [FIPS 203](lean/Standards/Fips203.lean)，ML-KEM | [107](lean/Standards/Fips203/clauses.tsv) | 87 | [9,796](vectors/Fips203/) | 4,295（[17](lean/Standards/Fips203/survivors.tsv)） | ACVP、Wycheproof、CCTV、cryptography_vectors | cryptography | = [verified-garbage](references/verified-garbage/Agree/Fips203.lean)、[SymCrypt](references/symcrypt/Agree/Fips203.lean)、[wychelean](references/wychelean/Agree/Fips203.lean)；Cryptol |
| [FIPS 204](lean/Standards/Fips204.lean)，ML-DSA | [103](lean/Standards/Fips204/clauses.tsv) | 167 | [3,907](vectors/Fips204/) | 6,849（[55](lean/Standards/Fips204/survivors.tsv)） | ACVP、Wycheproof、cryptography_vectors、CCTV、BoringSSL | cryptography | = [verified-garbage](references/verified-garbage/Agree/Fips204.lean)、[wychelean](references/wychelean/Agree/Fips204.lean)（不含预哈希）；Cryptol |

**B. 在已发布向量和外部实现上测试过**（38）

| 文档 | 条款 | 定理 | 向量 | 变异体 | 已发布向量 | 实现 | 规格 |
| --- | --: | --: | --: | --: | --- | --- | --- |
| [SP 800-185](lean/Standards/Sp800185.lean)，cSHAKE、KMAC、TupleHash、ParallelHash | [47](lean/Standards/Sp800185/clauses.tsv) | 86 | [3,749](vectors/Sp800185/) | 2,563（[8](lean/Standards/Sp800185/survivors.tsv)） | ACVP、Wycheproof、NIST 示例、Botan、Rooterberg | OpenSSL、PyCryptodome、noble |  |
| [SP 800-108 Rev. 1](lean/Standards/Sp800108.lean)，基于 PRF 的密钥派生 | [27](lean/Standards/Sp800108/clauses.tsv) | 30 | [28,034](vectors/Sp800108/) | 1,185（[3](lean/Standards/Sp800108/survivors.tsv)） | ACVP、CAVP、Botan、OpenSSL | OpenSSL、cryptography、PyCryptodome |  |
| [SP 800-56C Rev. 2](lean/Standards/Sp80056c.lean)，密钥协商中的密钥派生 | [30](lean/Standards/Sp80056c/clauses.tsv) | 30 | [10,041](vectors/Sp80056c/) | 1,223（[4](lean/Standards/Sp80056c/survivors.tsv)） | ACVP、Wycheproof | OpenSSL、cryptography |  |
| [SP 800-135 Rev. 1](lean/Standards/Sp800135.lean)，IKE、TLS 1.2、SSH、SRTP、SNMP、TPM 的密钥派生 | [25](lean/Standards/Sp800135/clauses.tsv) | 54 | [32,688](vectors/Sp800135/) | 3,195（[6](lean/Standards/Sp800135/survivors.tsv)） | ACVP、CAVP、RFC 中的示例、NSS、OpenSSL、Botan | OpenSSL |  |
| [SP 800-38A 增补](lean/Standards/Sp80038aAdd.lean)，密文窃取 | [13](lean/Standards/Sp80038aAdd/clauses.tsv) | 20 | [13,336](vectors/Sp80038aAdd/) | 899（[1](lean/Standards/Sp80038aAdd/survivors.tsv)） | ACVP、RFC 3962 | OpenSSL | [verified-garbage](references/verified-garbage/Agree/Sp80038aAdd.lean)（其下的模式） |
| [SP 800-38F](lean/Standards/Sp80038f.lean)，KW、KWP | [50](lean/Standards/Sp80038f/clauses.tsv) | 35 | [18,027](vectors/Sp80038f/) | 1,175（[42](lean/Standards/Sp80038f/survivors.tsv)） | ACVP、CAVP、Wycheproof、Botan | OpenSSL、cryptography | Cryptol |
| [RFC 3394](lean/Standards/Rfc3394.lean)，AES 密钥包装 | [22](lean/Standards/Rfc3394/clauses.tsv) | 9 | [9,152](vectors/Rfc3394/) | 1,055（[17](lean/Standards/Rfc3394/survivors.tsv)） | 文本、ACVP、CAVP、Wycheproof | OpenSSL、cryptography | Cryptol |
| [RFC 5649](lean/Standards/Rfc5649.lean)，带填充的 AES 密钥包装 | [16](lean/Standards/Rfc5649/clauses.tsv) | 15 | [4,982](vectors/Rfc5649/) | 569（[8](lean/Standards/Rfc5649/survivors.tsv)） | 文本、ACVP、CAVP、Wycheproof | OpenSSL、cryptography | Cryptol |
| [SP 800-38G](lean/Standards/Sp80038g.lean)，FF1、FF3 | [33](lean/Standards/Sp80038g/clauses.tsv) | 43 | [60,701](vectors/Sp80038g/) | 2,435（[8](lean/Standards/Sp80038g/survivors.tsv)） | ACVP（FF1）、Wycheproof（FF1）、NIST 示例 | Bouncy Castle |  |
| [SP 800-232](lean/Standards/Sp800232.lean)，Ascon | [142](lean/Standards/Sp800232/clauses.tsv) | 63 | [9,232](vectors/Sp800232/) | 3,210（[8](lean/Standards/Sp800232/survivors.tsv)） | ACVP、Wycheproof、ascon-c、OpenSSL | Zig、Bouncy Castle |  |
| [RFC 10032](lean/Standards/Rfc10032.lean)，AEGIS | [115](lean/Standards/Rfc10032/clauses.tsv) | 66 | [2,546](vectors/Rfc10032/) | 4,956（[17](lean/Standards/Rfc10032/survivors.tsv)） | 文本、Wycheproof、libsodium（AEGIS-128L、AEGIS-256） | aegis、Zig | Cryptol |
| [SP 800-90A Rev. 1](lean/Standards/Sp80090a.lean)，DRBG | [139](lean/Standards/Sp80090a/clauses.tsv) | 97 | [22,678](vectors/Sp80090a/) | 4,145（[23](lean/Standards/Sp80090a/survivors.tsv)） | ACVP、CAVP、BoringSSL | OpenSSL | Cryptol、HACL* |
| [SP 800-56B Rev. 2](lean/Standards/Sp80056b.lean)，RSA 密钥协商 | [147](lean/Standards/Sp80056b/clauses.tsv) | 137 | [10,369](vectors/Sp80056b/) | 4,329（[90](lean/Standards/Sp80056b/survivors.tsv)） | ACVP、Wycheproof、RSA Laboratories | OpenSSL、cryptography、PyCryptodome |  |
| [FIPS 205](lean/Standards/Fips205.lean)，SLH-DSA | [98](lean/Standards/Fips205/clauses.tsv) | 106 | [3,520](vectors/Fips205/) | 5,273（[21](lean/Standards/Fips205/survivors.tsv)） | ACVP、BoringSSL、Botan | CIRCL |  |
| [RFC 8391](lean/Standards/Rfc8391.lean)，XMSS | [97](lean/Standards/Rfc8391/clauses.tsv) | 121 | [692](vectors/Rfc8391/) | 4,442（[32](lean/Standards/Rfc8391/survivors.tsv)） | RFC 9802（两个签名）、Botan、liboqs | Bouncy Castle、Botan | Cryptol |
| [RFC 8554](lean/Standards/Rfc8554.lean)，LMS、HSS | [67](lean/Standards/Rfc8554/clauses.tsv) | 81 | [262](vectors/Rfc8554/) | 3,450（[29](lean/Standards/Rfc8554/survivors.tsv)） | 文本、Botan、liboqs、TF-PSA-Crypto | Bouncy Castle、OpenJDK |  |
| [RFC 9858](lean/Standards/Rfc9858.lean)，LMS 的更多参数集 | [40](lean/Standards/Rfc9858/clauses.tsv) | 6 | [302](vectors/Rfc9858/) | 345（[4](lean/Standards/Rfc9858/survivors.tsv)） | 文本、ACVP | Bouncy Castle |  |
| [RFC 9180](lean/Standards/Rfc9180.lean)，HPKE | [153](lean/Standards/Rfc9180/clauses.tsv) | 87 | [79,968](vectors/Rfc9180/) | 2,101（[44](lean/Standards/Rfc9180/survivors.tsv)） | 文本、CFRG 的文件、Wycheproof（X25519）、Botan（P-384）、BoringSSL | Go、cryptography、PyCryptodome | HACL* |
| [RFC 9380](lean/Standards/Rfc9380.lean)，哈希到曲线 | [142](lean/Standards/Rfc9380/clauses.tsv) | 192 | [2,525](vectors/Rfc9380/) | 8,318（[139](lean/Standards/Rfc9380/survivors.tsv)） | 文本、Wycheproof（BLS12-381 G2）、Botan、besu-native、execution-specs、bls12_381、Constantine、noble-curves、Monocypher | CIRCL、gnark-crypto、curve25519-dalek、ed448-goldilocks、p256 |  |
| [RFC 9496](lean/Standards/Rfc9496.lean)，ristretto255、decaf448 | [38](lean/Standards/Rfc9496/clauses.tsv) | 54 | [603](vectors/Rfc9496/) | 1,480（[12](lean/Standards/Rfc9496/survivors.tsv)） | 文本、CIRCL、curve25519-voi、fastcrypto、libsodium | curve25519-dalek、ed448-goldilocks |  |
| [RFC 9497](lean/Standards/Rfc9497.lean)，OPRF | [108](lean/Standards/Rfc9497/clauses.tsv) | 81 | [655](vectors/Rfc9497/) | 1,586（[1](lean/Standards/Rfc9497/survivors.tsv)） | 文本、swift-crypto（错误证明）、libsodium（HashToGroup） | noble |  |
| [RFC 9474](lean/Standards/Rfc9474.lean)，盲 RSA | [30](lean/Standards/Rfc9474/clauses.tsv) | 20 | [500](vectors/Rfc9474/) | 442（[5](lean/Standards/Rfc9474/survivors.tsv)） | 文本、Wycheproof（验证）、privacypass（一种变体） | CIRCL |  |
| [RFC 9591](lean/Standards/Rfc9591.lean)，FROST | [52](lean/Standards/Rfc9591/clauses.tsv) | 65 | [2,949](vectors/Rfc9591/) | 1,581（[4](lean/Standards/Rfc9591/survivors.tsv)） | 文本、ZcashFoundation/frost、CCTV（Ed25519） | noble |  |
| [RFC 9846](lean/Standards/Rfc9846.lean)，TLS 1.3 | [147](lean/Standards/Rfc9846/clauses.tsv) | 77 | [8,601](vectors/Rfc9846/) | 4,616（[26](lean/Standards/Rfc9846/survivors.tsv)） | RFC 8448、ACVP、抓取的连接、Botan、OpenSSL、Mbed TLS（exporter）、TLS-Attacker（CCM） | OpenSSL |  |
| [RFC 9001](lean/Standards/Rfc9001.lean)，QUIC 包保护 | [86](lean/Standards/Rfc9001/clauses.tsv) | 39 | [1,385](vectors/Rfc9001/) | 882（[6](lean/Standards/Rfc9001/survivors.tsv)） | 文本、抓取的连接 | aioquic |  |
| [RFC 9420](lean/Standards/Rfc9420.lean)，MLS | [172](lean/Standards/Rfc9420/clauses.tsv) | 192 | [22,988](vectors/Rfc9420/) | 3,709（[20](lean/Standards/Rfc9420/survivors.tsv)） | 工作组的文件 | mlspp |  |
| [RFC 9605](lean/Standards/Rfc9605.lean)，SFrame | [70](lean/Standards/Rfc9605/clauses.tsv) | 57 | [1,342](vectors/Rfc9605/) | 1,233（[2](lean/Standards/Rfc9605/survivors.tsv)） | 文本、RFC 10079 | sframe |  |
| [RFC 4648](lean/Standards/Rfc4648.lean)，base16、base32、base64 | [28](lean/Standards/Rfc4648/clauses.tsv) | 13 | [62](vectors/Rfc4648/) | 147 | 文本 | Python |  |
| [RFC 7515](lean/Standards/Rfc7515.lean)，JWS | [81](lean/Standards/Rfc7515/clauses.tsv) | 46 | [521](vectors/Rfc7515/) | 587 | 文本、Wycheproof | jwcrypto |  |
| [RFC 7516](lean/Standards/Rfc7516.lean)，JWE | [93](lean/Standards/Rfc7516/clauses.tsv) | 15 | [258](vectors/Rfc7516/) | 542（[6](lean/Standards/Rfc7516/survivors.tsv)） | 文本、Wycheproof | jwcrypto |  |
| [RFC 7518](lean/Standards/Rfc7518.lean)，JWA | [113](lean/Standards/Rfc7518/clauses.tsv) | 42 | [3,908](vectors/Rfc7518/) | 3,543（[2](lean/Standards/Rfc7518/survivors.tsv)） | 文本、Wycheproof | jwcrypto |  |
| [RFC 8037](lean/Standards/Rfc8037.lean)，JOSE 中的 X25519、X448、EdDSA | [22](lean/Standards/Rfc8037/clauses.tsv) | 13 | [1,363](vectors/Rfc8037/) | 200 | 文本、Wycheproof | jwcrypto |  |
| [X.690](lean/Standards/X690.lean)，DER | [265](lean/Standards/X690/clauses.tsv) | 32 | [215](vectors/X690/) | 866（[9](lean/Standards/X690/survivors.tsv)） | 文本 | PyCryptodome、cryptography |  |
| [RFC 5480](lean/Standards/Rfc5480.lean)，X.509 中的椭圆曲线密钥 | [17](lean/Standards/Rfc5480/clauses.tsv) | 18 | [4,735](vectors/Rfc5480/) | 821 | Wycheproof、cryptography_vectors、pkilint、ZLint | OpenSSL、cryptography |  |
| [RFC 8410](lean/Standards/Rfc8410.lean)，X.509 中的 EdDSA、X25519、X448 | [19](lean/Standards/Rfc8410/clauses.tsv) | 11 | [1,360](vectors/Rfc8410/) | 206（[2](lean/Standards/Rfc8410/survivors.tsv)） | 文本、Wycheproof、pkilint、BoringSSL | Bouncy Castle、cryptography |  |
| [RFC 9881](lean/Standards/Rfc9881.lean)，X.509 中的 ML-DSA | [40](lean/Standards/Rfc9881/clauses.tsv) | 20 | [1,918](vectors/Rfc9881/) | 474（[4](lean/Standards/Rfc9881/survivors.tsv)） | 文本、ACVP、Wycheproof、IETF Hackathon、pkilint、ZLint、BoringSSL | Bouncy Castle、cryptography |  |
| [RFC 9909](lean/Standards/Rfc9909.lean)，X.509 中的 SLH-DSA | [21](lean/Standards/Rfc9909/clauses.tsv) | 12 | [1,795](vectors/Rfc9909/) | 543（[4](lean/Standards/Rfc9909/survivors.tsv)） | 文本、IETF Hackathon、pkilint、BoringSSL | Bouncy Castle |  |
| [RFC 9935](lean/Standards/Rfc9935.lean)，X.509 中的 ML-KEM | [35](lean/Standards/Rfc9935/clauses.tsv) | 14 | [476](vectors/Rfc9935/) | 358 | 文本、IETF Hackathon、pkilint、BoringSSL | Bouncy Castle、cryptography |  |

**C. 只有一类外部来源，或来源只覆盖一部分**（13）

| 文档 | 条款 | 定理 | 向量 | 变异体 | 已发布向量 | 实现 | 规格 |
| --- | --: | --: | --: | --: | --- | --- | --- |
| [SP 800-38E](lean/Standards/Sp80038e.lean)，XTS-AES，仅长度与顺序 | [6](lean/Standards/Sp80038e/clauses.tsv) | 5 | [41](vectors/Sp80038e/) | 227 |  | OpenSSL（长度） |  |
| [RFC 8645](lean/Standards/Rfc8645.lean)，重密钥 | [50](lean/Standards/Rfc8645/clauses.tsv) | 85 | [28,312](vectors/Rfc8645/) | 9,043（[7](lean/Standards/Rfc8645/survivors.tsv)） | 文本、ACVP（GCM）、CAVP（GCM）、Wycheproof（GCM） |  | [verified-garbage](references/verified-garbage/Agree/Rfc8645.lean)（其下的模式） |
| [SP 800-90B](lean/Standards/Sp80090b.lean)，熵源 | [94](lean/Standards/Sp80090b/clauses.tsv) | 49 | [1,397](vectors/Sp80090b/) | 1,626（[6](lean/Standards/Sp80090b/survivors.tsv)） | ACVP（conditioning）、SP800-90B_EntropyAssessment（初始估计）、jitterentropy-library（健康检验）、wolfSSL（阈值） |  |  |
| [SP 800-208](lean/Standards/Sp800208.lean)，基于状态哈希的签名 | [74](lean/Standards/Sp800208/clauses.tsv) | 54 | [610](vectors/Sp800208/) | 1,870（[20](lean/Standards/Sp800208/survivors.tsv)） | ACVP（LMS）、RFC 9802（两个签名）、Botan（XMSS）、liboqs（XMSS） | Bouncy Castle（部分） |  |
| [SP 800-227](lean/Standards/Sp800227.lean)，KEM 的使用 | [76](lean/Standards/Sp800227/clauses.tsv) | 57 | [932](vectors/Sp800227/) | 6,020 | ACVP（三种 KEM、MAC、式 15）、BoringSSL（一种复合 KEM） | cryptography（两种 KEM、MAC） |  |
| [RFC 9381](lean/Standards/Rfc9381.lean)，VRF | [57](lean/Standards/Rfc9381/clauses.tsv) | 62 | [855](vectors/Rfc9381/) | 1,012（[5](lean/Standards/Rfc9381/survivors.tsv)） | 文本、ark-vrf（一个套件）、akd（一个套件）、cardano-base（一个套件） | curve25519-voi（一个套件） |  |
| [RFC 9578](lean/Standards/Rfc9578.lean)，Privacy Pass 签发 | [36](lean/Standards/Rfc9578/clauses.tsv) | 22 | [460](vectors/Rfc9578/) | 531（[1](lean/Standards/Rfc9578/survivors.tsv)） | 文本、privacypass、pat-go、privacypass-ts | noble（VOPRF） |  |
| [RFC 9382](lean/Standards/Rfc9382.lean)，SPAKE2 | [17](lean/Standards/Rfc9382/clauses.tsv) | 53 | [129](vectors/Rfc9382/) | 1,686（[5](lean/Standards/Rfc9382/survivors.tsv)） | 文本、krb5（共享值与 K）、connectedhomeip（点、确认密钥） |  |  |
| [RFC 9383](lean/Standards/Rfc9383.lean)，SPAKE2+ | [22](lean/Standards/Rfc9383/clauses.tsv) | 26 | [242](vectors/Rfc9383/) | 1,200 | 文本、Botan、connectedhomeip、matter.js |  |  |
| [RFC 9807](lean/Standards/Rfc9807.lean)，OPAQUE | [120](lean/Standards/Rfc9807/clauses.tsv) | 65 | [287](vectors/Rfc9807/) | 1,797（[39](lean/Standards/Rfc9807/survivors.tsv)） | 文本、opaque-ke、hofmann-elimination |  |  |
| [RFC 7664](lean/Standards/Rfc7664.lean)，Dragonfly | [21](lean/Standards/Rfc7664/clauses.tsv) | 52 | [65](vectors/Rfc7664/) | 1,014（[10](lean/Standards/Rfc7664/survivors.tsv)） | RFC 8492、hostap |  |  |
| [RFC 10024](lean/Standards/Rfc10024.lean)，TLS 1.3 的混合群 | [17](lean/Standards/Rfc10024/clauses.tsv) | 9 | [58](vectors/Rfc10024/) | 194 |  | OpenSSL、Go |  |
| [RFC 9458](lean/Standards/Rfc9458.lean)，Oblivious HTTP | [58](lean/Standards/Rfc9458/clauses.tsv) | 28 | [76](vectors/Rfc9458/) | 873（[7](lean/Standards/Rfc9458/survivors.tsv)） | 文本、QUICHE |  |  |

**D. 文档自身的构造没有外部来源；向量按文本写成，或只调用借来的函数**（3）

| 文档 | 条款 | 定理 | 向量 | 变异体 | 已发布向量 | 实现 | 规格 |
| --- | --: | --: | --: | --: | --- | --- | --- |
| [SP 800-90C](lean/Standards/Sp80090c.lean)，RBG 构造 | [202](lean/Standards/Sp80090c/clauses.tsv) | 44 | [192](vectors/Sp80090c/) | 1,839（[7](lean/Standards/Sp80090c/survivors.tsv)） |  |  |  |
| [SP 800-133 Rev. 2](lean/Standards/Sp800133.lean)，密钥生成 | [46](lean/Standards/Sp800133/clauses.tsv) | 32 | [12,577](vectors/Sp800133/) | 417（[7](lean/Standards/Sp800133/survivors.tsv)） |  |  |  |
| [RFC 8937](lean/Standards/Rfc8937.lean)，随机性封装 | [12](lean/Standards/Rfc8937/clauses.tsv) | 9 | [220](vectors/Rfc8937/) | 369 |  |  |  |

<!-- end -->

<a id="texts-and-gaps"></a>
## 所读文本与缺口

RFC 与 RFC Editor 的文件作了比对；NIST 的出版物按从 PDF 提取的文本阅读，SP 800-232 则按重新录入的版本阅读，随后再与印刷页面比对。[texts.tsv](results/texts.tsv) 给出每份副本的地址。副本分为以下几类。

- *RFC text*：与 RFC Editor 文本文件用词相同的副本，其 SHA-256 置于该文档 `outline.tsv` 的开头。
- *Web page, compared*：丢失了引用或上标的网页副本。与 RFC Editor 文件的每一处可能影响定义的差异，都与 Lean 作了比对。
- *PDF text*：从 PDF 提取的文本，会丢失图形，且常常丢失上标、取整符号和根号。这些根据上下文、向量及下述重录版本补回。*Compared* 表示公式和图形已与印刷页面核对。
- *Retyping*：[第三方对 NIST 出版物的转录](https://tex2e.github.io/nist-translator/)，公式用 LaTeX 表示。

*Errata* 给出所读勘误列表的月份；对 NIST 指其出版物页面及更正说明，对 RFC 指 RFC Editor 的列表（按[第三方仓库](https://github.com/tex2e/rfc-translater)所存版本）。被驳回的勘误报告取自 IETF 2026 年 3 月的副本，双方共有的条目文本相同。*No list* 表示未读任何列表，无论其是否存在。部分 NIST 页面指向更正*电子表格*。*In extracts* 表示整份列表只读了摘录而非原件。已核实且影响计算的勘误会被采用。条款表指名与解读有关的勘误。更新某文档的后继 RFC，只在条款表指名之处才予遵循。

若[第二文本](second/README.md)至少五分之一的代码行也出现在首份文本中，则记为 *alike*；其余记为 *other form*，例如循环被闭式公式或关系取代。有些只覆盖文档的一部分，如其条款表所示。

最后一列列出主要缺口，更多内容见向量旁边的 README。仅针对文本测试的长度限制与拒绝为所有文档共有，通常不重复列出。

<!-- texts -->

| 文档 | 版本 | 副本 | 勘误 | 第二文本 | 没有外部向量或实现覆盖的部分 |
| --- | --- | --- | --- | --- | --- |
| FIPS 180-4 | 2015 年 8 月 | PDF 文本，已比对 | 2026-03 |  | 224 与 256 之外其他 $t$ 的 SHA-512/t |
| FIPS 202 | 2015 年 8 月 | PDF 文本，已比对 | 2026-05 |  | 超过 12 + 2l 轮；宽度低于 200 的海绵 |
| SP 800-185 | 2016 年 12 月 | PDF 文本，已比对 | 2026-03 | [alike](second/lean/Standards/Sp800185Second.lean) | 大多数在字节内部结束的串；附录 B |
| RFC 9861 | 2025 年 10 月 | RFC 文本 | 2026-12 | [alike](second/lean/Standards/Rfc9861Second.lean) |  |
| RFC 7693 | 2015 年 11 月 | RFC 文本 | 2026-12 |  | 标识符 macAlgs |
| FIPS 198-1 | 2008 年 7 月 | PDF 文本，已比对 | 2026-04 |  | 在字节内部结束的文本与密钥 |
| RFC 2104 | 1997 年 2 月 | RFC 文本 | 2026-12 |  |  |
| RFC 5869 | 2010 年 5 月 | RFC 文本 | 2026-12 |  | 对过短 PRK 的拒绝 |
| SP 800-108 Rev. 1 | 2022 年 8 月，2024 年 2 月更新 | PDF 文本，已比对 | 2026-04 | [other form](second/lean/Standards/Sp800108Second.lean) | 重复或在字节内部结束的计数器；4.1 与 4.2 的保护条件 |
| SP 800-56C Rev. 2 | 2020 年 8 月 | PDF 文本，已比对 | 2026-03 | [other form](second/lean/Standards/Sp80056cSecond.lean) | 使用 AES-CMAC 或非反馈模式的两步法（整体）；在字节内部结束的串 |
| SP 800-135 Rev. 1 | 2011 年 12 月 | PDF 文本，已比对 | 2025-06，以及 2016 年的说明 | [other form](second/lean/Standards/Sp800135Second.lean) | IKEv1 的 Ke 及 IKEv2 子 SA 的密钥 |
| SP 800-132 | 2010 年 12 月 | PDF 文本，已与该版本的另一文件比对 | 2026-07 | [other form](second/lean/Standards/Sp800132Second.lean) | 在字节内部结束的串 |
| RFC 8018 | 2017 年 1 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8018Second.lean) | RC5-CBC-Pad |
| RFC 7914 | 2016 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc7914Second.lean) |  |
| RFC 9106 | 2021 年 9 月 | 网页，已比对 | 2026-12 |  |  |
| FIPS 197 | 2023 年 5 月更新 1 | PDF 文本，已比对 | 2026-04 |  | 10、12、14 之外的轮数 |
| SP 800-38A | 2001 年 12 月 | PDF 文本，已比对 | 2026-03 | [other form](second/lean/Standards/Sp80038aSecond.lean) | 既非 1 比特也非整字节的段 |
| SP 800-38A 增补 | 2010 年 10 月 | PDF 文本，已比对 | 2026-05 | [other form](second/lean/Standards/Sp80038aAddSecond.lean) |  |
| SP 800-38B | 2005 年 5 月，2016 年 10 月更新 | PDF 文本，已比对 | 2026-05 |  | 在字节内部结束的消息 |
| RFC 4493 | 2006 年 6 月 | RFC 文本 | 2026-12 |  |  |
| SP 800-38C | 2004 年 5 月，2007 年 7 月更新 | PDF 文本，已比对 | 2026-05 | [alike](second/lean/Standards/Sp80038cSecond.lean) | $2^{32}$ 个八位组或更多的关联数据 |
| SP 800-38D | 2007 年 11 月 | PDF 文本，已比对 | 2026-03 |  | 在字节内部结束的串；IV 的构造与使用限制 |
| SP 800-38E | 2010 年 1 月 | PDF 文本，已比对 | 2026-11 | [other form](second/lean/Standards/Sp80038eSecond.lean) | 末两个分组的顺序 |
| SP 800-38F | 2012 年 12 月 | PDF 文本，已比对 | 2026-12 | [alike](second/lean/Standards/Sp80038fSecond.lean) | 表 1 的上限 |
| RFC 3394 | 2002 年 9 月 | RFC 文本 | 2026-12 | [alike](second/lean/Standards/Rfc3394Second.lean) |  |
| RFC 5649 | 2009 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc5649Second.lean) |  |
| SP 800-38G | 2016 年 3 月，2016 年 8 月更新 | PDF 文本，已比对 | 2026-12 | [other form](second/lean/Standards/Sp80038gSecond.lean) | FF3 用于取值少于百万个的输入 |
| SP 800-232 | 2025 年 8 月 | 重录版本，已比对 | 2026-04 | [alike](second/lean/Standards/Sp800232Second.lean) | 13 至 16 轮；拒绝；流式接口 |
| RFC 5116 | 2008 年 1 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc5116Second.lean) | 接口与 nonce 的形成 |
| RFC 5297 | 2008 年 10 月 | RFC 文本 | 2026-12 |  | 在字节内部结束的串；无输入串的 S2V |
| RFC 7253 | 2014 年 5 月 | RFC 文本 | 2026-12 |  | 在字节内部结束的串；低于 64 位的标签 |
| RFC 8439 | 2018 年 6 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8439Second.lean) |  |
| RFC 8452 | 2019 年 4 月 | 网页，已比对 | 2026-12 |  | $2^{36}$ 字节的限制 |
| RFC 8645 | 2019 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8645Second.lean) | 非 128 位的分组大小 |
| RFC 10032 | 2026 年 9 月 | RFC 文本 | 2026-12 | [alike](second/lean/Standards/Rfc10032Second.lean) | 在字节内部结束的串；1、2、4 之外的次数；9.1.2 |
| SP 800-90A Rev. 1 | 2015 年 6 月 | PDF 文本，已比对 | 2026-03 | [alike](second/lean/Standards/Sp80090aSecond.lean) | 第 9 节各状态、错误状态、A.5、附录 B |
| SP 800-90B | 2018 年 1 月 | PDF 文本，已比对 | 2025-05 | [other form](second/lean/Standards/Sp80090bSecond.lean) | 健全性检验、重启检验、conditioned outputs 的熵 |
| SP 800-90C | 2025 年 9 月 | PDF 文本，已比对 | 2026-03 | [other form](second/lean/Standards/Sp80090cSecond.lean) | 所有构造 |
| SP 800-133 Rev. 2 | 2020 年 6 月 | PDF 文本，已比对 | 2026-03 | [other form](second/lean/Standards/Sp800133Second.lean) | 除 6.3 的方法 3（即 HMAC）之外的全部 |
| RFC 8937 | 2020 年 10 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8937Second.lean) | 封装器本身（其中 HKDF 与签名除外） |
| SP 800-186 | 2023 年 2 月 | PDF 文本，已比对 | 2023-04 的电子表格 | [alike](second/lean/Standards/Sp800186Second.lean) | 附录 B、C、E、G 中的多数映射与过程 |
| SEC 1 | 2009 年 5 月 | PDF 文本，已比对 | 无列表 | [alike](second/lean/Standards/Sec1Second.lean) | 选点、自签名、ECIES 的选项 |
| FIPS 186-5 | 2023 年 2 月 | PDF 文本，已比对 | 电子表格，未读 | [other form](second/lean/Standards/Fips186Second.lean) | 密钥与素数生成中的限制与拒绝 |
| RFC 6979 | 2013 年 8 月 | RFC 文本 | 2026-12 | [alike](second/lean/Standards/Rfc6979Second.lean) | 长度与密钥不同的秘密数据 |
| RFC 7748 | 2016 年 1 月 | RFC 文本 | 2026-12 |  |  |
| RFC 8032 | 2017 年 1 月 | RFC 文本 | 2026-12 | [alike](second/lean/Standards/Rfc8032Second.lean) | 其他参数下的第 3 节；$k$ 未取模时的朴素方程 |
| RFC 8017 | 2016 年 11 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8017Second.lean) |  |
| SP 800-56A Rev. 3 | 2018 年 4 月 | PDF 文本，已比对 | 2026-03 | [other form](second/lean/Standards/Sp80056aSecond.lean) | 关于角色与方案选择的规则 |
| SP 800-56B Rev. 2 | 2019 年 3 月 | PDF 文本，已与该版本的另一文件比对 | 2026-06 | [other form](second/lean/Standards/Sp80056bSecond.lean) | 验证中的多数拒绝；附录 C |
| RFC 3526 | 2003 年 5 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc3526Second.lean) |  |
| RFC 7919 | 2016 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc7919Second.lean) | 协商规则 |
| FIPS 203 | 2024 年 8 月 | PDF 文本，已比对 | 电子表格，未读 |  |  |
| FIPS 204 | 2024 年 8 月 | PDF 文本，已比对 | 2026-07 的电子表格，摘录 | [alike](second/lean/Standards/Fips204Second.lean) | 7.4 之外的中间值；在字节内部结束的消息 |
| FIPS 205 | 2024 年 8 月 | PDF 文本，已比对 | 2026-05 | [alike](second/lean/Standards/Fips205Second.lean) | WOTS+ 与 FORS 之外的中间值；密钥检查中的拒绝 |
| RFC 8391 | 2018 年 5 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8391Second.lean) | $w = 4$；中间值；高度超过 10 的整棵树 |
| RFC 8554 | 2019 年 4 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8554Second.lean) | 高度超过 10 的整棵树 |
| RFC 9858 | 2025 年 10 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9858Second.lean) | 高度超过 10 的整棵树 |
| SP 800-208 | 2020 年 10 月 | PDF 文本，已比对 | 2026-04 | [other form](second/lean/Standards/Sp800208Second.lean) | $n = 24$ 或 SHAKE256 的 XMSS^MT；高度超过 10 的整棵树；外部设备 |
| SP 800-227 | 2025 年 9 月 | PDF 文本，已与该版本的另一文件比对 | 2026-03 | [other form](second/lean/Standards/Sp800227Second.lean) | 其他构造与协议 |
| RFC 9180 | 2022 年 2 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9180Second.lean) |  |
| RFC 9380 | 2023 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9380Second.lean) | 除 BLS12-381 外映射的异常输入 |
| RFC 9496 | 2023 年 12 月 | RFC 文本 | 2026-12 | [alike](second/lean/Standards/Rfc9496Second.lean) |  |
| RFC 9381 | 2023 年 8 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc9381Second.lean) | 七个套件中五个的拒绝与盐；未压缩密钥 |
| RFC 9497 | 2023 年 12 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc9497Second.lean) |  |
| RFC 9578 | 2024 年 6 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc9578Second.lean) | 拒绝 |
| RFC 9474 | 2023 年 10 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc9474Second.lean) |  |
| RFC 9591 | 2024 年 6 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9591Second.lean) |  |
| RFC 9382 | 2023 年 9 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9382Second.lean) | edwards448；表 1 中除一行外各行的笔录与密钥；点之外的拒绝 |
| RFC 9383 | 2023 年 9 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9383Second.lean) | Edwards 曲线；PBKDF 的输入；错误的确认 |
| RFC 9807 | 2025 年 7 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9807Second.lean) | 密钥拉伸；10.13；B.1 |
| RFC 7664 | 2015 年 11 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc7664Second.lean) | 模素数的 hunting and pecking；除一个取值外种子的归约；密钥与确认 |
| RFC 9846 | 2026 年 7 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9846Second.lean) | PSK 与套件所用哈希函数不同的 binder |
| RFC 10024 | 2026 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc10024Second.lean) | 拒绝 |
| RFC 9001 | 2021 年 5 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9001Second.lean) | 使用 AES-CCM 的包 |
| RFC 9420 | 2023 年 7 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9420Second.lean) | 多数拒绝 |
| RFC 9458 | 2024 年 1 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9458Second.lean) | 除 X25519 配 HKDF-SHA256 外的 KEM 与 KDF；ChaCha20-Poly1305 |
| RFC 9605 | 2024 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9605Second.lean) | 5.1 的 ratchet 与 5.2 的 epoch |
| RFC 4648 | 2006 年 10 月 | RFC 文本 | 2026-12 |  |  |
| RFC 7515 | 2015 年 5 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc7515Second.lean) |  |
| RFC 7516 | 2015 年 5 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc7516Second.lean) | 被替换的 CEK；"enc" 不同的接收者；第 9 节 |
| RFC 7518 | 2015 年 5 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc7518Second.lean) |  |
| RFC 8037 | 2017 年 1 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8037Second.lean) |  |
| X.690 | 2021 年 2 月 | 2002 年的 PDF 文本，与 2021 年的比对 | 2021 年勘误，不含其图形 | [other form](second/lean/Standards/X690Second.lean) |  |
| RFC 5480 | 2009 年 3 月 | 网页，已比对 | 2026-12 | [other form](second/lean/Standards/Rfc5480Second.lean) | id-ecDH、id-ecMQV 与 CA 证书的密钥用法 |
| RFC 8410 | 2018 年 8 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc8410Second.lean) | RFC 9295 之前的密钥用法 |
| RFC 9881 | 2025 年 10 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9881Second.lean) |  |
| RFC 9909 | 2025 年 12 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9909Second.lean) | 密钥用法的拒绝 |
| RFC 9935 | 2026 年 3 月 | RFC 文本 | 2026-12 | [other form](second/lean/Standards/Rfc9935Second.lean) |  |

<!-- end -->

<a id="scope"></a>
## 范围

条款表中 *omitted* 类的行给出详细情况。

| 未转写 | 原因 |
|---|---|
| 安全强度的推导、解密失效率、速度 | 它们是估计值。印刷的强度在某项要求用到它们时作为取值出现。 |
| TLS 与 QUIC 的状态机及协商、证书处理 | 它们是关于随时间变化的行为或策略，而非输入的函数。 |
| TDEA、DES、MD2、MD5、RC2、RC5、Dual_EC_DRBG | 它们已撤回或属遗留算法。现行方案可接受的密码或哈希函数在那里作为参数，取值由向量提供。 |
| XTS-AES | SP 800-38E 只指向 IEEE 1619。 |
| SP 800-90B 的统计检验与估计器 | 它们评估噪声源，其结果作为定义的参数。 |
| RFC 5280、5912、5958、7517、SEC 2、FIPS 186-4 与 BER 的大部分 | 只取密钥、签名与标识符所需的类型、取值和编码。 |
| Brainpool 曲线、SP 800-57、SP 800-89、SP 800-106、ANSI X9.31 | 仅在个别选项或表格处被引用。 |
| RFC 中的示例程序 | 转写散文与伪代码。部分程序作为外部实现运行。 |
