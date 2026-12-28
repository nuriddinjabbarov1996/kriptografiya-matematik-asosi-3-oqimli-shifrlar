# 3-amaliy iş. 5-dastur: RC4 ikkinçi baytining siljişi
# SageMathCell: butun kodni bitta oynada bajaring (Evaluate)
import os, time
kalitlar = 100000                       # tasodifiy 16 baytli kalitlar

def rc4_2bayt(kalit):                   # dastlabki ikki çiqiş bayti
    S, j = list(range(256r)), 0r
    for i in range(256r):
        j = (j + S[i] + kalit[i & 15r]) & 255r
        S[i], S[j] = S[j], S[i]
    i = j = 0r
    r = []
    for i in (1r, 2r):
        j = (j + S[i]) & 255r
        S[i], S[j] = S[j], S[i]
        r.append(S[(S[i] + S[j]) & 255r])
    return r

t0 = time.time()
son1, son2 = [0]*256, [0]*256
for _ in range(kalitlar):
    b1, b2 = rc4_2bayt(os.urandom(16))
    son1[b1] += 1
    son2[b2] += 1
print("Kalitlar soni:", kalitlar, "| vaqt: %.1f s" % (time.time() - t0))
print("Kutilgan soni: 1/256 -> %.1f, 1/128 -> %.1f"
      % (kalitlar/256, kalitlar/128))
print("Z1 = 0:", son1[0], "marta | çastota = 1/%.0f"
      % (kalitlar/max(son1[0], 1)))
print("Z2 = 0:", son2[0], "marta | çastota = 1/%.0f"
      % (kalitlar/max(son2[0], 1)))
boshqa = son2[1:]
print("Z2 ning boşqa qiymatlari: örtaça %.1f, eng köpi %d"
      % (sum(boshqa)/255, max(boshqa)))

ustun = bar_chart(son2[:64], width=0.8, color="steelblue")
daraja = line([(0, kalitlar/256), (64, kalitlar/256)],
              color="red", linestyle="--")
show(ustun + daraja, figsize=[6, 3], ymin=0, frame=True,
     axes_labels=["Z2 qiymati (0...63)", "uçraş soni"],
     axes_labels_size=1)
