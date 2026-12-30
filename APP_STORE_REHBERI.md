# Pati Karne – iOS Kurulum ve App Store Yayın Rehberi

iOS için iki kullanım seçeneği hazırlanmıştır:

---

## 1. Hemen Kurulum (App Store / Mac Gerektirmez – iOS PWA)

iPhone veya iPad'inizde **anında uygulama gibi** kullanmak için:

1. **Safari** ile şu adresi açın:
   https://gokaysengul8855-a11y.github.io/pati-karne/
2. Alt bardaki **Paylaş** (yukarı ok) simgesine dokunun.
3. **"Ana Ekrana Ekle" (Add to Home Screen)** → **Ekle** seçin.

**Özellikleri:**
- Özel **Pati Karne** simgesiyle ana ekrana eklenir.
- Safari adres çubuğu olmadan **tam ekran** açılır (Dynamic Island / çentik uyumlu).
- Çevrimdışı Service Worker (`sw.js`) sayesinde **uçak modunda / internetsiz** çalışır.
- Form alanları iOS Safari'nin otomatik yakınlaştırma sorununu engelleyecek şekilde ayarlıdır (`16px`).

---

## 2. Native iOS Uygulaması (Xcode & App Store Connect)

Depodaki `ios/` klasöründe sıfır dış bağımlılıklı, saf **Swift + WKWebView + UserNotifications** Xcode projesi hazır bulunur:

| Dosya | Açıklama |
|---|---|
| `ios/PatiKarne.xcodeproj` | Doğrudan Xcode 14/15/16+ ile açılabilir proje (iOS 15.0+, iPhone & iPad) |
| `ios/PatiKarne/AppDelegate.swift` | Uygulama giriş noktası ve ön plan yerel bildirim desteği |
| `ios/PatiKarne/ViewController.swift` | `WKWebView`, yerel bildirimler (`UNUserNotificationCenter`), yerel paylaşım/yedekleme (`UIActivityViewController` + iPad popover uyumu) ve AirPrint (`UIPrintInteractionController`) |
| `ios/PatiKarne/PrivacyInfo.xcprivacy` | Apple'ın zorunlu Gizlilik Manifestosu (`NSPrivacyTracking = false`, veri toplama yok) |
| `ios/PatiKarne/Info.plist` | Türkçe fotoğraf izni açıklaması, `ITSAppUsesNonExemptEncryption = false`, koyu/açık tema uyumlu `UILaunchScreen` |
| `ios/PatiKarne/Assets.xcassets` | `1024×1024` evrensel App Store ikonu ve `LaunchBg` açılış rengi |
| `ios/PatiKarne/Web/index.html` | Uygulama içine gömülü %100 çevrimdışı arayüz |

### App Store'a Gönderme Adımları (macOS + Xcode)
1. Apple'ın zorunlu kıldığı şekilde uygulamayı imzalamak için bir **macOS bilgisayar** ve **Apple Developer Program** hesabı gerekir.
2. Depoyu klonlayıp `ios/PatiKarne.xcodeproj` dosyasını **Xcode** ile açın.
3. **Signing & Capabilities** sekmesinde kendi **Team** hesabınızı seçin (gerekirse Bundle Identifier'ı `com.adiniz.patikarne` olarak değiştirin).
4. Menüden **Product → Archive** → **Distribute App → App Store Connect** adımlarını izleyin.

### App Store Connect Form Yanıtları
- **Gizlilik Politikası URL'si:** `https://gokaysengul8855-a11y.github.io/pati-karne/privacy-policy.html`
- **App Privacy (Veri Toplama):** **Data Not Collected** (Hiçbir veri toplanmaz, reklam ve takip yok).
- **Export Compliance (Şifreleme):** `Info.plist` içinde `ITSAppUsesNonExemptEncryption = false` ayarlıdır.
- **Yaş Derecelendirmesi:** `4+`
- **Kategori:** Yaşam Tarzı *(Lifestyle)* veya Yardımcı Programlar *(Utilities)*
