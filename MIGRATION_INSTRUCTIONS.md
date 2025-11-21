# Auto-Accept Appointments Migration

## Problem
Mevcut kullanıcıların Firebase'deki `autoAcceptAppointments` ayarı `true` olarak kayıtlı. Yeni default değer `false` olmalı.

## Çözüm Seçenekleri

### Seçenek 1: Manuel Güncelleme (En Hızlı)
1. Uygulamayı açın
2. **Ayarlar** → **Randevu Ayarları**'na gidin
3. "Otomatik Kabul" switch'ini kapatın (eğer açıksa)
4. "Kaydet" butonuna basın

Bu, mevcut kullanıcınızın ayarını `false` olarak güncelleyecek.

### Seçenek 2: Firebase Console'dan Toplu Güncelleme
1. Firebase Console'u açın: https://console.firebase.google.com
2. Projenizi seçin
3. **Firestore Database** → **users** koleksiyonuna gidin
4. Her kullanıcı için:
   - Kullanıcı dokümanını açın
   - `appointmentSettings.autoAcceptAppointments` alanını bulun
   - Değeri `false` olarak değiştirin
   - Kaydedin

### Seçenek 3: Programatik Migration (Gelişmiş)
`lib/utils/migration_helper.dart` dosyasını kullanarak:

```dart
import 'package:randeups/utils/migration_helper.dart';

// Uygulamanızın herhangi bir yerinden çağırın
final migrationHelper = MigrationHelper();
await migrationHelper.setAutoAcceptToFalseForAllUsers();
```

## Yeni Kullanıcılar
Yeni kayıt olan kullanıcılar için `autoAcceptAppointments` otomatik olarak `false` olacak.

## Doğrulama
Ayarın doğru şekilde güncellendiğini kontrol etmek için:
1. Uygulamayı yeniden başlatın
2. **Ayarlar** → **Randevu Ayarları**'na gidin
3. "Otomatik Kabul" switch'inin **kapalı** olduğunu görmelisiniz
