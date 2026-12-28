# 3-amaliy iş. 2-dastur: noçiziqli generatorlar, RC4
# SageMathCell: butun kodni bitta oynada bajaring (Evaluate)
from sage.crypto.lfsr import lfsr_sequence
from sage.crypto.lfsr import lfsr_connection_polynomial
F = GF(2)
set_random_seed(2026)

def lfsr(koef, holat, n):               # butun sonli çiqiş
    k, h = [F(a) for a in koef], [F(a) for a in holat]
    return [int(b) for b in lfsr_sequence(k, h, n)]

# 1. Geffe generatori: z = x1*x2 + (1 + x2)*x3
n = 2000
x1 = lfsr([1, 0, 1, 0, 0], [1, 0, 1, 1, 0], n)             # L = 5
x2 = lfsr([1, 1, 0, 0, 0, 0, 0], [0, 1, 1, 0, 1, 0, 1], n) # L = 7
x3 = lfsr([1, 0, 0, 0, 1, 0, 0, 0, 0], [1] * 9, n)        # L = 9
z = [(a & b) ^^ ((1 ^^ b) & c) for a, b, c in zip(x1, x2, x3)]
for nom, x in [("x1", x1), ("x2", x2), ("x3", x3)]:
    mos = sum(1 for a, b in zip(x, z) if a == b) / n
    print("P(z = %s) = %.3f" % (nom, mos))
Lz = lfsr_connection_polynomial([F(b) for b in z[:300]]).degree()
print("Geffe çiziqli murakkabligi:", Lz,
      "| nazariy: 5*7 + 7*9 + 9 =", 5*7 + 7*9 + 9)

# 2. Blum-Blum-Shub generatori: x(i+1) = x(i)^2 mod n
def bbs(p, q, x0, k):
    assert p % 4 == 3 and q % 4 == 3
    nn, x, chiqish = p * q, x0, []
    for _ in range(k):
        x = x^2 % nn
        chiqish.append(x % 2)           # eng kiçik bit
    return chiqish
p, q = 499, 547                         # p, q = 3 (mod 4)
print("BBS:", "".join(map(str, bbs(p, q, 159201, 32))))

# 3. RC4: kalit jadvali (KSA) va psevdotasodifiy generator (PRGA)
def rc4(kalit, uzunlik):
    S, j = list(range(256)), 0
    for i in range(256):
        j = (j + S[i] + kalit[i % len(kalit)]) % 256
        S[i], S[j] = S[j], S[i]
    i = j = 0
    oqim = []
    for _ in range(uzunlik):
        i = (i + 1) % 256
        j = (j + S[i]) % 256
        S[i], S[j] = S[j], S[i]
        oqim.append(S[(S[i] + S[j]) % 256])
    return oqim
m = b"Plaintext"
k = rc4(list(b"Key"), len(m))
c = bytes(a ^^ b for a, b in zip(m, k))
print("RC4('Key', 'Plaintext') =", c.hex().upper())

# 4. Kalit oqimini qayta işlatiş xavfi: c1 + c2 = m1 + m2
m1, m2 = b"HUJUM SOAT 0900", b"KUTIB TURINGLAR"
k = rc4(list(b"MaxfiyKalit"), len(m1))
c1 = bytes(a ^^ b for a, b in zip(m1, k))
c2 = bytes(a ^^ b for a, b in zip(m2, k))
d = bytes(a ^^ b for a, b in zip(c1, c2))
m12 = bytes(a ^^ b for a, b in zip(m1, m2))
print("c1 + c2 == m1 + m2:", d == m12)
m2_tik = bytes(a ^^ b for a, b in zip(d, m1))
print("m1 ma'lum bölsa, m2 =", m2_tik)

# 5. ChaCha20 çorak raund funksiyasi (RFC 8439, 2.1.1-misol)
M32 = 2^32 - 1
def rotl(v, r):
    return ((v << r) | (v >> (32 - r))) & M32
def chorak_raund(a, b, c, d):
    a = (a + b) & M32; d = rotl(d ^^ a, 16)
    c = (c + d) & M32; b = rotl(b ^^ c, 12)
    a = (a + b) & M32; d = rotl(d ^^ a, 8)
    c = (c + d) & M32; b = rotl(b ^^ c, 7)
    return a, b, c, d
r = chorak_raund(0x11111111, 0x01020304, 0x9b8d6f43, 0x01234567)
print("QR =", [hex(v) for v in r])
