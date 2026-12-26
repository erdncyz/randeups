// Uygulamayı gerçek cihazda, yerel Firebase emülatörüne karşı baştan sona dener:
//
//   firebase emulators:start --only auth,firestore
//   python3 scripts/seed_emulator.py
//   flutter test integration_test --dart-define=USE_EMULATOR=true -d <cihaz>
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:randeups/config/firebase_config.dart';
import 'package:randeups/main.dart' as app;
import 'package:randeups/providers/session.dart';
import 'package:randeups/screens/create_appointment_screen.dart';
import 'package:randeups/ui/appointment_widgets.dart';
import 'package:randeups/ui/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

const password = 'Deneme123'; // scripts/seed_emulator.py ile aynı

extension Robot on WidgetTester {
  Future<void> settle([int ms = 500]) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> see(Finder f, {int seconds = 20}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (f.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        await shot('HATA');
        final texts = widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .whereType<String>()
            .toList();
        fail('Görünmedi: $f\nEkrandaki metinler: $texts');
      }
      await pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> gone(Finder f) async {
    for (var i = 0; i < 150 && f.evaluate().isNotEmpty; i++) {
      await pump(const Duration(milliseconds: 100));
    }
    expect(f, findsNothing);
  }

  /// Öğe tembel listede henüz oluşmadıysa aşağı kaydırarak bulur.
  Future<void> reveal(Finder f) async {
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
      final lists = find
          .byWidgetPredicate((w) =>
              w is Scrollable &&
              axisDirectionToAxis(w.axisDirection) == Axis.vertical)
          .evaluate()
          .toList()
        ..sort((a, b) => b.size!.height.compareTo(a.size!.height));
      if (lists.isEmpty) break;
      await drag(find.byElementPredicate((e) => e == lists.first),
          const Offset(0, -260),
          warnIfMissed: false);
      await settle(300);
    }
    await see(f);
    await ensureVisible(f.first);
    await settle(300);
  }

  Future<void> hit(Finder f) async {
    // Klavye düğmeyi örtmesin; kapanırken sayfa kaydığı için bekle.
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(800);
    await reveal(f);
    await tap(f.first);
    await settle();
  }

  Future<void> pressText(String s) => hit(find.text(s));
  Future<void> button(String s) => hit(find.widgetWithText(AppButton, s));

  Future<void> fill(String label, String text) async {
    final field = find.byWidgetPredicate(
        (w) => w is AppField && w.label == label,
        description: 'alan "$label"');
    await reveal(field);
    final input =
        find.descendant(of: field, matching: find.byType(EditableText));
    // Cihazın gerçek klavyesi eski metni geri yazabiliyor; tuttuğundan emin ol.
    for (var i = 0; i < 4; i++) {
      await enterText(input, text);
      await settle(400);
      if (widget<EditableText>(input).controller.text == text) return;
      // Test klavyesi kopmuşsa düzenlemeyi doğrudan alana kullanıcı girdisi
      // olarak ver; onChanged ve biçimlendiriciler yine çalışır.
      state<EditableTextState>(input).userUpdateTextEditingValue(
          TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length)),
          SelectionChangedCause.keyboard);
      await settle(400);
      if (widget<EditableText>(input).controller.text == text) return;
    }
    fail('"$label" alanına yazılamadı');
  }

  Future<void> tab(String label) async {
    final bar = find.byType(NavigationBar);
    await see(bar);
    await tap(find.descendant(of: bar, matching: find.text(label)).first);
    await settle(800);
  }

  Future<void> back() async {
    await tap(find.byTooltip('Geri').last);
    await settle();
  }

  /// Dışarıdaki betik bu satırı görünce ekran görüntüsü alır.
  Future<void> shot(String name) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(600);
    // ignore: avoid_print
    print('SHOT:$name');
    await settle(1800);
  }

  Future<void> login(String email, {String pass = password}) async {
    await fill('E-posta', email);
    await fill('Şifre', pass);
    await button('Giriş yap');
  }

  Future<void> logout() async {
    await tab('Profil');
    await hit(find.byTooltip('Ayarlar'));
    await button('Çıkış yap');
    await see(find.text('Çıkış yapılsın mı?'));
    await tap(find.widgetWithText(AppButton, 'Çıkış yap').last);
    await see(find.text('Tekrar hoş geldin'));
    await settle();
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  final stamp = DateTime.now().millisecondsSinceEpoch;
  final personal = 'deniz$stamp@example.com';
  final business = 'kuzey$stamp@example.com';
  final shop = 'Kuzey Berber $stamp';

  testWidgets('kayıttan hesap silmeye tüm akış', (t) async {
    expect(FirebaseConfig.useEmulator, isTrue,
        reason: 'Bu test canlı veride çalıştırılmamalı.');
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('language', 'tr');
    await prefs.setBool('use_system_language', false);
    await prefs.setBool('theme_mode', false);
    await prefs.setBool('use_system_theme', false);

    await app.main();
    await t.settle(2000);
    await FirebaseAuth.instance.signOut(); // önceki denemeden kalan oturum

    // ------------------------------------------------ Karşılama ve doğrulama
    await t.see(find.widgetWithText(AppButton, 'Hesap oluştur'));
    await t.shot('01_karsilama');
    await t.button('Hesap oluştur');
    await t.button('Hesap oluştur');
    await t.see(find.text('En az 2 karakter gir.'));
    await t.shot('02_kayit_hata');

    // ------------------------------------------------ Normal hesap
    await t.fill('Ad soyad', 'Deniz Aksoy');
    await t.fill('E-posta', 'gecersiz');
    await t.fill('E-posta', personal);
    await t.fill('Şifre', password);
    await t.hit(find.byType(Checkbox));
    await t.button('Hesap oluştur');
    await t.see(find.text('Yaklaşan randevun yok'));
    await t.shot('03_ana_sayfa_bos');
    await t.logout();

    // ------------------------------------------------ Giriş hataları
    await t.shot('04_giris');
    await t.login(personal, pass: 'yanlis-sifre');
    await t.see(find.text('E-posta veya şifre hatalı.'));
    await t.shot('05_giris_hata');
    await t.pressText('Şifremi unuttum');
    await t.see(find.text('Şifreni sıfırla'));
    await t.button('Bağlantı gönder');
    await t.gone(find.text('Şifreni sıfırla'));
    await t.settle(4500); // bilgi mesajı alttaki bağlantıyı örtüyor

    // ------------------------------------------------ İşletme hesabı
    await t.pressText('Hesap oluştur');
    await t.pressText('İşletme hesabı');
    await t.fill('İşletme adı', shop);
    await t.fill('Telefon', '05551112233');
    await t.fill('Adres (isteğe bağlı)', 'Moda Cd. 1, Kadıköy');
    await t.shot('06_isletme_kayit');
    await t.fill('E-posta', personal);
    await t.fill('Şifre', password);
    await t.hit(find.byType(Checkbox));
    await t.button('Hesap oluştur');
    await t.see(find.textContaining('zaten'));
    await t.settle(4500);
    await t.fill('E-posta', business);
    await t.button('Hesap oluştur');
    await t.see(find.text('Kurulumu tamamla'));
    await t.shot('07_isletme_bugun');

    await t.pressText('Hizmetlerini ekle');
    await t.button('Hizmet ekle');
    await t.fill('Hizmet adı', 'Saç kesimi');
    await t.fill('Fiyat (₺)', '450');
    await t.hit(find.widgetWithText(PickChip, '45 dk'));
    await t.shot('08_hizmet_formu');
    await t.button('Kaydet');
    await t.see(find.byType(ServiceRow));
    await t.shot('09_hizmetler');
    await t.back();

    await t.pressText('Çalışma saatlerini ayarla');
    await t.shot('10_musaitlik');
    await t.button('Kaydet');
    await t.see(find.text('Kurulumu tamamla'));

    await t.tab('Takvim');
    await t.shot('11_takvim');
    await t.logout();

    // ------------------------------------------------ Keşif, takip, randevu
    await t.login(personal);
    await t.see(find.text('Yaklaşan randevun yok'));
    await t.tab('Keşfet');
    await t.see(find.byType(SearchField));
    await t.settle(1500);
    await t.shot('12_kesfet');
    await t.enterText(find.byType(TextField).last, 'kuzey berber $stamp');
    await t.hit(find.text(shop));
    await t.see(find.widgetWithText(AppButton, 'Randevu al'));
    await t.button('Takip et');
    await t.see(find.text('Takiptesin'));
    await t.shot('13_isletme_profili');
    await t.hit(find.byType(ServiceRow));
    await t.see(find.text('Saat seç'));
    final slot = find.descendant(
        of: find.byType(Wrap), matching: find.text('17:00'));
    await t.hit(find.byWidgetPredicate((w) =>
        w is InkWell && w.onTap != null && w.child is SizedBox &&
        (w.child as SizedBox).height == 46));
    expect(slot, findsAny);
    await t.shot('14_randevu_al');
    await t.hit(find.textContaining('için iste'));
    await t.see(find.text('Onay bekliyor'));
    await t.shot('15_randevu_detay');

    await t.hit(find.byTooltip('Mesaj gönder'));
    await t.see(find.text('Sohbeti başlat'));
    await t.enterText(find.byType(TextField).last, 'Merhaba, 5 dk gecikebilirim.');
    await t.settle(200);
    await t.hit(find.byTooltip('Gönder'));
    await t.see(find.text('Merhaba, 5 dk gecikebilirim.'));
    await t.back();
    await t.back();
    await t.back();
    await t.logout();

    // ------------------------------------------------ İşletme yanıtlar
    await t.login(business);
    await t.see(find.byType(RequestCard));
    await t.shot('16_isletme_talep');
    await t.hit(find.byTooltip('Bildirimler'));
    await t.see(find.text('Yeni randevu talebi'));
    await t.see(find.text('Yeni takipçi'));
    await t.shot('17_bildirimler');
    await t.back();
    await t.button('Onayla');
    await t.gone(find.byType(RequestCard));
    await t.settle(4500);
    await t.tab('Mesajlar');
    await t.shot('18_mesajlar');
    await t.pressText('Deniz Aksoy');
    await t.see(find.text('Merhaba, 5 dk gecikebilirim.'));
    await t.enterText(find.byType(TextField).last, 'Sorun değil, bekliyoruz.');
    await t.settle(200);
    await t.hit(find.byTooltip('Gönder'));
    await t.see(find.text('Sorun değil, bekliyoruz.'));
    await t.shot('19_sohbet');
    await t.back();
    await t.logout();

    // ------------------------------------------------ Müşteri sonucu görür
    await t.login(personal);
    await t.see(find.text('Saç kesimi'));
    await t.shot('20_ana_sayfa_dolu');
    await t.tab('Randevular');
    await t.see(find.byType(AppointmentTile));
    await t.shot('21_randevular');
    await t.hit(find.byType(AppointmentTile));
    await t.see(find.text('Onaylandı'));
    await t.button('Randevuyu iptal et');
    await t.see(find.text('Randevu iptal edilsin mi?'));
    await t.shot('22_iptal_onayi');
    await t.tap(find.widgetWithText(AppButton, 'Randevuyu iptal et').last);
    await t.see(find.text('İptal edildi'));
    await t.back();
    await t.pressText('Geçmiş');
    await t.see(find.byType(AppointmentTile));

    // ------------------------------------------------ Gizli hesap
    await t.tab('Keşfet');
    await t.enterText(find.byType(TextField).last, 'can demir');
    await t.pressText('Kişiler');
    await t.hit(find.text('Can Demir'));
    await t.see(find.text('Bu hesap gizli'));
    if (find.text('Takip et').evaluate().isNotEmpty) {
      await t.button('Takip et');
    }
    await t.see(find.text('İstek gönderildi'));
    await t.shot('23_gizli_profil');
    await t.back();
    await t.logout();
    await t.login('can@example.com');
    await t.hit(find.byTooltip('Bildirimler'));
    await t.see(find.text('Seni takip etmek istiyor'));
    await t.shot('24_takip_istegi');
    // Bu hesap ortak: aynı anda koşan başka bir cihazın isteği de düşebilir.
    for (var i = 0; i < 5; i++) {
      if (find.text('Kabul et').evaluate().isEmpty) break;
      await t.button('Kabul et');
      await t.settle(2500);
    }
    await t.gone(find.text('Kabul et'));
    await t.back();
    await t.logout();

    // ------------------------------------------------ Profil, ayarlar, tema, dil
    await t.login(personal);
    await t.tab('Profil');
    await t.shot('25_profilim');
    await t.button('Profili düzenle');
    await t.fill('Hakkında', 'Kahve ve bisiklet.');
    await t.shot('26_profil_duzenle');
    await t.button('Kaydet');
    await t.see(find.text('Kahve ve bisiklet.'));
    await t.hit(find.byTooltip('Ayarlar'));
    await t.shot('27_ayarlar');
    await t.pressText('Koyu');
    await t.shot('28_ayarlar_koyu');
    await t.pressText('Gizlilik');
    await t.see(find.text('Gizli hesap'));
    await t.pressText('Benden randevu alabilir');
    await t.hit(find.text('Takipçilerim').last);
    await t.see(find.text('Takipçilerim'));
    await t.shot('29_gizlilik_koyu');
    await t.back();
    await t.back();
    await t.tab('Ana sayfa');
    await t.shot('30_ana_sayfa_koyu');
    await t.tab('Keşfet');
    await t.enterText(find.byType(TextField).last, '');
    await t.pressText('İşletmeler');
    await t.shot('31_kesfet_koyu');
    await t.tab('Profil');
    await t.hit(find.byTooltip('Ayarlar'));
    await t.pressText('English');
    await t.see(find.text('Settings'));
    await t.shot('32_ayarlar_ingilizce');
    await t.pressText('Türkçe');
    await t.pressText('Açık');

    // ------------------------------------------------ İşletmeye geçiş
    await t.pressText('İşletme hesabına geç');
    await t.fill('Telefon', '05554445566');
    await t.shot('33_isletmeye_gecis');
    await t.button('İşletme hesabına geç');
    await t.tab('Takvim');
    await t.see(find.text('Bu günde randevu yok.'));

    // ------------------------------------------------ Hesap silme
    // Silinen hesabın ileri randevusu karşı tarafta sahipsiz kalmamalı.
    final session = t.element(find.byType(NavigationBar)).read<Session>();
    final host = (await session.auth.getAllUsers())
        .firstWhere((u) => u.displayName == shop);
    final day = DateTime.now().add(const Duration(days: 2));
    await session.appointmentService.createAppointment(
        receiverId: host.id,
        title: 'Silme denemesi',
        dateTime: DateTime(day.year, day.month, day.day, 12),
        durationMinutes: 45);
    await t.settle(1500);
    await t.tab('Profil');
    await t.hit(find.byTooltip('Ayarlar'));
    await t.pressText('Hesabımı sil');
    await t.fill('Şifreni gir', 'yanlis-sifre');
    await t.button('Hesabımı kalıcı olarak sil');
    await t.see(find.text('Şifre hatalı.'));
    await t.fill('Şifreni gir', password);
    await t.shot('34_hesap_sil');
    await t.button('Hesabımı kalıcı olarak sil');
    await t.see(find.text('Tekrar hoş geldin'));
    await t.settle();
    await t.login(personal);
    await t.see(find.text('E-posta veya şifre hatalı.'));

    await t.login(business);
    await t.tab('Randevular');
    await t.see(find.text('Bekleyen')); // bekleyen talep kalmadı
    await t.pressText('Geçmiş');
    await t.reveal(find.text('Silme denemesi'));
    await t.see(find.text('Silinmiş hesap'));
    await t.shot('35_silinen_musteri');
    // ignore: avoid_print
    print('SHOT:DONE');
  }, timeout: const Timeout(Duration(minutes: 25)));
}
