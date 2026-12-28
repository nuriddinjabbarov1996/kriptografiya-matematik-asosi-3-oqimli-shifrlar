# Individual topşiriqlar uçun şablon (3-amaliy iş)
# N - talabaning guruh jurnalidagi tartib raqami (özingiznikini yozing)
# Kodni SageMathCell yoki CoCalc web muhitida bajaring
# TODO qismlarini töldiring; töldirilgan namuna: 04_namuna_N0.sage
from sage.crypto.lfsr import lfsr_sequence
from sage.crypto.lfsr import lfsr_connection_polynomial
F = GF(2)
P.<x> = PolynomialRing(F)

N = 1

def bitga(son, L):                      # son -> L ta bit (kiçigidan)
    return [int(b) for b in ZZ(son).digits(2, padto=L)]

# ---------------------------------------------------------------
# 1-topşiriq. 8-darajali primitiv köphad va m-ketma-ketlik
# ---------------------------------------------------------------
prim = [f for f in P.polynomials(of_degree=8) if f.is_primitive()]
f = prim[N % len(prim)]
holat = bitga(100 + N, 8)
print("1) primitiv köphadlar soni:", len(prim), "| f =", f)
print("   boşlanğiç holat:", holat)
# TODO: f böyiça LFSR ketma-ketligini hosil qiling (510 bit).
# TODO: davr 255 ekanini, birlar va nollar sonini, seriyalarni va
#       avtokorrelyatsiyani tekşiring.

# ---------------------------------------------------------------
# 2-topşiriq. Noma'lum LFSR ga ma'lum oçiq matn hujumi
# ---------------------------------------------------------------
son = 2^16 + 1000*N + 1                 # yaşirin registr (16 bit)
while not P(ZZ(son).digits(2)).is_primitive():
    son += 2
koef = [F(b) for b in bitga(son, 17)[:16]]
h0 = [F(b) for b in bitga(12345 + 777*N, 16)]
xabar = "Assalomu alaykum, %d-talaba!" % N
mb = [int(b) for ch in xabar.encode() for b in format(ch, "08b")]
kalit_oqimi = lfsr_sequence(koef, h0, len(mb))
c = [a ^^ int(b) for a, b in zip(mb, kalit_oqimi)]
print("2) şifrmatn (%d bit):" % len(c))
for i in range(0, len(c), 72):
    print("  ", "".join(map(str, c[i:i + 72])))
# TODO: faqat c va xabarning dastlabki 4 belgisi ("Assa") ma'lum deb
#       hisoblab, lfsr_connection_polynomial() yordamida registrni
#       tiklang va butun xabarni deşifrlang.

# ---------------------------------------------------------------
# 3-topşiriq. Geffe generatoriga korrelyatsion hujum
# ---------------------------------------------------------------
def lfsr(koef, holat, n):               # tez işlaydigan butun sonli LFSR
    J, s = [j for j, k in enumerate(koef) if k], list(holat)
    for i in range(n - len(s)):
        s.append(sum(s[i + j] for j in J) % 2)
    return s
K1 = [1, 0, 1, 0, 0]                    # L = 5
K2 = [1, 1, 0, 0, 0, 0, 0]              # L = 7
K3 = [1, 0, 0, 0, 1, 0, 0, 0, 0]        # L = 9
n = 400
x1 = lfsr(K1, bitga(N % 31 + 1, 5), n)
x2 = lfsr(K2, bitga(7*N % 127 + 1, 7), n)
x3 = lfsr(K3, bitga((37*N + 100) % 511 + 1, 9), n)
z = [(a & b) ^^ ((1 ^^ b) & d) for a, b, d in zip(x1, x2, x3)]
print("3) z ning dastlabki 40 biti:", "".join(map(str, z[:40])))
# TODO: faqat z, K1, K2, K3 ma'lum deb hisoblab, x1 ning 31 ta
#       holatini tekşiring va mosligi 0.75 ga yaqinini toping.
# TODO: hujumni x3 (511 ta holat) uçun takrorlang, söng x2 ni
#       toping va urinişlar sonini töliq tanlaş bilan soliştiring.

# ---------------------------------------------------------------
# 4-topşiriq. RC4 şifri
# ---------------------------------------------------------------
kalit = b"Talaba%02d" % N
print("4) kalit:", kalit)
# TODO: rc4() funksiyasini 02-dasturdan köçiring va uni
#       RC4("Wiki", "pedia") = 1021BF0420 hamda
#       RC4("Secret", "Attack at dawn") = 45A01F645FC35B383552544B9BF5
#       test vektorlari bilan tekşiring.
# TODO: "SAGEMATH" sözini kalit bilan şifrlang va deşifrlang.
