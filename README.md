# Randeups - Randevu Yönetim Uygulaması

Randeups, kullanıcıların birbirleriyle kolayca randevu oluşturabildiği, takip edebildiği ve iletişim kurabildikleri modern bir mobil ve web uygulamasıdır.

## 🎯 Nedir?

Randeups, insanların birbirleriyle randevu oluşturmasını ve yönetmesini kolaylaştıran bir platformdur. Kullanıcılar:
- Diğer kullanıcıları takip edebilir
- Takip ettikleri kişilerle randevu oluşturabilir
- Müsaitlik durumlarını yönetebilir
- Randevularını takvimde görüntüleyebilir
- Bildirimler alabilir

## 📱 Özellikler

### Kimlik Doğrulama
- Email/şifre ile kayıt ve giriş
- Google ile hızlı giriş
- E-posta doğrulama sistemi

### Randevu Yönetimi
- Randevu oluşturma ve yönetme
- Müsaitlik takvimi
- Kapalı gün ve saat aralıkları belirleme
- Randevu onaylama/reddetme
- Bildirim sistemi

### Sosyal Özellikler
- Kullanıcı profilleri
- Takip sistemi (gizli/açık profil desteği)
- Mesajlaşma
- Keşfet sayfası

### Kullanıcı Arayüzü
- Modern ve kullanıcı dostu tasarım
- Karanlık/aydınlık mod
- Türkçe ve İngilizce dil desteği
- Akıcı animasyonlar

## 🚀 Nasıl Kullanılır?

### Kullanıcı Olarak

1. **Kayıt Olun**
   - Email/şifre ile kayıt olun veya Google ile giriş yapın
   - E-posta doğrulamasını tamamlayın

2. **Profil Oluşturun**
   - Profil bilgilerinizi düzenleyin
   - Müsaitlik ayarlarınızı belirleyin (hangi günler/saatler randevu kabul ediyorsunuz)
   - Gizlilik ayarlarınızı yapın

3. **Kullanıcıları Keşfedin**
   - Keşfet sayfasından diğer kullanıcıları bulun
   - İlgilendiğiniz kişileri takip edin

4. **Randevu Oluşturun**
   - Takip ettiğiniz kişilerle randevu oluşturun
   - Müsait günleri ve saatleri görün
   - Randevu detaylarını girin

5. **Randevularınızı Yönetin**
   - Gelen randevu taleplerini onaylayın/reddedin
   - Takvimde randevularınızı görüntüleyin
   - Kapalı gün/saatlerinizi ayarlayın

### Geliştirici Olarak

#### Gereksinimler
- Flutter SDK (3.9.0+)
- Firebase projesi
- iOS için: Xcode 14.0+, CocoaPods
- Android için: Android Studio, JDK 11+

#### Kurulum

1. **Projeyi klonlayın**
```bash
git clone <repository-url>
cd randeups
```

2. **Bağımlılıkları yükleyin**
```bash
flutter pub get
```

3. **Firebase yapılandırması**
```bash
# Firebase CLI ve FlutterFire CLI yükleyin
npm install -g firebase-tools
dart pub global activate flutterfire_cli

# Firebase'e giriş yapın
firebase login

# Projeyi yapılandırın
flutterfire configure
```

4. **Uygulamayı çalıştırın**
```bash
# iOS
flutter run -d ios

# Android
flutter run -d android

# Web
flutter run -d chrome
```

## 🔥 Firebase Yapılandırması

1. [Firebase Console](https://console.firebase.google.com/)'da yeni proje oluşturun
2. Authentication, Firestore Database ve Storage servislerini etkinleştirin
3. FlutterFire CLI ile yapılandırın:
```bash
flutterfire configure
```

## 🛠️ Teknolojiler

- **Flutter** - Cross-platform uygulama geliştirme
- **Firebase** - Backend servisleri (Auth, Firestore, Storage)
- **Provider** - State management
- **Material Design 3** - Modern UI/UX

## 📁 Proje Yapısı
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

---

**Not**: Bu proje Flutter ve Firebase kullanılarak geliştirilmiştir.
