# AUDIT-20–22 geliştirme notları

Başlangıç noktası 88222a4. Bu çalışma AUDIT-CORE kabulü sağlamaz. CORE ve 23–25 ayrıca doğrulanmalıdır.

## 20 • Grafikler ve raporlar

Grafik ve katalog kadranları 11,25/22,5/30/45/60/90/180/360 dereceyi kullanır. Midpoint çizgisi bir önceki örneğe en yakın eksen ucunu izler. Bu görsel tercih orijinal boylamları veya resim hesaplarını değiştirmez. Tam kadran büyüklüğünde veya daha büyük örnek adımları birleştirilmez. Altı saatlik örnekleme aradaki dönüşleri garanti etmez.

Time Maps aynı etiketin iki yönüne ait orb bölgelerinin birleşimini izler. İç kenarlar giriş veya çıkış sayılmaz. Başlangıç üyeliği korunur. Tam karşıtlıkta kayan nokta farkından kaynaklanan ikinci hedef engellenir. Kesin temas olarak listelenen kökler üç saatlik taramada bulunan, bir saniyeye kadar daraltılan geçişlerdir. Örnekler arasındaki kısa ve teğet olaylar kaçabilir.

Natal, öngörüm, Hamburg, ilişki, transit ve Time Maps panellerindeki raporları açıp cihazda saklayabilir veya TXT ve JSON olarak aktarabilirsiniz. JSON sürüm ve metin taşır. Arşiv tüm profilleri kapsar ve profil silinince otomatik silinmez. Dışa aktarılan dosyalar şifrelenmemiştir.

## 21 • Profil yaşam döngüsü

Eski profiles listesi ilk okumada bellekte dönüştürülür. İlk başarılı yazıda profiles.v2 tek JSON kaydında aktif kimliği ve profilleri saklar. Eski anahtar değişmez. Ayarlar profil yazmaz. Bozuk depo yazmaya kapanır. Eski sürüme dönmeden önce JSON yedeği alın. Eski sürüm yalnızca önceki anahtarı okur, v2 düzenlemelerini görmez.

Yedekten ekleme önce bütün kayıtları doğrular. Aynı kimlik ve içeriğe sahip kayıt tekrar eklenmez. Çelişkide dosya reddedilir. Yedek profil alanlarını ve profil notunu içerir. Katalog notları, uygulama ayarları ve rapor arşivi ayrı kalır. Tarihsel saat geçişlerinde mevcut aday çözümleyici kullanılır. Açık manuel UTC farkı önceliklidir.

## 22 • Gezinme

Ana sayfada 14 bölüm vardır. Rektifikasyon, Horary ve Electional, Astrokartografi ve Medikal Astroloji geliştirme bekler. Gökyüzü Olayları mevcut katalog üzerinden çalışır. Bir profil hesaplandıktan sonra Haritalar üzerinden katmanlı çalışma ekranına geçilir. Öngörüm ve Uranyen bölümleri de aynı ekranı açar. Modül değişiminde kaydedilmemiş tarama ekranları yeniden oluşturulur.

Native hesaplar mevcut EngineSettings ve Swiss kilidi üzerinden devam eder. Natal ve dönüş istekleri ayrı isolate üzerinde çalışır. İstek sürümü eski yanıtları geçersiz kılar. Fiziksel cihazda dokunma, büyük yazı, dosya seçici, yeniden başlatma ve uzun tarama performansı ayrıca kontrol edilmelidir. Solar Fire bağımsız karşılaştırması bekliyor.
