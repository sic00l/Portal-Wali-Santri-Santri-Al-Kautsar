import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lib/providers/app_state.dart';

void main() {
  group('AppState Tests', () {
    setUp(() {
      // Inisialisasi SharedPreferences dengan nilai mock sebelum setiap test dijalankan
      SharedPreferences.setMockInitialValues({});
    });

    test('Inisialisasi Data Default Harus Benar', () {
      final appState = AppState();

      expect(appState.isAuthenticated, false);
      expect(appState.userRole, 'wali');
      expect(appState.studentName, 'Muhammad Faalih');
      expect(appState.studentNis, '2026081023');
      expect(appState.allAnnouncements.length, 4);
      expect(appState.academicRecords.length, 5);
      expect(appState.scheduleList.length, 8);
    });

    test('Logika Bookmark Harus Berfungsi', () {
      final appState = AppState();
      const announcementId = '1';

      expect(appState.isBookmarked(announcementId), false);
      
      appState.toggleBookmark(announcementId);
      expect(appState.isBookmarked(announcementId), true);
      
      appState.toggleBookmark(announcementId);
      expect(appState.isBookmarked(announcementId), false);
    });

    test('Logika Filter dan Kalkulasi Keuangan', () {
      final appState = AppState();
      
      // Hitung total tagihan belum bayar (INV-2026-001 = Rp 850.000)
      expect(appState.unpaidBillsTotal, 850000);

      // Simulasikan pembayaran invoice
      appState.payInvoice('INV-2026-001');
      
      // Total tagihan belum bayar harusnya 0 sekarang
      expect(appState.unpaidBillsTotal, 0);
    });

    test('Kalkulasi Rata-rata Pelajaran', () {
      final appState = AppState();
      
      // Ambil salah satu nilai (Jurumiyah: midterm=80, finalExam=85)
      final record = appState.academicRecords.firstWhere((rec) => rec.subject.contains('Jurumiyah'));
      
      expect(record.average, 82.5);
      expect(record.letterGrade, 'B');
    });

    test('Simulasi Login Wali Santri Berhasil', () async {
      final appState = AppState();
      
      final results = await appState.login('wali_faalih', 'password123', 'wali');
      
      expect(results, true);
      expect(appState.isAuthenticated, true);
      expect(appState.userRole, 'wali');
      expect(appState.studentName, 'Muhammad Faalih');
    });
  });
}
