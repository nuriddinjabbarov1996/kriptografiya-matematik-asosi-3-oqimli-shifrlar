# 3-amaliy iş. 1-dastur: LFSR va çiziqli murakkablik
# SageMathCell: butun kodni bitta oynada bajaring (Evaluate)
from sage.crypto.lfsr import lfsr_sequence
from sage.crypto.lfsr import lfsr_connection_polynomial
from itertools import groupby
F = GF(2)
P.<x> = PolynomialRing(F)

# 1. LFSR: s(n+4) = s(n) + s(n+1), boşlanğiç holat 1000
koef = [F(1), F(1), F(0), F(0)]         # qayta aloqa koeff.
holat = [F(1), F(0), F(0), F(0)]
s = lfsr_sequence(koef, holat, 30)
print("LFSR çiqişi:", "".join(str(b) for b in s))

# 2. Ketma-ketlik davri va köphad turi
def davr(seq):
    for T in range(1, len(seq) // 2 + 1):
        if all(seq[i] == seq[i + T] for i in range(len(seq) - T)):
            return T
for f in [x^4 + x + 1, x^4 + x^3 + x^2 + x + 1, x^4 + x^2 + 1]:
    c = [F(k) for k in f.list()[:4]]    # f(x) koeffitsiyentlari
    t = lfsr_sequence(c, holat, 60)
    print(f, "| keltirilmaydi:", f.is_irreducible(),
          "| primitiv:", f.is_primitive(), "| davr:", davr(t))

# 3. Golomb postulatlari: muvozanat, seriyalar, avtokorrelyatsiya
m = s[:15]                              # bitta töliq davr
print("Birlar:", m.count(1), "| nollar:", m.count(0))
i = next(j for j in range(15) if m[j] != m[j - 1])
r = m[i:] + m[:i]                   # seriya boşidan aylantiriş
seriya = [len(list(g)) for _, g in groupby(r)]
print("Seriyalar uzunliklari:", sorted(seriya))
def avtokor(seq, tau):
    N = len(seq)
    return sum((-1)^(int(seq[i]) ^^ int(seq[(i + tau) % N]))
               for i in range(N)) / N
print("C(tau), tau = 0..4:", [avtokor(m, t) for t in range(5)])

# 4. Berlekamp-Massey: 2L bitdan LFSR ni tiklaş
C = lfsr_connection_polynomial(s[:8])
print("Tiklangan ulaniş köphadi:", C, "| L =", C.degree())

# 5. Oqimli şifrlaş: c = m XOR k
def bitlar(matn):
    return [int(b) for ch in matn.encode()
            for b in format(ch, "08b")]
def matnga(bit):
    return bytes(int("".join(map(str, bit[i:i + 8])), 2)
                 for i in range(0, len(bit), 8)).decode()
xabar = "SAGE"
k = [int(b) for b in lfsr_sequence(koef, holat, 8 * len(xabar))]
c = [a ^^ b for a, b in zip(bitlar(xabar), k)]
print("Şifrmatn:", "".join(map(str, c)))
print("Deşifrlangan:", matnga([a ^^ b for a, b in zip(c, k)]))

# 6. Ma'lum oçiq matn hujumi: 1 bayt matn -> butun kalit oqimi
k8 = [a ^^ b for a, b in zip(bitlar("S"), c[:8])]
C2 = lfsr_connection_polynomial([F(b) for b in k8])
L = C2.degree()
koef2 = [F(a) for a in reversed(C2.list()[1:])]
k_tik = lfsr_sequence(koef2, [F(b) for b in k8[:L]], len(c))
print("Hujumçi tiklagan xabar:",
      matnga([a ^^ int(b) for a, b in zip(c, k_tik)]))
