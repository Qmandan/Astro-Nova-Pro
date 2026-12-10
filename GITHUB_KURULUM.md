# GitHub Actions ile APK

1. GitHub'da private bir depo oluşturun. ZIP'i açın; içindeki proje kökünün tüm içeriğini (gizli `.github` klasörü dahil) deponun köküne yükleyin. ZIP'i tek dosya olarak yüklemeyin. Git istemcisiyle `git add .`, `git commit -m "R6"`, `git push` kullanılabilir. Web arayüzü çok sayıda dosya için uygun olmayabilir.
2. Actions sekmesinde **Astro Nova Pro - Android CI** iş akışını seçin, **Run workflow** düğmesine basın. main/master push işlemi de otomatik başlatır.
3. İş akışı Flutter 3.29.3, Java 17 ve Linux native Swiss Ephemeris derlemesiyle gerçek Dart testlerini çalıştırır. Analiz hataları ve test başarısızlıkları APK adımını engeller. Analiz uyarıları raporlanır ancak engellemez.
4. Başarılı çalışmanın Artifacts bölümünden Astro-Nova-Pro-R6-APK ZIP'ini indirin, içindeki app-debug.apk dosyasını çıkarıp Android telefona kurun. Bu test APK'sıdır; mağaza dağıtımı için değildir.
5. Başarısız çalışmada CI-test-logs dosyasını veya kırmızı adımın GitHub logunu paylaşın. Hazırlık aşamasında hata olursa GitHub adım logunu kullanın.

Android platform dosyaları CI sırasında oluşturulur. Native referans testleri yerel efemeris dosyalarını kullanır. JPL, Solar Fire, iOS ve gerçek cihaz testleri bu iş akışının kapsamı değildir. Swiss Ephemeris ve vendored sweph lisans koşulları dağıtımdan önce değerlendirilmelidir.
