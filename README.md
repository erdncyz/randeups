# Randeups - Modern Randevu ve Takip Uygulaması

Modern ve kullanıcı dostu randevu yönetimi uygulaması.

## Özellikler

### 🔐 Kimlik Doğrulama
- **Email/Şifre ile Kayıt ve Giriş**: Geleneksel email ve şifre ile hesap oluşturma
- **Google ile Giriş**: Google hesabı ile hızlı ve güvenli giriş
- **E-posta Doğrulama**: Normal kayıt olan kullanıcılar için e-posta doğrulama sistemi
- **Profil Yönetimi**: Kullanıcı profil bilgileri ve doğrulama durumu görüntüleme

### 🎨 Kullanıcı Arayüzü
- **Modern Tasarım**: Material Design 3 prensipleri ile modern arayüz
- **Karanlık/Aydınlık Mod**: Kullanıcı tercihine göre tema seçimi
- **Çoklu Dil Desteği**: Türkçe ve İngilizce dil seçenekleri
- **Animasyonlar**: Akıcı geçiş animasyonları ve etkileşimler

### 📅 Randevu Yönetimi
- **Randevu Talepleri**: Kolayca randevu talep etme
- **Takvim Entegrasyonu**: Kişisel takvim yönetimi
- **Bildirim Sistemi**: Randevu ve takipçi bildirimleri

### 👥 Sosyal Özellikler
- **Kullanıcı Profilleri**: Kişiselleştirilmiş profil sayfaları
- **Takip Sistemi**: Kullanıcıları takip etme ve takip edilme
- **İletişim**: Takip edilen kişilerle kolay iletişim

## Kurulum

### Gereksinimler
- Flutter SDK (3.9.0 veya üzeri)
- Dart SDK
- Firebase projesi

### Adımlar
1. Projeyi klonlayın:
```bash
git clone <repository-url>
cd randeups
```

2. Bağımlılıkları yükleyin:
```bash
flutter pub get
```

3. Firebase yapılandırmasını tamamlayın:
   - Firebase Console'da yeni proje oluşturun
   - Authentication'ı etkinleştirin (Email/Password ve Google Sign-In)
   - Firestore Database'i oluşturun
   - Firebase yapılandırma dosyalarını ekleyin

4. Uygulamayı çalıştırın:
```bash
flutter run
```

## Firebase Yapılandırması

### Authentication
- Email/Password provider'ı etkinleştirin
- Google Sign-In provider'ı etkinleştirin
- E-posta doğrulama şablonunu özelleştirin

### Firestore Kuralları
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Kullanım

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

## Teknik Detaylar

### Kullanılan Teknolojiler
- **Flutter**: Cross-platform mobil uygulama geliştirme
- **Firebase**: Backend servisleri (Auth, Firestore, Storage)
- **Provider**: State management
- **Google Sign-In**: Sosyal giriş entegrasyonu

### Mimari
- **Services**: Firebase işlemleri için servis katmanı
- **Providers**: Uygulama durumu yönetimi
- **Models**: Veri modelleri
- **Screens**: Kullanıcı arayüzü ekranları
- **Widgets**: Yeniden kullanılabilir UI bileşenleri

## Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## İletişim

Proje hakkında sorularınız için issue açabilir veya iletişime geçebilirsiniz.
# randeups
