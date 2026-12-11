# Genişletilmiş öngörü denetimi

Bu belge mevcut 25 aşamalı planı değiştirmez; AUDIT-10/11 kapsamını genişletir ve AUDIT-26 ekler. Gereksinimlerdir, tamamlanmış özellikler değildir.

## AUDIT-10/11
- En az 88 gerçek asteroit: astrolojik kullanım kaynağı, doğrulanmış numara ve isim, sınıf, glif kaynağı ve efemeris kapsamı. Centaurlar, cüce gezegenler, hipotetik Hamburg faktörleri ve matematiksel noktalar bu minimuma sayılmaz.
- Katalog genişletilebilir; kullanıcı seçimi ve grupları, özel orb, standart glif yoksa kısa ad/numara. Kimlikler isimle değil katalog anahtarıyla ayrılır (763 Cupido / Hamburg Cupido; 1181 Lilith / Ay apojesi).
- 360/180/90/45/22.5 kadranları, midpoint ağaçları, gezegen denklemleri, natal/solar arc/transit üçlü kadranı, kesin temas ve dinamik raporlar.
- Eksik efemeris açık hata; dosya varlığı tek başına tarih kapsamı kanıtı değildir. Sidereal/tropical tutarlılığı ve Android offline testleri gerekir.
- Büyük seçimlerde hesaplama maliyeti, iptal, filtreleme, glif çakışmaları ve sonuç sınırları test edilir; sessiz sonuç kaybı olmaz.

## AUDIT-26 — Birleşik öngörü ve tarihsel döngüler
Gahl Eden Sasson yaklaşımından esinlenen bağımsız araştırma modülü; kendisine ait özel formül doğrulanmış değildir.
- Mevcut natal, transit, progresyon, solar arc, Uranyen ve kozmik olay motorlarını yeniden kullan.
- Kullanıcı tarih aralığı, gezegenler, açı ve orb seçer; tarihsel konfigürasyon taraması, kesinleşme, giriş/çıkış, retro tekrarları. 100/500/1000 yıllık aralıklar yalnızca efemeris kapsamı ve performans izin verirse.
- Kişisel ve mundane araştırma ayrı; olay veri setinde kaynak, tarih belirsizliği ve önceden tanımlanmış eşleştirme kuralları.
- Birleşik zaman çizelgesinde her temasın tekniği, UTC tarihi, orb, motoru ve ayarları görünür; temas yoğunluğu olay olasılığı değildir.
- Geçmiş testlerinde isabetler, yanlış alarmlar, kaçırılan olaylar ve kontrol dönemleri raporlanır. Astrolojik öngörülerin bilimsel geçerliliği varsayılmaz.
- Numeroloji, Kabala ve Çin astrolojisi kaynakları ayrı araştırılır; belgelenmemiş kurallar Sasson'a atfedilmez.
- Kabul: sentetik sınır testleri, native referanslar, tarih kapsamı hataları, tekrar üretilebilir rapor, cihaz/offline performansı. Kaynak ve lisans kontrolü.

## Durum
2026-12-11: CI #275 başarılı (1181 Lilith katalog kaydı). 88 kaynaklı asteroit listesi, entegrasyon ve AUDIT-26 henüz tamamlanmadı.
