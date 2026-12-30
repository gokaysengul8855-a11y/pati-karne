# Pati Karne – Google Play Yayın ve Onay Rehberi

Bu rehber, **`releases/v1.1.0/pati-karne-release.aab`** paketini Google Play Console'a yüklerken doldurmanız gereken alanları özetler.

## 1. Teknik Uyumluluk
- **Format:** İmzalı Android App Bundle (`.aab`) — `bundletool validate` ve `jarsigner -verify` ile doğrulandı.
- **API Düzeyi:** `minSdkVersion = 24` (Android 7.0+), `targetSdkVersion = 36` (Android 16).
- **64-bit & 16 KB Sayfa Boyutu:** Saf Java uygulaması olduğu için tüm 64-bit mimarilerle tam uyumludur.
- **Uyarlanabilir Simge:** `mipmap-anydpi-v26` + Android 13+ monokrom simge dahil.
- **Büyük Ekran & Predictive Back:** `resizeableActivity="true"`, `displayCutout` insets ve `OnBackInvokedCallback` destekli.
- **İzinler:** Yalnızca isteğe bağlı `POST_NOTIFICATIONS`. İnternet, depolama, kamera, konum veya hassas izin yoktur.

## 2. Google Play Console Form Yanıtları
- **Uygulama Adı:** `Pati Karne`
- **Kısa Açıklama:** `Kedi ve köpekler için çevrimdışı, sade sağlık karnesi ve aşı hatırlatıcı.`
- **Gizlilik Politikası URL'si:** `https://gokaysengul8855-a11y.github.io/pati-karne/privacy-policy.html`
- **Veri Güvenliği (Data Safety):** Hiçbir kullanıcı verisi toplanmaz veya paylaşılmaz (**Hayır**).
- **Reklamlar:** Hayır, reklam içermez.
- **İçerik Derecelendirmesi:** PEGI 3 / Herkes.
- **Hedef Kitle:** `13-15`, `16-17`, `18 ve üzeri`.
- **Sağlık Uygulamaları Beyanı:** Evcil hayvan takibi içindir; insan sağlığı özelliği bulunmuyor.
- **Mağaza Görselleri:** `store-assets/` klasöründe `512×512` simge, `1024×500` özellik grafiği ve 4 adet `1080×1920` ekran görüntüsü hazırdır.

> **Not:** İmzalama anahtarı (`.p12` keystore) güvenlik amacıyla bu herkese açık depoda bulunmaz; yalnızca yerel geliştirme ortamında saklanır.
