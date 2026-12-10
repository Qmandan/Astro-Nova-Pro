# Astro Nova Pro — 0.1 geliştirici başlangıcı
Flutter kaynak taslağı; APK/IPA değildir. Flutter SDK ve mobil derleyiciler bu ortamda yoktur; Dart kodu derlenmemiştir.

## Kurulum
Flutter SDK kurun. Bu dizinde `flutter create --platforms=android,ios .` ve `flutter pub get` çalıştırın. Swiss Ephemeris C kaynaklarını resmi dağıtımdan edinin; Android NDK ile her hedef ABI için libswe.so derleyip android/app/src/main/jniLibs/<abi>/ altına koyun. iOS için C kaynaklarını Runner hedefinde derleyip swe_calc_ut ve swe_houses sembollerinin korunmasını sağlayın. iOS derlemesi macOS/Xcode gerektirir. Swiss Ephemeris AGPL veya ticari lisans koşullarını dağıtımdan önce değerlendirin. Native kütüphane bu pakette yoktur. `flutter run` ile cihazda deneyin.

## Mevcut taslak
Natal hesaplama FFI bağlantısı, tropikal zodyak, Moshier efemerisi (Swiss Ephemeris motoru içindeki dosyasız yöntem), 10 gezegen ve gerçek kuzey düğümü, dört ev sistemi, ASC/MC, temel açı listesi, basit çark, tek yerel profil/not, varsayılan kapalı AI tercihi. UTC farkı elle girilir; tarihsel saat dilimi çözümlemesi henüz yoktur. Çark etiketleri çakışabilir. AI bağlantısı yoktur. Native kütüphane eksikse hesaplama hata gösterir, sahte veri üretmez.

## Sonraki modüller (henüz uygulanmadı)
Çoklu profil, şehir veritabanı ve tarihsel saat dilimleri, transit, progres, solar arc, solar/lunar return, sinastri, kompozit, Davison, drakonik, horary, elektif, rektifikasyon, takvim, gezegen saatleri, tutulmalar, sabit yıldızlar, asteroidler, astrokartografi, Arap noktaları, harmonikler, midpoint, asaletler, dispozitörler, açı matrisi ve kesinleşme zamanı, özelleştirilebilir orb, çift/üçlü harita, PDF, yedekleme, isteğe bağlı AI sağlayıcısı. Tüm modüller için referans karşılaştırması ve cihaz testleri gerekir.

## V0.2
IANA timezone verisi, altı örnek şehir, manuel UTC geçersiz/çift saat çözümü, çoklu profil, ev konumu, saniyeli derece, ayarlanabilir açı orbları, anlık yaklaşan/uzaklaşan sınıflaması ve yakınlaştırılabilir harita. Orb ayarları oturumluk. Şehir listesi örnek niteliğinde; küresel atlas yok. Hesaplama motoru mevcut Moshier bayrağını kullanır; Swiss Ephemeris dosya tabanlı mod henüz yok. Harita sembolleri yakın kavuşumlarda çakışabilir. AI yalnızca ayar. Flutter testleri eklendi ancak SDK olmadığı için çalıştırılmadı. Platform klasörleri ve native kütüphane entegrasyonu gereklidir. Önceki tek profil otomatik taşınmaz.

## V0.3
Klasik yöneticilik, yücelim, zarar ve düşüş; dispozitör zincirleri; on gezegen üzerinden element/nitelik dağılımı; açı matrisi; T-kare, büyük üçgen, büyük kare, Yod ve uçurtma; UTC transit/natal açı karşılaştırması eklendi. Transit evleri doğum konumunda hesaplanır; natal gezegenler transit açı fazında sabit kabul edilir. Klasik yöneticilik kullanılır; tam puanlı asalet sistemi değildir. Flutter/Dart ortamı bulunmadığından derleme ve testler çalıştırılmadı. Önceki efemeris ve şehir verisi sınırlamaları devam eder.

## V0.4
Adds secondary progression (one day per tropical year, progressed-time houses), direct solar arc (same arc applied to natal planets and cusps), and next solar/lunar return after an explicit UTC start. Return location is natal location. Return search brackets direct longitude crossings and bisects to 100 ms time interval; actual astronomical accuracy depends on ephemeris. Results are tabular with natal cross-aspects. No predictive phase is displayed because directed speed conventions differ. Native Swiss library and Flutter build remain prerequisites; no device test performed. Additional points, asteroid files, dual wheels and city expansion are deferred.

## V0.5
Sinastri (çapraz açı listesi), kısa yay kompoziti, Davison (küresel coğrafi orta nokta), gerçek düğüm temelli drakonik ve 1–360 harmonik gezegen listeleri eklendi. Kompozit evleri bağımsız kısa yay ortalamalarıdır; karşıt noktalar hata verir. Kompozit ev geometrisi doğrulanmamıştır. Harmonik evler hesaplanmaz. İkinci kişi UTC ve koordinatları elle girilir. Çoklu çark henüz yoktur. Test dosyaları yazıldı ancak Flutter/Dart SDK yok, çalıştırılmadı. Solar Fire 9/X işlev eşdeğerliği hedefi için SCOPE.md dosyasına bakın.

## V0.6
Ek noktalar paneli: Güney Ay Düğümü, gündüz/gece Şans ve Ruh noktaları; Swiss Ephemeris dosya modu ile ortalama düğüm, iki Lilith, Chiron, Pholus, Ceres, Pallas, Juno, Vesta ve 10 sabit yıldız. Ek cisimler için yerel efemeris klasörü ve yıldız kataloğu (sefstars.txt) gerekir; dosyalar pakete dahil değildir. Moshier'e sessiz geri dönüş kabul edilmez. Ana natal motoru değişmedi. Gündüz/gece önerisi ev numarasına dayanır ve elle değiştirilebilir; özellikle Whole Sign için ufuk kontrolü kullanıcıya aittir. Test kaynakları eklendi, Flutter/Dart SDK mevcut olmadığından çalıştırılmadı. Mobil dosya seçici ve yerel kütüphane paketleme henüz yok.

## V0.7
Dinamik rapor paneli: UTC tarih aralığı (en fazla 366 gün), transit gezegen filtresi, natal açı kesinleşmeleri, orb giriş/çıkışları, burç ve natal ev sınırları, retro/direkt geçişler. Hesaplama ayrı isolate içinde yürütülür. Üç saatlik örnekleme ve bir saniyelik kök arama toleransı kullanılır; bu astronomik doğruluk garantisi değildir. Teğet olaylar, aynı örnekleme aralığındaki çift geçişler ve başlangıç anındaki olaylar kaçabilir. Natal evler sabittir. Test kaynağı eklendi ancak Flutter/Dart SDK bulunmadığından çalıştırılmadı. Önceki yerel Swiss Ephemeris kütüphanesi gereksinimleri geçerlidir.

## V0.8
Grafik efemeris ve temel Time Maps paneli eklendi. 30/45/60/90/180/360 derece kadran, gezegen filtresi, natal referans çizgileri, yakınlaştırma, 6 saatlik örnekleme ve 366 gün sınırı. Kadran sınırında çizgiler bölünür. Time Maps V0.7 olay taramasından gözlenen orb giriş/çıkışlarını eşler; tüm aralık boyunca aktif kalan etkiler ve kaçırılan teğet olaylar görünmeyebilir. UTC kullanılır. Grafik interpolasyonu yaklaşık, kesin olay listesi ayrı taramadan gelir. Test kaynakları eklendi; Flutter/Dart SDK ve mobil efemeris kütüphanesi olmadan çalıştırılmadı.

## V0.9 — Asteroid ve yıldız önceliği
Yeni katalog paneli: 39 başlangıç asteroid adı, MPC numarası ile ekleme, yerel sefstars.txt kataloğundan nomenklatür ile arama, kalıcı seçimler, ayrı orb ayarları, natal gezegen/ASC/MC açıları, ekliptik enlem, RA, deklinasyon ve hız. Bir seferde 200 nesne. Dosyalar kullanıcı tarafından sağlanır; lisanslı veri dağıtımı yapılmaz. Swiss asteroid dosyası zorunlu; yıldızlarda kullanılan backend gösterilir. Hesaplama senkron, mobil dosya seçici ve harita çizimi henüz yok. Flutter/Dart testleri çalıştırılmadı.

## V0.10 — Mobil efemeris yönetimi
Dosya seçici ile sefstars.txt, seasnam.txt ve tanınan Swiss .se1 dosyalarını uygulama destek klasörüne aktarır. Numaralı asteroid dosyaları astN alt klasörlerine yönlendirilir. Dosya envanteri ve yıldız kataloğu eksik uyarısı vardır. Orb tercihleri saklanır. Eski elle girilmiş klasör otomatik taşınmaz; dosyalar yeniden seçilmelidir. Dosya adı kontrolü içerik doğrulaması değildir. Efemeris dosyaları ve yerel Swiss kütüphanesi pakete dahil değildir. Flutter/Dart SDK olmadığından testler çalıştırılmamıştır. Katalog sayısı ve hesaplama limiti V0.9 ile aynıdır.

## V0.11
Katalog sonuçlarına ileri analiz paneli eklendi: Swiss Ephemeris kadir çağrısı, natal ekvator koordinatları, paralel/kontraparalel ve geometrik paran adayları. Varsayılan orb 1 derece, paran toleransı 4 yıldız dakikası. Sabit doğum anı koordinatlarıyla LST hesaplanır; gerçek UTC olay kökleri, atmosferik kırılma, helyak olaylar ve Solar Fire eşdeğerliği henüz yok. Flutter/Dart testleri çalıştırılmadı. Efemeris dosyaları ve yerel Swiss kütüphanesi gerekli.

## V0.12
Katalog sonuçlarına yakınlaştırılabilir harita, yıldız/asteroid ve tekil görünürlük filtreleri, açı çizgileri, asteroid çiftleri ve natal açı tablosu eklendi. Yoğun yerleşimde sığmayan etiketler çizilmez; gerçek konum işareti ve liste korunur. Flutter SDK yok; derleme ve cihaz testi yapılmadı.

## V0.13
Asteroid transit taraması: 1–12 seçili asteroid, 1–366 gün, 3 saat örnekleme, 1 saniye kök aralığı. Natal gezegen/asteroid hedefleri, beş temel açı, retro işareti ve natal konuma dönüş haritası (natal konum). Eksik efemeris taramayı durdurur. Teğet ve aynı örnek aralığındaki çoklu kökler kaçabilir. Grafik efemeris ve orb zaman haritası entegrasyonu henüz yok. Test yazıldı, SDK yok.

## V0.14
Swiss Ephemeris swe_rise_trans ve swe_heliacal_ut FFI bağlantıları; seçilen yıldız için sonraki doğuş, batış, meridyen ve isteğe bağlı helyak/akronikal olaylar UTC. Atmosfer ayarları ve hata gösterimi. Helyak model varsayımları sabit; yıldız bazında destek native motora bağlı. Presesyon karşılaştırması, kozmik olaylar ve gerçek zamanlı paran henüz yok. Native kütüphane ve veri dosyaları gerekli. Flutter/Dart testleri çalıştırılmadı.

## V0.15
Araştırma paneli: iki tarih için efemeris konumları, net boylam farkı (saf presesyon değildir), iki yıldızın sonraki UTC açısal olaylarının 4 dakika toleransla karşılaştırılması, yerel gösterge notları, seasnam.txt numaralı satır okuyucusu. UTC paran taraması tüm günü veya gezegenleri kapsamıyor. Grafik efemeris entegrasyonu ve kozmik olaylar sonraki sürüme kaldı. Testler yazıldı, Flutter SDK yok; çalıştırılmadı.

### V0.16
Katalog hesaplamasından sonra asteroid/yıldız grafik paneli: 20 gösterge, 366 gün, 6/12/24 saat örnekleme, altı kadran, natal referanslar, yakınlaştırma, eksik veri uyarısı ve retro örnek sayısı. Kesin kesişim zamanları ve retro dönem sınırları hesaplanmaz. Flutter/Dart SDK mevcut değil; yeni test çalıştırılmadı.

## V0.17
Daily UTC paran panel: selected stars versus planets, asteroids and stars, next angular events within UTC day. Limit 20 selected objects, tolerance 0–30 minutes. Only first event of each type; midnight boundary and second lunar events may be missed. Cosmic events not implemented. Corrected heliacal event labels. Native and Flutter tests not run.

## V0.18
Araştırma panelinde J2000 ve tarihin ortalama ekvatoru karşılaştırması. Swiss fixstar2 çağrısında nutasyon, aberasyon ve ışık sapması kapalıdır. Sabit çerçeve değişimi saf öz hareket değildir; çerçeve farkı da bağımsız fiziksel presesyon modeli değildir. Kozmik olaylar bekliyor. Flutter/native doğrulaması yapılmadı.

## V0.19
Kalıcı adlandırılmış seçim grupları, seçilenler filtresi, CSV pano aktarımı ve katalog hesaplamasının Isolate.run ile arka plana taşınması. SDK yok; testler çalıştırılmadı. Harita sembol özelleştirmesi ve kozmik olaylar bekliyor.

## V0.20 doğrulama
Sonlu koordinat ve konum kontrolleri, UTC paran taramasında gün sınırı tamponu ve ek tarama başlangıçları. Tam olay taraması garantisi yoktur. Python Swiss Ephemeris 2.10.03 ile 33 Moshier referans satırı üretildi; bunlar Dart sonuçları değildir. Native kütüphane mevcutsa ASTRO_NATIVE_TEST=1 flutter test test/native_reference_test.dart ile karşılaştırılır. Asteroid/yıldız dosyaları ve Solar Fire referansları mevcut değildir. Flutter testleri çalıştırılmadı. Ana gezegen motoru Moshier kullanmaya devam eder.

## V0.21
Kozmik doğuş/batış: aynı tür Güneş ve yıldız ufuk geçişlerinin 366 günlük taraması, varsayılan 4 dakika tolerans. Görünürlük veya kesin eşzamanlılık kökü değildir. Flutter testleri çalıştırılmadı.

## V0.22 — Native build altyapısı
Swiss Ephemeris C kaynakları ve veri dosyaları dağıtıma dahil değildir. Resmi kaynak: https://github.com/aloistr/swisseph . AGPL veya ticari lisans koşullarını dağıtımdan önce karşılayın. Android için Flutter, CMake, Android SDK/NDK ve SWE_SOURCE_DIR gerekir. ANDROID_NDK_HOME ve SWE_SOURCE_DIR ortam değişkenlerini ayarlayıp scripts/build_android.sh çalıştırın. Script üç ABI için libswe.so üretmeyi, analiz/test ve APK derlemeyi amaçlar. iOS için macOS/Xcode üzerinde scripts/build_ios_native.sh statik ARM64 arşivi üretir; Flutter iOS projesini oluşturup Runner hedefinde arşivi -force_load ile bağlayın, FFI sembollerinin dışa aktarıldığını doğrulayın. Simülatör desteği henüz yok. Native sürüm ve sembol kontrolü Ephemeris sınıfına eklendi; otomatik açılış kontrolü henüz bağlanmadı. Ana gezegen hesapları Moshier olarak korunmuştur. Bu ortamda Flutter/NDK/Xcode ve C kaynakları yok; native derleme yapılmadı.

## V0.23 — Katalog doğrulama
Python Swiss Ephemeris 2.10.03 ile yerel veri dosyalarından üç tarih için katalog referansları üretildi. `validation/catalog_reference.json` koordinatları, hızları, dönen bayrakları, veri dosyası SHA256 özetlerini ve hataları içerir. Swiss bayrağı bulunmayan asteroid sonuçları uygulamanın mevcut katı politikası gereği reddedilir; Moshier geri dönüşü sayısal sonuç üretse bile kabul edilmez. Referans üretimi: `python validation/generate_catalog_reference.py /path/to/ephe`. Aynı dosyalarla `ASTRO_NATIVE_TEST=1 ASTRO_EPHE_PATH=/path/to/ephe flutter test test/catalog_native_reference_test.dart` (libswe.so erişilebilir olmalı). Flutter testi çalıştırılmadı. Veri dosyaları dağıtıma eklenmedi. Solar Fire ve paran karşılaştırması yapılmadı.

## V0.24 — Efemeris dosya denetimi
Katalog ekranında seçili tarih için 600 yıllık gezegen/Ay dosya dönemleri, yıldız ve asteroid isim katalogları ve seçili asteroidlerin beklenen dosya yolları gösterilir. Kısa ve uzun asteroid dosya adları denetlenir. Bu yalnızca dosya varlığı kontrolüdür; içerik, tarih kapsamı ve native hesaplama ayrıca doğrulanmalıdır. Ana harita Moshier kullanmaya devam eder; asteroidlerde katı Swiss bayrağı politikası korunmuştur. `validation/probe_backends.py` yerel Python Swiss Ephemeris ile motor bayraklarını denetler; örnek çıktı `backend_probe.json` dosyasındadır. Veri dosyaları dağıtım paketine eklenmemiştir. Flutter testleri çalıştırılmamıştır.

## V0.25
Natal harita için kalıcı Swiss/Moshier/JPL seçimi, yerel veri aktarımı ve katı motor bayrak kontrolü. Varsayılan Moshier (mevcut kurulumlarla uyumluluk). JPL dosya adı varsayılan de431.eph; başka dosyaların uyumluluğu native sürüme bağlıdır. Diğer modüller eski motor ayarlarını kullanır; karışık motor sonuçları mümkündür. Veri dosyaları dahil değildir. Flutter testleri çalıştırılmadı.

## V0.26
İsteğe bağlı HTTPS indirme merkezi: yıl bazlı temel dosyalar ve en fazla 50 MPC numarası, ilerleme, iptal, zaman aşımı, geçici dosya ve temel başlık/boyut kontrolü. GitHub kaynağında bulunmayan asteroidler hata olarak gösterilir; mevcut dosyalar üzerine yazılmaz. Yarım indirme yeniden başlar, devam ettirme yoktur. SHA256, boş disk alanı ön kontrolü, tam astronomik içerik doğrulaması ve alternatif asteroid sunucusu henüz yoktur. Android INTERNET izni platform oluşturulunca eklenmelidir. Flutter/cihaz ve gerçek ağ testi yapılmadı.

## V0.27
Local asteroid catalog search and selection, up to 50 MPC IDs, file inventory indicators. First 100 search matches. Existing downloader retained. No resume, disk-space or device tests.

## V0.28
Efemeris merkezinde akış tabanlı SHA256 parmak izi ve yıl başı, ortası, sonu native Swiss hesaplama örnekleri eklendi. Hash güvenilir referansla karşılaştırılmaz; üç örnek kesintisiz tarih kapsamını kanıtlamaz. Flutter/native testleri çalıştırılmadı.

## V0.29 — Çevrimdışı paketler
Efemeris indirme merkezinde klasör tabanlı yedekleme ve geri yükleme eklendi. Manifest sürümü, dosya boyutu ve SHA256 kontrol edilir. Mevcut dosyalar üzerine yazılmaz. Paket gerçek efemeris verilerini kullanıcı cihazından alır; dağıtımda veri bulunmaz. Manifest imzalı değildir; astronomik doğrulama yerine geçmez. Geri yükleme sırasında disk hatası olursa kısmi aktarım mümkündür. Mobil klasör seçici ve Dart testleri doğrulanmadı.

## V0.30 — Merkezi gezegen motoru
Natal ChartData, değişmez EngineSettings (motor, klasör, JPL adı) taşır. Transit, dinamik rapor, grafik, progresyon, solar arc, dönüş, sinastri/Davison ve asteroid transit/dönüş haritasının gezegen kısmı bu ayarı devralır. Isolate işlemleri ayarı natal veri ile taşır. Katalog, ekstra noktalar ve ufuk olayları ayrı Swiss politikası kullanmaya devam eder. Flutter/native testleri çalıştırılmadı. Gerçek veri dosyaları dahil değildir.

## V0.31 — Motor denetimi
`python validation/compare_engines.py /path/to/ephe [de431.eph]` ile üç motorun istenen ve dönen bayrakları, boylam, enlem ve hız kaydedilir. Yalnızca kabul edilen motor çiftleri karşılaştırılır. Ekli rapor boş veri klasörüyle oluşturuldu; gerçek Swiss/JPL karşılaştırması değildir. Flutter testleri çalıştırılmadı.

## V0.32 — Katı yerel veri denetimi
`python validation/strict_data_audit.py /path/to/ephe --output report.json` komutu 1900–2100 arasında beş örnek yılın üçer tarihinde gezegen, asteroid ve yıldız hesaplarını denetler. Swiss bayrağı olmayan sonuçları reddeder; yerel yıldız kataloğunu zorunlu tutar. SHA256 envanteri üretir (güvenilir harici manifest değildir). Başarısızlıkta çıkış kodu 2. Dahil edilen rapor boş klasör negatif kontrolüdür; gerçek veri doğrulaması değildir. Ağ DNS erişimi başarısız olduğundan veri indirilemedi. Flutter testleri yapılmadı.

## V0.33
Yerel kerykeion/sweph veri diziniyle strict_data_audit.py yeniden çalıştırıldı. 360 deneme: 75 yıldız kabulü (dönen bayrak ve sonlu koordinatlar), 270 alternatif motor reddi, 15 Eros hatası. Yıldız bayrağı gezegen dosyasının kullanıldığını tek başına kanıtlamaz. Yerel dokuz veri dosyasının SHA256 envanteri validation/local_data_audit.json içindedir. Veri dosyaları dağıtılmadı; lisans ve kaynak doğrulaması gerekir. Ağ DNS hatası nedeniyle eksik gezegen/Ay dosyaları indirilemedi. Mobil kod değişmedi, derlenmedi.

## V0.34
Bilgisayarda kullanıcı tarafından sağlanan efemeris dosyalarını çevrimdışı kurmak için `python validation/install_data.py KAYNAK HEDEF` eklendi (Python 3.11+; hard-link destekli dosya sistemi). Asteroid klasörleri otomatik belirlenir, boş/HTML/LFS yanıtları ve geçersiz SE1 başlığı reddedilir, boş alan ve kopya SHA256 kontrol edilir, mevcut farklı dosyalar korunur. Ardından `python validation/strict_data_audit.py HEDEF --output audit.json` ile astronomik denetim yapılabilir. SHA256 kaynak güvenilirliğini veya tarih kapsamını kanıtlamaz. İki sentetik Python testi geçti; mobil kurulum ekranı değişmedi, gerçek veri paketi ve Flutter testi yoktur.

## V0.35
Natal midpoint axes, 45/90/180/360 degree dial, orb filter, ASC/MC toggle and midpoint hit list. Antipodal pairs use one deterministic axis; both ends are tested. Dial labels may overlap. Flutter tests not run (SDK unavailable).

## V0.36
Hamburg panel: eight fictitious points via Swiss IDs 40–47, explicit Moshier policy, local seorbel.txt required; A+B-C pictures, selectable target, dial and orb. Native results and Dart tests not verified. First 100 hits displayed.

## V0.37
Experimental zodiacal MC/IC conjunction primary directions, zero latitude, mean obliquity, Ptolemy/Naibod keys. No mundane, ASC, aspects or independent reference validation. Flutter tests not run.

## V0.38 — Sweph.dart geçişi
Yerel vendor/sweph (3.2.0+2.10.3, AGPL-3.0) bağımlılığı ve deneysel karşılaştırma paneli eklendi. Android FFI önce libsweph.so, sonra eski libswe.so arar. Eski katı motor bayrağı kontrolü korunur: upstream Dart wrapper dönüş bayrağını dışarı vermiyor. Panel aynı native motoru karşılaştırır, bağımsız doğrulama değildir. Dart >=3.5.1 gerekir. Vendor C kütüphanesi Linux üzerinde derlendi; validation/vendor_native_v038.json gerçek native test sonuçlarıdır. Flutter ve iOS/Android derlemesi yapılmadı. Vendor içindeki temel veri dosyaları mevcut, ancak uygulama klasörüne otomatik aktarım henüz yok. AGPL yükümlülükleri veya uygun ticari lisans dağıtım öncesinde değerlendirilmelidir. Harici ephe-master paketi bu sürüme eklenmedi.

## V0.39
Bundled offline data, SHA256 manifest, explicit install button; existing files preserved. Mobile runtime untested. Delta T override excluded. See EPHEMERIS_LICENSE.txt.

## V0.40
Native C vs PySwissEph 2.10.03: 342/342 comparisons passed at 1e-7 numerical tolerance. Run `python validation/verify_v040.py` with gcc and pyswisseph installed. Shared algorithm, not independent reference; mobile and Solar Fire untested.

## V0.41
Experimental angular rotation directions for MC/IC/ASC/DSC, natal latitude for conjunctions, zero-latitude zodiacal aspect points, circumpolar exclusions. Not full mundane semi-arc directions. Dart tests not executed.

## V0.42
Experimental proportional semi-arc mundane conjunctions, ordered planet pairs, direct/converse, circumpolar exclusions. Not full Placidus directions; mundane aspects and independent validation pending. Dart tests not executed (SDK unavailable).

## V0.43
Experimental proportional semi-arc mundane aspects 0, ±60, ±90, ±120, 180 degrees. Not validated against Solar Fire or full Placidus. Flutter tests pending.

## V0.44
Experimental Regiomontanus/Campanus circle projections and inverse solutions; selectable in mundane panel. Not certified classical primary directions. Morinus and external validation pending. Dart tests not executed.

## V0.45
Cardan (59 arcminutes/year), custom static key (UI 0.5–1.5 degrees/year), approximate UTC dates using 365.2422 days/year. All three direction calculators share rate selection. Dynamic solar keys not implemented. Three Dart tests added, not run (SDK unavailable).

## V0.46
Deneysel Morinus etiketi altında ekvatoryal saat açısı izdüşümü; klasik Morinus eşdeğerliği doğrulanmadı. Python izdüşüm/ters çözüm testi, Dart testi değildir.

## V0.47
Experimental true solar RA key, 121 daily samples, strict natal engine flags, linear interpolation, 120-year limit. Same forward solar key for direct/converse arcs. Dart/mobile tests not run.

## V0.48
Vendored Sweph UT wrapper exposes native return flags and warning; comparison rejects fallback. Strict FFI remains authoritative. Composite and draconic charts retain engine settings; mixed settings rejected for composite. Finite latitude and house checks added. Dart/mobile tests not run. Catalog and stellar event policies remain separate.

## V0.49
Offline GeoNames atlas, population-ranked search, country filter, natal coordinate and IANA zone selection. GeoNames CC BY 4.0. Historical tzdb 2026f integration remains pending. Dart/mobile tests not run.

V0.50: Bundled IANA 2026f compiled transition tables; natal UTC resolution rejects gaps and reports ambiguous UTC candidates. Standard tzdb history, no backzone override. Future rules may change. Dart/mobile untested. Build with zic -b fat -R @4165516800 and scripts/build_tzdb.py.

## V0.51
Traditional Egyptian/Ptolemy bounds, Chaldean faces, Dorothean triplicity, positive essential scores, antiscia and domicile mutual reception. Manual sect selection. Traditional tables checked against Morinus options.py; no program code imported. Dart/mobile tests not run. Accidental dignity and full almuten remain pending.

## V0.52
Four-point essential Almuten (not full Figuris), house cusp Almuten, debility and illustrative house weights, unequal planetary hours. Morinus reference inspected; no code copied. Visible sunrise convention differs from geometric Morinus convention. Dart/mobile tests not run.

## V0.53
Five-point Figuris, prenatal lunation search, day/hour, house and outer-planet phase weights; editable session profile. Full Moon Moon/Sun choice. Visible sunrise convention retained. No Dart/mobile or end-to-end Morinus validation; above-horizon lunation choice and persistent profiles pending.

## V0.54
Detailed accidental dignity panel: solar proximity, motion, phase, editable session weights and informational aspects. Partial Lilly-inspired profile, not a verified Lilly implementation. Fixed stars, exact aspect scoring and persistent profiles pending. Dart tests not run.

### V0.55 — Figuris
Dolunayda geometrik ufuk üstündeki ışık seçimi (Swiss swe_azalt), manuel Ay/Güneş alternatifleri ve SharedPreferences profil saklama eklendi. Morinus tam sonuç eşitliği ve mobil derleme henüz doğrulanmadı.

## V0.55 rev2
Morinus scoring profile: Mercury exaltation disabled, angular cusp orb 5 degrees, other cusps 3 degrees. Persistent toggle defaults on. Python scoring comparison 100/100 winners, 700/700 totals; shared astronomical inputs, no Dart execution.

### 0.55 R3
Geometrik Güneş merkezi doğuş/batışı, seçilen motor bayrağı, yerel UTC farkı, beş günlük olay araması ve kutup döngüsü hata yönetimi eklendi. Doğum anı ufku seçeneği eklenmiştir (Morinus radix speculum ile birebir eşdeğerliği doğrulanmadı). Python karşılaştırması 1000/1000, kutup reddi 8/8. Dart/Flutter ve Solar Fire testleri yapılmadı. Rise API motor geri dönüş bayrağı sağlamaz; başlangıç motor kontrolü tam olay motor garantisi değildir.

## V0.55 R4
Previous opposite syzygy displayed; natal horizon uses event RA/declination with natal orientation. Python horizon and equal-house boundary checks in validation/figuris_rev4.json. Dart/mobile and full Morinus/Solar Fire comparison pending.

### V0.55 R5
Python validation: 400 syzygy roots, 48000 house boundary checks, four house systems, Swiss and Moshier flags checked. Invalid shifted cusp ordering now rejected; UI catches scoring errors. No Dart/mobile or full Solar Fire/Morinus execution.

## R6 — GitHub Actions
Android CI iş akışı, platform hazırlığı, Linux native referans testleri ve debug APK oluşturma eklendi. Kurulum: GITHUB_KURULUM.md. CI henüz GitHub üzerinde çalıştırılmadı.
