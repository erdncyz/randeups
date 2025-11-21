# Migration Scripts

## migrate_auto_accept_to_false.dart

Bu script, tüm mevcut kullanıcıların `autoAcceptAppointments` ayarını `false` olarak günceller.

### Kullanım

1. Firebase yapılandırmanızın doğru olduğundan emin olun
2. Aşağıdaki komutu çalıştırın:

```bash
dart run scripts/migrate_auto_accept_to_false.dart
```

### Ne Yapar?

- Tüm kullanıcıları Firebase'den çeker
- Her kullanıcının `appointmentSettings.autoAcceptAppointments` değerini `false` yapar
- Zaten `false` olan kullanıcıları atlar
- İşlem sonunda özet rapor gösterir

### Güvenlik

- Script sadece `autoAcceptAppointments` alanını günceller
- Diğer kullanıcı verilerine dokunmaz
- Hata durumunda diğer kullanıcıların güncellemesine devam eder

### Önemli Not

Bu script'i sadece **bir kez** çalıştırmanız yeterlidir. Yeni kullanıcılar için default değer zaten `false` olarak ayarlanmıştır.
