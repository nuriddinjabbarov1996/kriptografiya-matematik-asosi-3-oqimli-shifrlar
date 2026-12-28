# 3-amaliy iş: SageMath kutubxonasidan foydalanib oqimli şifrlarni amalga oşiriş

**Fan:** Kriptografiyaning matematik asosi
**Muhit:** SageMath 10.10, brauzerda: SageMathCell yoki CoCalc. Kompyuterga heç narsa örnatilmaydi.

## Töplam tarkibi

| Fayl | Vazifasi |
|---|---|
| `sagecell_havolalar.html` | Dasturlarni SageMathCell'da bir bosişda oçadigan havolalar |
| `01_lfsr_chiziqli_murakkablik.sage` | LFSR, davr, Golomb postulatlari, Berlekamp–Massey algoritmi, ma’lum oçiq matn hujumi (6 bölim) |
| `02_nochiziqli_generatorlar_rc4.sage` | Geffe va Blum–Blum–Shub generatorlari, RC4, kalit oqimini qayta işlatiş, ChaCha20 çorak raundi (5 bölim) |
| `03_topshiriqlar_shablon.sage` | Individual topşiriqlar uçun şablon (TODO qismlarini talaba töldiradi) |
| `04_namuna_N0.sage` | Individual topşiriqning N = 0 uçun töliq bajarilgan namunasi |
| `05_rc4_siljishi.sage` | RC4 ikkinçi çiqiş baytining taqsimotini 100000 ta kalitda ölçaydi, grafik çizadi |
| `amaliy_mashgulot_3.ipynb` | 01 va 02 dasturlarining Jupyter bloknoti körinişi (CoCalc uçun) |

## Brauzerda işlatiş

1. Uşbu sahifada **Code → Download ZIP** bandi tanlanadi, yuklab olingan arxiv oçiladi.
2. Papkadagi `sagecell_havolalar.html` fayli ikki marta bosib, brauzerda oçiladi (internet kerak).
3. Kerakli dastur tugmasi bosiladi: SageMathCell yangi oynada oçilib, dasturni özi bajaradi.
4. Şablonda `N = 1` örniga öz variantingiz yoziladi va **Evaluate** tugmasi bosiladi.
5. Natija havolasi **Share → Permalink** orqali olinadi.

SageMathCell'da har bir **Evaluate** yangi seansda bajariladi, şuning uçun dastur bölaklarga bölinmaydi, bitta oynada töliq bajariladi.

## Asosiy natijalar

- Davrlar: x^4 + x + 1 -> 15, x^4 + x^3 + x^2 + x + 1 -> 5, x^4 + x^2 + 1 -> 6
- Berlekamp–Massey 8 bitdan L = 4 registrni tiklaydi, bitta ma’lum harf butun xabarni oçadi: `SAGE`
- Geffe: P(z = x1) = 0.755, P(z = x3) = 0.767, çiziqli murakkablik 107
- RC4("Key", "Plaintext") = BBF316E8D940AF0AD3
- ChaCha20 çorak raundi RFC 8439 qiymatlariga mos: ea2a92f4, cb1cf8ce, 4581472e, 5881c4bb

05-dasturda kalitlar `os.urandom()` bilan olinadi, şuning uçun natijasi har bajarilişda biroz özgaradi.

## Xavfsizlik

Web muhitga haqiqiy parollar, maxfiy kalitlar va şaxsiy ma’lumotlar kiritilmaydi. LFSR, Geffe va RC4 bardoşli emas, ular faqat örganiş va tahlil uçun berilgan.
