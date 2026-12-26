// App Store görselleri için kurgu verili ekranları gezer:
//
//   firebase emulators:start --only auth,firestore
//   python3 scripts/seed_store.py
//   flutter run -t integration_test/store_shots_test.dart --dart-define=USE_EMULATOR=true -d <cihaz>
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:randeups/config/firebase_config.dart';
import 'package:randeups/main.dart' as app;
import 'package:randeups/screens/create_appointment_screen.dart';
import 'package:randeups/ui/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'full_flow_test.dart' show Robot;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('mağaza görselleri', (t) async {
    expect(FirebaseConfig.useEmulator, isTrue,
        reason: 'Bu çekim canlı veride çalıştırılmamalı.');
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('language', 'tr');
    await prefs.setBool('use_system_language', false);
    await prefs.setBool('theme_mode', false);
    await prefs.setBool('use_system_theme', false);
    await app.main();
    await t.settle(2000);
    await FirebaseAuth.instance.signOut();
    await t.settle(1500);
    if (find.text('Tekrar hoş geldin').evaluate().isEmpty) {
      await t.hit(find.textContaining('Giriş yap'));
    }

    // Geniş ekranda alt menü yerine yan menü var.
    Future<void> menu(String label) async {
      final bar = find.byType(NavigationBar);
      await t.tap(bar.evaluate().isEmpty
          ? find.text(label).first
          : find.descendant(of: bar, matching: find.text(label)).first);
      await t.settle(1200);
    }

    Future<void> out() async {
      await menu('Profil');
      await t.hit(find.byTooltip('Ayarlar'));
      await t.button('Çıkış yap');
      await t.see(find.text('Çıkış yapılsın mı?'));
      await t.tap(find.widgetWithText(AppButton, 'Çıkış yap').last);
      await t.see(find.text('Tekrar hoş geldin'));
      await t.settle();
    }

    // İşletme önce girer; dolu saatleri de bu sırada paylaşılır.
    await t.login('kuafor@example.com');
    await t.see(find.text('Bugünün akışı'));
    await t.settle(1500);
    await t.shot('isletme_bugun');
    await menu('Takvim');
    await t.shot('isletme_takvim');
    await out();

    await t.login('elif@example.com');
    await t.settle(3000);
    await t.shot('ana_sayfa');
    await t.hit(find.byTooltip('Bildirimler'));
    await t.settle(1500);
    await t.shot('bildirimler');
    await t.back();
    await menu('Mesajlar');
    await t.pressText('Mavi Makas');
    await t.settle(1500);
    await t.shot('sohbet');
    await t.back();
    await menu('Keşfet');
    await t.settle(1500);
    await t.shot('kesfet');
    await t.pressText('Selin Koç');
    await t.button('Randevu al');
    await t.fill('Konu', 'Kahve');
    await t.pressText('Pzt');
    await t.settle(1500);
    await t.hit(find.text('11:00'));
    await t.settle(600);
    await t.drag(find.text('11:00'), const Offset(0, 900));
    await t.settle(600);
    await t.shot('kisi_randevu');
    await t.back();
    await t.back();
    await t.drag(find.byIcon(Icons.chevron_right_rounded).first, const Offset(0, 900),
        warnIfMissed: false);
    await t.settle(800);
    await t.pressText('Mavi Makas');
    await t.see(find.byType(ServiceRow));
    await t.settle(1500);
    await t.shot('isletme_profili');
    await t.hit(find.byType(ServiceRow));
    await t.see(find.text('Saat seç'));
    await t.settle(1000);
    await t.pressText('Pzt');
    await t.settle(1500);
    await t.hit(find.text('15:30'));
    await t.settle(600);
    await t.drag(find.text('15:30'), const Offset(0, 170));
    await t.settle(600);
    await t.shot('randevu_al');
    await t.hit(find.textContaining('için iste'));
    await t.see(find.text('Onay bekliyor'));
    await t.settle(1500);
    await t.shot('randevu_istendi');
    await t.back();
    await t.settle(800);
    if (find.byTooltip('Geri').evaluate().isNotEmpty) await t.back();
    await menu('Randevular');
    await t.settle(1000);
    await t.shot('randevular');
    await t.hit(find.text('Diş temizliği'));
    await t.see(find.text('Onaylandı'));
    await t.settle(1500);
    await t.shot('randevu_detay');
    await t.shot('DONE');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
