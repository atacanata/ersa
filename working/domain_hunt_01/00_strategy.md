# İsim Üretim Stratejisi — Saniyeler.com Domain Araştırması

## Tarih: 2026-03-19
## Görev: Domain / Marka Adı Araştırması (domain_hunt_01)

---

## 1. Proje Bağlamı

Saniyeler.com bir "ürün karar motoru"dur. Saf fiyat karşılaştırma sitesi değildir.
Kullanıcıya "bu bütçede ve bu ihtiyaç için en mantıklı ürünü" daha hızlı buldurmayı amaçlar.

## 2. Marka Eksenleri

İsim üretiminde şu anlam eksenlerine göre çalışılacaktır:

| Eksen | Açıklama |
|-------|----------|
| **Hız** | Kullanıcı saniyeler içinde sonuca ulaşır |
| **Doğru seçim** | "En mantıklı" ürünü bulmak |
| **Güven** | Objektif, güvenilir öneri hissi |
| **Akıllı yönlendirme** | Algoritma destekli akıllı eşleşme |
| **Sade teknoloji hissi** | Temiz, modern, teknik ama anlaşılır |
| **Karar kolaylaştırma** | Karmaşıklığı sadeleştirme |

## 3. Kelime Aileleri

### 3.1 Türkçe kökler
- Hız ailesi: hemen, anında, çabuk, hızlı, şimdi, saniye, an
- Seçim ailesi: seç, al, bul, karar, tercih, eşle, uygun
- Güven ailesi: güven, doğru, net, kesin, sağlam, tam
- Akıl ailesi: akıllı, zeki, bilge, mantık, keskin
- Keşif ailesi: keşfet, bul, ara, tara, gör, izle
- Sadelik ailesi: kolay, basit, net, açık, sade, düz
- Teknoloji ailesi: motor, sistem, çekirdek, sinyal, puls

### 3.2 İngilizce / uluslararası kökler
- Hız: swift, snap, flash, quick, rapid, instant, bolt
- Seçim: pick, select, match, fit, opt, choose
- Güven: trust, sure, solid, true, prime
- Akıl: smart, wise, logic, mind, brain
- Keşif: find, seek, spot, scout, scan, trace
- Sadelik: clear, pure, lean, crisp, zen
- Teknoloji: tech, data, algo, pixel, core, sync, pulse

### 3.3 Yapay / uydurulan kökler (brandable)
- -ify, -ly, -io, -go, -ra, -zo, -ix, -lo, -vo, -ya, -ta
- Sesli harf + ünsüz kombinasyonları: ivo, ara, eko, ulo

## 4. Eleme Kriterleri

Şu özelliklere sahip isimler elenecektir:

| Kriter | Açıklama |
|--------|----------|
| Çok uzun | 12+ karakter → ele |
| Telaffuz zorluğu | Türkçe konuşurken takılan isim → ele |
| Yazım karışıklığı | "ı" vs "i", "ş" vs "s" sorunları → dikkat |
| Düşük güven hissi | Çocukça, spam hissi → ele |
| Aşırı jenerik | "ürünbul", "fiyatara" gibi → ele |
| Zayıf türev | Mevcut adayların basit varyasyonları → ele |
| İndirim çağrışımı | Yalnızca ucuzluk / kampanya hissi → ele |
| Tireli / sayılı | Tire veya rakam içeren → ele |
| Fazla açıklayıcı | Marka gibi durmuyor, slogan gibi → ele |

## 5. Puanlama Sistemi (10 üzerinden)

### 5.1 Temel puanlar
| Kriter | Açıklama | Ağırlık |
|--------|----------|---------|
| **pronunciation_score** | Türkçe konuşurken doğal ve kolay mı? | %15 |
| **clarity_score** | İlk duyuşta ne yaptığı az çok anlaşılıyor mu? | %15 |
| **brandability_score** | Marka gibi duruyor mu, logo/slogan ile taşınabilir mi? | %20 |

### 5.2 Marka puanları (06_brand_scoring.csv için)
| Kriter | Açıklama | Ağırlık |
|--------|----------|---------|
| **brand_strength_score** | İsim güçlü marka gibi duruyor mu? | %20 |
| **memorability_score** | Akılda kalıyor mu? | %15 |
| **clarity_score** | Ne yaptığına dair yön veriyor mu? | %15 |
| **trust_score** | Güven hissi veriyor mu? | %15 |
| **growth_potential_score** | Tek kategoriye sıkışmadan büyüyebilir mi? | %15 |
| **overall_score** | Tüm puanların ağırlıklı ortalaması | %20 |

### 5.3 Overall hesaplama
```
overall = (brand_strength × 0.20) + (memorability × 0.15) + (clarity × 0.15) + (trust × 0.15) + (growth_potential × 0.15) + (pronunciation_bonus × 0.10) + (shortness_bonus × 0.10)
```

Burada:
- pronunciation_bonus: 8 harf altı ve kolay telaffuz → +1-2 bonus
- shortness_bonus: ≤6 harf → 10, 7-8 → 8, 9-10 → 6, 11+ → 4

## 6. Kapsam

### 6.1 Kapsam dahili
- Marka uygunluğu değerlendirmesi
- `.com` domain müsaitlik kontrolü (imkân dahilinde)
- Kısa liste ve nihai öneri
- Mevcut adaylarla karşılaştırma

### 6.2 Kapsam dışı
- Kesin hukuki marka tescil incelemesi (sadece risk notu düşülecek)
- Logo tasarımı
- Uygulama geliştirme
- Sosyal medya kullanıcı adı kontrolü
- Ülkeye özel TLD araştırması (.com.tr vb.)

## 7. Çıktı Dosyaları

```
working/domain_hunt_01/
├── 00_strategy.md              ← bu dosya
├── 01_keyword_pools.md         ← kelime havuzu
├── 02_raw_candidates.csv       ← ham adaylar (400-1200)
├── 03_filtered_candidates.csv  ← filtrelenmiş adaylar
├── 04_domains_to_check.csv     ← kontrol edilecek domainler
├── 05_domain_check_results.csv ← müsaitlik sonuçları
├── 06_brand_scoring.csv        ← marka puanlaması
├── 07_domain_shortlist.md      ← en iyi 20
├── 08_final_recommendation.md  ← nihai öneri
└── 09_compare_with_existing.md ← mevcut adaylarla karşılaştırma
```
