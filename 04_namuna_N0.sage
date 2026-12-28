# Topşiriqni bajariş namunasi: N = 0 varianti (3-amaliy iş)
# Talaba öz işida N örniga jurnaldagi tartib raqamini yozadi
from sage.crypto.lfsr import lfsr_sequence
from sage.crypto.lfsr import lfsr_connection_polynomial
from itertools import groupby
F = GF(2)
P.<x> = PolynomialRing(F)
N = 0

def bitga(son, L):                      # son -> L ta bit (kiçigidan)
    return [int(b) for b in ZZ(son).digits(2, padto=L)]
def lfsr(koef, holat, n):               # tez işlaydigan butun sonli LFSR
    J, s = [j for j, k in enumerate(koef) if k], list(holat)
    for i in range(n - len(s)):
        s.append(sum(s[i + j] for j in J) % 2)
    return s

# 1-topşiriq. 8-darajali primitiv köphad va m-ketma-ketlik
prim = [f for f in P.polynomials(of_degree=8) if f.is_primitive()]
f = prim[N % len(prim)]
s = lfsr([int(a) for a in f.list()[:8]], bitga(100 + N, 8), 510)
davr = next(T for T in range(1, 256)
            if all(s[i] == s[i + T] for i in range(255)))
m = s[:255]                             # bitta töliq davr
i0 = next(j for j in range(255) if m[j] != m[j - 1])
seriya = [len(list(g)) for _, g in groupby(m[i0:] + m[:i0])]
C = {sum((-1)^(m[i] ^^ m[(i + tau) % 255]) for i in range(255))
     for tau in range(1, 255)}
print("1) f =", f, "| primitiv köphadlar soni:", len(prim),
      "= phi(255)/8 =", euler_phi(255)/8)
print("   dastlabki 16 bit:", "".join(map(str, s[:16])),
      "| davr:", davr, "| birlar:", sum(m), "| nollar:", 255 - sum(m))
print("   seriyalar:", {u: seriya.count(u) for u in sorted(set(seriya))},
      "| 255*C(tau):", C)

# 2-topşiriq. Noma'lum LFSR ga ma'lum oçiq matn hujumi
son = 2^16 + 1000*N + 1                 # yaşirin registr (16 bit)
while not P(ZZ(son).digits(2)).is_primitive():
    son += 2
xabar = "Assalomu alaykum, %d-talaba!" % N
def bitlar(matn):
    return [int(b) for ch in matn.encode() for b in format(ch, "08b")]
def matnga(bit):
    return bytes(int("".join(map(str, bit[i:i + 8])), 2)
                 for i in range(0, len(bit), 8)).decode()
mb = bitlar(xabar)
kalit_oqimi = lfsr(bitga(son, 17)[:16], bitga(12345 + 777*N, 16),
                   len(mb))
c = [a ^^ b for a, b in zip(mb, kalit_oqimi)]
# hujumçi: faqat c va "Assa" ma'lum
k32 = [F(a ^^ b) for a, b in zip(bitlar("Assa"), c)]
g = lfsr_connection_polynomial(k32)
L = g.degree()
koef = [F(a) for a in reversed(g.list()[1:])]
oqim = lfsr_sequence(koef, k32[:L], len(c))
print("2) L =", L, "| ulaniş köphadi:", g)
print("   xarakteristik köphad töğri:",
      g.reverse() == P(ZZ(son).digits(2)))
print("   tiklangan xabar:",
      matnga([a ^^ int(b) for a, b in zip(c, oqim)]))

# 3-topşiriq. Geffe generatoriga korrelyatsion hujum
K1 = [1, 0, 1, 0, 0]                    # L = 5
K2 = [1, 1, 0, 0, 0, 0, 0]              # L = 7
K3 = [1, 0, 0, 0, 1, 0, 0, 0, 0]        # L = 9
n = 400
def geffe(h1, h2, h3):
    x1 = lfsr(K1, bitga(h1, 5), n)
    x2 = lfsr(K2, bitga(h2, 7), n)
    x3 = lfsr(K3, bitga(h3, 9), n)
    return [(a & b) ^^ ((1 ^^ b) & d) for a, b, d in zip(x1, x2, x3)]
z = geffe(N % 31 + 1, 7*N % 127 + 1, (37*N + 100) % 511 + 1)
def moslik(koef, h, L):
    return sum(1 for a, b in zip(lfsr(koef, bitga(h, L), n), z)
               if a == b) / n
r1 = sorted(((moslik(K1, h, 5), h) for h in range(1, 32)), reverse=True)
r3 = sorted(((moslik(K3, h, 9), h) for h in range(1, 512)), reverse=True)
h1, h3 = r1[0][1], r3[0][1]
h2 = next(h for h in range(1, 128) if geffe(h1, h, h3) == z)
print("3) x1: holat = %d, moslik = %.3f (ikkinçi örinda %.3f)"
      % (h1, r1[0][0], r1[1][0]))
print("   x3: holat = %d, moslik = %.3f (ikkinçi örinda %.3f)"
      % (h3, r3[0][0], r3[1][0]))
print("   x2: holat =", h2, "| urinişlar:", 31 + 511 + 127,
      "| töliq tanlaş:", 31 * 511 * 127)

# 4-topşiriq. RC4 şifri
def rc4(kalit, matn):
    S, j = list(range(256)), 0
    for i in range(256):
        j = (j + S[i] + kalit[i % len(kalit)]) % 256
        S[i], S[j] = S[j], S[i]
    i = j = 0
    chiqish = []
    for belgi in matn:
        i = (i + 1) % 256
        j = (j + S[i]) % 256
        S[i], S[j] = S[j], S[i]
        chiqish.append(belgi ^^ S[(S[i] + S[j]) % 256])
    return bytes(chiqish)
print("4) Wiki/pedia:", rc4(b"Wiki", b"pedia").hex().upper(),
      "| Secret:", rc4(b"Secret", b"Attack at dawn").hex().upper())
kalit = b"Talaba%02d" % N
c = rc4(kalit, b"SAGEMATH")
print("   kalit:", kalit, "| şifrmatn:", c.hex().upper(),
      "| tiklangan:", rc4(kalit, c))
