# Solar Fire işlev eşdeğerliği hedefi
Referans: https://alabe.com/SFXManual/ ve https://sfx.alabe.com/features/ . Özgün uygulama; ticari kaynak kodu, atlas ve yorum metinleri kopyalanmayacak.
- Mevcut kaynak: natal, transit, sekonder progresyon, direkt solar arc, güneş/ay dönüşü, temel analizler, sinastri, kompozit, Davison, drakonik, harmonik. Derlenmedi.
- Bekleyen: primer mundane/zodiacal direksiyonlar, converse, alternatif anahtarlar, prenatal, heliosentrik, tüm gezegen/asteroid dönüşleri, lunar phase, rise/set, sidereal, ek ev sistemleri.
- Bekleyen: dinamik olay arama, orb giriş/çıkış, kesinleşme, retro tekrarlar, time maps, grafik efemeris, takvim/ICS.
- Bekleyen: midpoint ağaçları, 90/45 kadran, gezegen resimleri, speculum, paraleller, transneptünyenler, asteroidler, sabit yıldızlar, Arap noktaları.
- Bekleyen: klasik ve Helenistik teknikler, Firdaria, profeksiyon, Zodiacal Releasing, term/dekan, horary, elektif arama, rektifikasyon.
- Bekleyen: astrokartografi, parans, local space, relocation, atlas ve tarihsel zaman doğrulaması.
- Bekleyen: grup kompozitleri, çoklu çarklar, sembol çakışma çözümü, harita araştırma, arşiv içe/dışa aktarma, sayfa tasarımcısı, PDF, isteğe bağlı AI.
- Kabul: Flutter analiz ve testleri, Android/iOS derleme, lisans uyumu, referans haritalarla tolerans bazlı karşılaştırma. Bu liste ön kapsamdır; tam eşdeğerlik için kılavuzun bölüm bazında izlenebilir kabul matrisi gerekir.

V0.7: Dinamik rapor ilk uygulaması; grafik efemeris ve Time Maps sonraki aşama.

V0.8: Grafik efemeris ve temel Time Maps kaynak kodu eklendi; tam Solar Fire eşdeğerliği ve cihaz doğrulaması bekliyor.

V0.11: Deklinasyon, kadir, geometrik paran adayları ve LST açı geçişleri kodlandı; gerçek zamanlı olay çözümü ve doğrulama bekliyor.

V0.12: katalog haritası ve açı tablosu kaynak kodu eklendi; doğrulama bekliyor.

V0.13: asteroid transitleri ve dönüş haritası kaynak kodu eklendi; grafik entegrasyonu ve sayısal doğrulama bekliyor.

V0.14: Native yıldız olayları arayüzü eklendi; astronomik ve cihaz doğrulaması bekliyor. Kozmik olaylar, tarihsel presesyon karşılaştırması ve gerçek UTC paran eşleştirmesi bekliyor.

V0.15: tarihsel konum, sınırlı UTC yıldız-yıldız paran, notlar, asteroid isim dosyası okuyucusu.

V0.16: Katalog grafik efemerisi kaynak kodu eklendi; kesin olay entegrasyonu, retro dönem şeritleri ve cihaz doğrulaması bekliyor.

V0.17: daily UTC paran panel added; cosmic events pending; runtime validation pending.

V0.18: J2000/tarih ekvatoru karşılaştırma kodu mevcut; saf öz hareket ve kozmik olaylar henüz yok. Testler çalıştırılmadı.

V0.19: selection groups, selected-only filter, CSV clipboard, background catalog calculation. No runtime validation.

V0.20: Girdi/koordinat kontrolleri, paran gün sınırı iyileştirmesi, 33 Moshier referans vakası. Native doğrulama bekliyor.

V0.21: Kozmik olay tolerans taraması eklendi; native doğrulama bekliyor.

V0.22: Android üç ABI derleme betiği, iOS cihaz statik arşiv betiği, CMake ve FFI sürüm/sembol kontrolü. Gerçek mobil binary, iOS Runner bağlantısı, efemeris verileri ve cihaz doğrulaması bekliyor.

V0.23: Katalog referans üreticisi ve native karşılaştırma testi eklendi. Swiss asteroid geri dönüş politikası korundu; mobil doğrulama bekliyor.

V0.24: tarih bazlı efemeris envanter denetimi ve Python motor bayrağı incelemesi; mobil doğrulama bekliyor.

V0.25: Natal motor seçimi ve JPL yerel dosya aktarımı; diğer modüllere yayılım ve native doğrulama bekliyor.

V0.26: İsteğe bağlı efemeris indirme merkezi; ağ ve mobil testleri bekliyor.

V0.27: local catalog selection and inventory indicators; file existence is not coverage validation.

V0.28: SHA256 parmak izi ve örnek tarih hesaplama denetimi; güvenilir manifest ve tam kapsam doğrulaması bekliyor.

V0.29: Yerel efemeris klasör paketi, SHA256 manifest, mevcut dosyaları koruyan geri yükleme.

V0.30: Gezegen haritası türevlerinde natal motor ayarı aktarımı. Katalog ve ufuk olaylarında ortak motor henüz tamamlanmadı. Mobil doğrulama bekliyor.

V0.31: Python motor denetimi ve bayrak tutarlılığı testi; gerçek veri dosyalarıyla karşılaştırma bekliyor.

V0.32: Katı yerel veri denetim betiği ve negatif kontrol raporu; gerçek veri ve mobil doğrulama bekliyor.

V0.33: Yerel veriyle 75 yıldız hesaplaması kabul koşulunu karşıladı; 285 diğer deneme kabul edilmedi. Bağımsız sayısal karşılaştırma ve mobil doğrulama bekliyor.

V0.34: Offline desktop data installer and synthetic Python tests; mobile and astronomical validation pending.

V0.35: natal midpoint and dial source added; transit midpoint, Hamburg and mobile validation pending.

V0.36: Hamburg picture panel implemented; native and mobile verification pending.

## V0.37
Experimental zodiacal MC/IC conjunction primary directions, zero latitude, mean obliquity, Ptolemy/Naibod keys. No mundane, ASC, aspects or independent reference validation. Flutter tests not run.

V0.38: Sweph.dart yerel bağımlılığı, Android kütüphane adı uyumluluğu, deneysel 11 gösterge karşılaştırma paneli. Tam wrapper geçişi değil; motor bayrakları korunuyor. Mobil doğrulama ve otomatik veri kurulumu bekliyor.

V0.39: offline asset installer; mobile validation pending.

V0.40: native comparison of bodies, stars and four house systems at six dates. No mobile validation or JPL comparison.

V0.41: angular directions prototype; full mundane semi-arc and independent reference comparison pending.

V0.42: mundane conjunction prototype only; full mundane aspects, independent reference and mobile tests pending.

## V0.43
Experimental proportional semi-arc mundane aspects 0, ±60, ±90, ±120, 180 degrees. Not validated against Solar Fire or full Placidus. Flutter tests pending.

## V0.43
Experimental proportional semi-arc mundane aspects 0, ±60, ±90, ±120, 180 degrees. Not validated against Solar Fire or full Placidus. Flutter tests pending.

## V0.44
Experimental Regiomontanus/Campanus circle projections and inverse solutions; selectable in mundane panel. Not certified classical primary directions. Morinus and external validation pending. Dart tests not executed.

V0.45: static keys and approximate dates implemented; dynamic keys, classical method equivalence and mobile tests pending.

V0.46: Ekvatoryal saat açısı seçeneği (deneysel Morinus), Python geometrik tutarlılık raporu.

V0.47: experimental true solar RA time key; no Solar Fire equivalence or mobile verification.

V0.48: wrapper flags exposed for planetary UT comparison; symbolic chart settings retained. Full engine unification and device tests remain open.

V0.49: Offline natal city atlas added; historical timezone update and other chart location selectors pending.

V0.50: historical natal UTC resolver, offline tzdb 2026f; mobile verification pending.

V0.51: classical essential dignity panel; manual sect, positive scores only. Full almuten and planetary hours pending.

V0.52: partial classical extension; prenatal syzygy, full accidental scoring, configurable weights and independent comparisons pending.

V0.53: Figuris core expanded; 22 default weights compared with Morinus options.py. Runtime verification pending; general accidental dignities and receptions remain partial.

V0.54: accidental dignity expanded; fixed-star scores, reference comparison, persistent profiles and mobile tests pending. Figuris scoring unchanged.

V0.55: Figuris ufuk seçimi ve kalıcı profil kaynak kodu mevcut; uçtan uca Morinus karşılaştırması, Solar Fire örnekleri ve Flutter testleri bekliyor. Yeni modüle geçilmedi.

V0.55 rev2: scoring comparison passed; astronomical end-to-end, exact cusp boundary parity, Solar Fire and mobile tests pending.

0.55 R3: planetary hour geometric Python mirror 1000/1000, polar 8/8. Native mobile, exact radix speculum, other syzygy, Solar Fire and strict rise engine verification remain open.

R4: opposite syzygy and natal orientation implemented; direct Dart and external application validation pending.

R5: sampled house and syzygy numerical checks passed; direct Dart, full reference app and device verification pending.

R6: Android CI yapılandırması eklendi; gerçek GitHub çalıştırması ve cihaz doğrulaması bekliyor. Astrolojik algoritmalar değiştirilmedi.
