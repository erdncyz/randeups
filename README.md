# Randeups - Modern Randevu ve Takip Uygulaması

Modern ve kullanıcı dostu randevu yönetimi uygulaması. iOS, Android ve Web platformlarında çalışır.

## 📱 Özellikler

### 🔐 Kimlik Doğrulama
- **Email/Şifre ile Kayıt ve Giriş**: Geleneksel email ve şifre ile hesap oluşturma
- **Google ile Giriş**: Google hesabı ile hızlı ve güvenli giriş
- **E-posta Doğrulama**: Normal kayıt olan kullanıcılar için e-posta doğrulama sistemi
- **Profil Yönetimi**: Kullanıcı profil bilgileri ve doğrulama durumu görüntüleme

### 🎨 Kullanıcı Arayüzü
- **Modern Tasarım Sistemi**: Kapsamlı, tutarlı ve yeniden kullanılabilir bileşenler
- **Karanlık/Aydınlık Mod**: Her iki temada da mükemmel çalışan tam destek
- **Erişilebilirlik**: WCAG AA standartlarına uygun, herkes için erişilebilir
- **Akıcı Animasyonlar**: Profesyonel geçiş animasyonları ve mikro-etkileşimler
- **Çoklu Dil Desteği**: Türkçe ve İngilizce dil seçenekleri
- **Performans Optimizasyonu**: Hızlı ve akıcı kullanıcı deneyimi

### 📅 Randevu Yönetimi
- **Randevu Talepleri**: Kolayca randevu talep etme
- **Takvim Entegrasyonu**: Kişisel takvim yönetimi
- **Bildirim Sistemi**: Randevu ve takipçi bildirimleri

### 👥 Sosyal Özellikler
- **Kullanıcı Profilleri**: Kişiselleştirilmiş profil sayfaları
- **Takip Sistemi**: Kullanıcıları takip etme ve takip edilme
- **İletişim**: Takip edilen kişilerle kolay iletişim

## 🚀 Hızlı Başlangıç

### Gereksinimler
- Flutter SDK (3.9.0 veya üzeri)
- Dart SDK (3.0.0 veya üzeri)
- Firebase projesi
- **iOS için**: Xcode 14.0+, CocoaPods
- **Android için**: Android Studio, JDK 11+
- **Web için**: Modern web tarayıcı (Chrome, Firefox, Safari, Edge)

### Temel Kurulum

1. **Projeyi klonlayın:**
```bash
git clone <repository-url>
cd randeups
```

2. **Bağımlılıkları yükleyin:**
```bash
flutter pub get
```

3. **Flutter kurulumunu kontrol edin:**
```bash
flutter doctor
```

## 🔥 Firebase Yapılandırması

### 1. Firebase Projesi Oluşturma

1. [Firebase Console](https://console.firebase.google.com/) adresine gidin
2. "Add project" butonuna tıklayın
3. Proje adını girin (örn: randeups)
4. Google Analytics'i etkinleştirin (opsiyonel)
5. Projeyi oluşturun

### 2. Firebase CLI Kurulumu

```bash
# Firebase CLI'yi yükleyin
npm install -g firebase-tools

# Firebase'e giriş yapın
firebase login

# FlutterFire CLI'yi yükleyin
dart pub global activate flutterfire_cli
```

### 3. Firebase Yapılandırması

```bash
# Firebase projenizi yapılandırın
flutterfire configure
```

Bu komut:
- Firebase projenizi seçmenizi sağlar
- iOS, Android ve Web için gerekli yapılandırma dosyalarını oluşturur
- `lib/firebase_options.dart` dosyasını otomatik oluşturur

### 4. Firebase Servislerini Etkinleştirme

#### Authentication
1. Firebase Console'da "Authentication" bölümüne gidin
2. "Get started" butonuna tıklayın
3. Sign-in method sekmesinde şunları etkinleştirin:
   - **Email/Password**: Enable butonuna tıklayın
   - **Google**: Enable butonuna tıklayın, proje desteği email'i ekleyin

#### Firestore Database
1. Firebase Console'da "Firestore Database" bölümüne gidin
2. "Create database" butonuna tıklayın
3. "Start in test mode" seçin (geliştirme için)
4. Lokasyon seçin (örn: europe-west1)

#### Storage (Opsiyonel)
1. Firebase Console'da "Storage" bölümüne gidin
2. "Get started" butonuna tıklayın
3. Güvenlik kurallarını kabul edin

## 📱 Platform Bazlı Kurulum ve Çalıştırma

### iOS Kurulumu

#### Gereksinimler
- macOS (Monterey 12.0 veya üzeri)
- Xcode 14.0 veya üzeri
- CocoaPods

#### Kurulum Adımları

1. **CocoaPods bağımlılıklarını yükleyin:**
```bash
cd ios
pod install
cd ..
```

2. **Xcode'da projeyi açın:**
```bash
open ios/Runner.xcworkspace
```

3. **Bundle Identifier'ı ayarlayın:**
   - Xcode'da Runner > Signing & Capabilities sekmesine gidin
   - Team seçin (Apple Developer hesabınız)
   - Bundle Identifier'ı benzersiz yapın (örn: com.yourcompany.randeups)

4. **Google Sign-In için URL Scheme ekleyin:**
   - `ios/Runner/Info.plist` dosyasını açın
   - Firebase Console'dan iOS uygulamanızın `REVERSED_CLIENT_ID` değerini alın
   - Info.plist'e ekleyin (FlutterFire CLI otomatik ekler)

5. **iOS Simülatörde çalıştırın:**
```bash
flutter run -d ios
```

6. **Fiziksel cihazda çalıştırın:**
```bash
# Bağlı cihazları listeleyin
flutter devices

# Belirli cihazda çalıştırın
flutter run -d <device-id>
```

#### iOS Build Alma

```bash
# Development build
flutter build ios --debug

# Release build (App Store için)
flutter build ios --release

# IPA dosyası oluşturma
flutter build ipa
```

### Android Kurulumu

#### Gereksinimler
- Android Studio (Flamingo veya üzeri)
- JDK 11 veya üzeri
- Android SDK (API Level 21+)

#### Kurulum Adımları

1. **Package name'i ayarlayın:**
   - `android/app/build.gradle.kts` dosyasını açın
   - `applicationId` değerini benzersiz yapın (örn: com.yourcompany.randeups)

2. **SHA-1 ve SHA-256 anahtarlarını Firebase'e ekleyin:**
```bash
# Debug keystore için
cd android
./gradlew signingReport
cd ..
```
   - Çıktıdaki SHA-1 ve SHA-256 değerlerini kopyalayın
   - Firebase Console > Project Settings > Your apps > Android app
   - SHA certificate fingerprints bölümüne ekleyin

3. **Google Services dosyasını kontrol edin:**
   - `android/app/google-services.json` dosyasının var olduğundan emin olun
   - FlutterFire CLI otomatik oluşturur

4. **Android Emülatörde çalıştırın:**
```bash
# Emülatör başlatın (Android Studio'dan veya komut satırından)
flutter emulators --launch <emulator-id>

# Uygulamayı çalıştırın
flutter run -d android
```

5. **Fiziksel cihazda çalıştırın:**
```bash
# USB debugging'i etkinleştirin
# Cihazı bilgisayara bağlayın

# Bağlı cihazları listeleyin
flutter devices

# Çalıştırın
flutter run -d <device-id>
```

#### Android Build Alma

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (Google Play için önerilen)
flutter build appbundle --release
```

APK dosyası: `build/app/outputs/flutter-apk/app-release.apk`
App Bundle: `build/app/outputs/bundle/release/app-release.aab`

### Web Kurulumu

#### Gereksinimler
- Modern web tarayıcı (Chrome, Firefox, Safari, Edge)
- Web sunucusu (geliştirme için Flutter'ın yerleşik sunucusu yeterli)

#### Kurulum Adımları

1. **Web desteğini etkinleştirin:**
```bash
flutter config --enable-web
```

2. **Web için Firebase yapılandırmasını kontrol edin:**
   - `web/index.html` dosyasında Firebase SDK'nın yüklendiğinden emin olun
   - FlutterFire CLI otomatik yapılandırır

3. **Geliştirme sunucusunda çalıştırın:**
```bash
# Chrome'da çalıştır
flutter run -d chrome

# Belirli port'ta çalıştır
flutter run -d chrome --web-port=8080

# Tüm tarayıcılarda test için
flutter run -d web-server --web-port=8080
```

4. **Tarayıcıda açın:**
   - Uygulama otomatik olarak `http://localhost:8080` adresinde açılır

#### Web Build Alma

```bash
# Production build
flutter build web --release

# Build çıktısı: build/web/
```

#### Web Deployment

**Firebase Hosting ile:**
```bash
# Firebase Hosting'i başlatın
firebase init hosting

# Build klasörünü seçin: build/web
# Single-page app: Yes

# Deploy edin
firebase deploy --only hosting
```

**Diğer hosting servisleri için:**
- `build/web` klasörünün içeriğini hosting servisinize yükleyin
- Nginx, Apache, Netlify, Vercel vb. kullanabilirsiniz

## 🔒 Firestore Güvenlik Kuralları

`firestore.rules` dosyasını Firebase Console'dan güncelleyin:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Kullanıcı profilleri
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Randevular
    match /appointments/{appointmentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        (resource.data.createdBy == request.auth.uid || 
         resource.data.userId == request.auth.uid);
    }
    
    // Mesajlar
    match /messages/{messageId} {
      allow read: if request.auth != null && 
        (resource.data.senderId == request.auth.uid || 
         resource.data.receiverId == request.auth.uid);
      allow create: if request.auth != null && 
        request.resource.data.senderId == request.auth.uid;
    }
    
    // Bildirimler
    match /notifications/{notificationId} {
      allow read: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

## 🎯 Kullanım

### Kayıt Olma
1. Uygulamayı açın
2. "Kayıt Ol" butonuna tıklayın
3. Email/şifre ile kayıt olun veya Google ile devam edin
4. Normal kayıt için e-posta doğrulama bağlantısını kontrol edin

### Giriş Yapma
1. Email ve şifre ile giriş yapın veya
2. "Google ile devam et" butonuna tıklayın

### Profil Yönetimi
1. Ayarlar sayfasına gidin
2. E-posta doğrulama durumunu kontrol edin
3. Gerekirse doğrulama e-postasını tekrar gönderin

## 🛠️ Teknik Detaylar

### Kullanılan Teknolojiler
- **Flutter**: Cross-platform mobil uygulama geliştirme
- **Firebase**: Backend servisleri (Auth, Firestore, Storage)
- **Provider**: State management
- **Google Sign-In**: Sosyal giriş entegrasyonu
- **Material Design 3**: Modern UI/UX

### Proje Yapısı
```
lib/
├── config/           # Yapılandırma dosyaları
│   └── firebase_config.dart
├── design_system/    # Modern tasarım sistemi
│   ├── tokens/       # Tasarım tokenleri (renkler, tipografi, spacing)
│   ├── components/   # Yeniden kullanılabilir UI bileşenleri
│   ├── patterns/     # Yaygın UI kalıpları
│   ├── theme/        # Tema yapılandırması
│   ├── transitions/  # Sayfa geçiş animasyonları
│   └── utils/        # Erişilebilirlik ve performans araçları
├── models/           # Veri modelleri
│   ├── user_model.dart
│   ├── appointment_model.dart
│   ├── message_model.dart
│   └── notification_model.dart
├── providers/        # State management
│   ├── theme_provider.dart
│   └── language_provider.dart
├── screens/          # UI ekranları
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── profile_screen.dart
│   └── ...
├── services/         # Backend servisleri
│   ├── auth_service.dart
│   ├── user_service.dart
│   ├── appointment_service.dart
│   ├── message_service.dart
│   └── notification_service.dart
├── widgets/          # Yeniden kullanılabilir bileşenler
│   ├── custom_button.dart
│   ├── animated_background.dart
│   └── ...
└── main.dart         # Uygulama giriş noktası
```

### Mimari Prensipler
- **Design System Architecture**: Token-based tasarım sistemi (Foundation → Components → Patterns → Screens)
- **Services Layer**: Firebase işlemleri için servis katmanı
- **Provider Pattern**: Uygulama durumu yönetimi
- **Model-View Pattern**: Veri ve UI ayrımı
- **Reusable Components**: Modüler ve yeniden kullanılabilir bileşenler
- **Accessibility First**: Erişilebilirlik odaklı geliştirme
- **Performance Optimized**: Performans için optimize edilmiş kod yapısı

## 🎨 Tasarım Sistemi

Randeups, modern ve tutarlı bir kullanıcı deneyimi sağlamak için kapsamlı bir tasarım sistemi kullanır.

### Tasarım Sistemi Özellikleri

- **Design Tokens**: Renkler, tipografi, spacing, gölgeler ve animasyonlar için merkezi token sistemi
- **Component Library**: Butonlar, input alanları, kartlar, navigasyon ve geri bildirim bileşenleri
- **Theme Support**: Karanlık ve aydınlık mod için tam destek
- **Accessibility**: WCAG AA standartlarına uygun kontrast oranları ve dokunma hedefleri
- **Performance**: Optimize edilmiş render ve animasyonlar
- **Documentation**: Kapsamlı kullanım kılavuzları ve örnekler

### Tasarım Sistemi Dokümantasyonu

Detaylı tasarım sistemi dokümantasyonu için:

- **[Design System README](lib/design_system/README.md)** - Genel bakış ve başlangıç kılavuzu
- **[Component Guide](lib/design_system/COMPONENT_GUIDE.md)** - Bileşen kullanım örnekleri
- **[Theme Customization](lib/design_system/THEME_CUSTOMIZATION.md)** - Tema özelleştirme kılavuzu
- **[Accessibility Guide](lib/design_system/ACCESSIBILITY.md)** - Erişilebilirlik kılavuzu
- **[Performance Guide](lib/design_system/PERFORMANCE.md)** - Performans optimizasyon kılavuzu

### Hızlı Başlangıç - Tasarım Sistemi

```dart
import 'package:randeups/design_system/components/buttons/primary_button.dart';
import 'package:randeups/design_system/components/inputs/text_field_widget.dart';
import 'package:randeups/design_system/tokens/app_spacing.dart';

// Buton kullanımı
PrimaryButton(
  text: 'Devam Et',
  onPressed: () {
    // İşlem
  },
)

// Input alanı kullanımı
TextFieldWidget(
  label: 'E-posta',
  hintText: 'E-posta adresinizi girin',
  controller: emailController,
)

// Spacing kullanımı
SizedBox(height: AppSpacing.lg)
```

### Tasarım Sistemi Bileşenleri

#### Butonlar
- `PrimaryButton` - Ana aksiyonlar için
- `SecondaryButton` - İkincil aksiyonlar için
- `IconButtonWidget` - İkon butonları

#### Input Alanları
- `TextFieldWidget` - Metin girişi
- Şifre görünürlük toggle
- Validasyon desteği

#### Kartlar
- `BaseCard` - Genel içerik kartı
- `UserCard` - Kullanıcı bilgileri
- `AppointmentCard` - Randevu bilgileri
- `NotificationCard` - Bildirimler
- `StatsCard` - İstatistikler

#### Navigasyon
- `AppBarWidget` - Tutarlı app bar
- `BottomNavBar` - Alt navigasyon

#### Geri Bildirim
- `LoadingIndicator` - Yükleme göstergesi
- `EmptyState` - Boş durum
- `ErrorState` - Hata durumu
- Skeleton ekranlar ve shimmer efektleri

## 🧪 Test Etme

### Unit Testler
```bash
# Tüm testleri çalıştır
flutter test

# Belirli bir test dosyasını çalıştır
flutter test test/widget_test.dart

# Coverage raporu ile
flutter test --coverage
```

### Integration Testler
```bash
# Integration testleri çalıştır
flutter test integration_test/
```

## 🐛 Hata Ayıklama

### Debug Modu
```bash
# Debug modda çalıştır
flutter run --debug

# Verbose log ile
flutter run --verbose
```

### Flutter DevTools
```bash
# DevTools'u başlat
flutter pub global activate devtools
flutter pub global run devtools
```

### Yaygın Sorunlar ve Çözümler

**Problem**: Google Sign-In çalışmıyor
- **Çözüm**: SHA-1 ve SHA-256 anahtarlarının Firebase'e eklendiğinden emin olun
- Android için `google-services.json` dosyasını kontrol edin
- iOS için `GoogleService-Info.plist` dosyasını kontrol edin

**Problem**: Firebase bağlantı hatası
- **Çözüm**: `flutterfire configure` komutunu tekrar çalıştırın
- Firebase Console'da projenin doğru yapılandırıldığından emin olun

**Problem**: iOS build hatası
- **Çözüm**: 
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter pub get
```

**Problem**: Android build hatası
- **Çözüm**:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

## 📊 Performans Optimizasyonu

### Build Optimizasyonu
```bash
# Release build (optimize edilmiş)
flutter build apk --release --split-per-abi

# Obfuscation ile (kod gizleme)
flutter build apk --obfuscate --split-debug-info=/<project-name>/<directory>
```

### Uygulama Boyutunu Küçültme
- Kullanılmayan kaynakları kaldırın
- ProGuard/R8 kullanın (Android)
- App thinning kullanın (iOS)
- Split APK kullanın (Android)

## 📦 Bağımlılıklar

Ana bağımlılıklar:
```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^latest
  firebase_auth: ^latest
  cloud_firestore: ^latest
  google_sign_in: ^latest
  provider: ^latest
  flutter_svg: ^latest
```

Güncel bağımlılıkları görmek için `pubspec.yaml` dosyasına bakın.

## 🤝 Katkıda Bulunma

Katkılarınızı bekliyoruz! Katkıda bulunmak için:

1. **Fork yapın**
```bash
# Projeyi fork edin (GitHub'da Fork butonuna tıklayın)
git clone https://github.com/<your-username>/randeups.git
cd randeups
```

2. **Feature branch oluşturun**
```bash
git checkout -b feature/amazing-feature
```

3. **Değişikliklerinizi yapın ve commit edin**
```bash
git add .
git commit -m 'feat: Add amazing feature'
```

4. **Branch'inizi push edin**
```bash
git push origin feature/amazing-feature
```

5. **Pull Request oluşturun**
   - GitHub'da repository'nize gidin
   - "Pull Request" butonuna tıklayın
   - Değişikliklerinizi açıklayın

### Commit Mesaj Formatı
```
feat: Yeni özellik ekleme
fix: Hata düzeltme
docs: Dokümantasyon değişikliği
style: Kod formatı değişikliği
refactor: Kod yeniden yapılandırma
test: Test ekleme/düzeltme
chore: Genel bakım işleri
```

### Kod Standartları
- Flutter/Dart stil kılavuzunu takip edin
- Anlamlı değişken ve fonksiyon isimleri kullanın
- Kodunuzu yorum satırları ile açıklayın
- Yeni özellikler için testler yazın

## 📝 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için `LICENSE` dosyasına bakın.

## 📞 İletişim ve Destek

### Sorular ve Sorunlar
- **Issues**: [GitHub Issues](https://github.com/<your-username>/randeups/issues)
- **Discussions**: [GitHub Discussions](https://github.com/<your-username>/randeups/discussions)

### Topluluk
- Sorularınız için issue açabilirsiniz
- Önerilerde bulunabilirsiniz
- Hata raporlayabilirsiniz

## 🗺️ Yol Haritası

### Gelecek Özellikler
- [ ] Push bildirimleri
- [ ] Gelişmiş takvim özellikleri
- [ ] Çoklu dil desteği genişletme
- [ ] Dark mode iyileştirmeleri
- [ ] Sosyal medya paylaşımı
- [ ] Analytics entegrasyonu

## 📚 Ek Kaynaklar

### Dokümantasyon
- [Flutter Dokümantasyonu](https://docs.flutter.dev/)
- [Firebase Dokümantasyonu](https://firebase.google.com/docs)
- [Dart Dokümantasyonu](https://dart.dev/guides)

### Öğrenme Kaynakları
- [Flutter Codelabs](https://docs.flutter.dev/codelabs)
- [Firebase Codelabs](https://firebase.google.com/codelabs)
- [Flutter YouTube Kanalı](https://www.youtube.com/c/flutterdev)

## 🙏 Teşekkürler

Bu projeyi geliştirirken kullanılan açık kaynak projelere ve topluluğa teşekkürler.

---

**Not**: Bu proje aktif geliştirme aşamasındadır. Önerileriniz ve katkılarınız için teşekkür ederiz!
