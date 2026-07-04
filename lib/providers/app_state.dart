import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Announcement {
  final String id;
  final String title;
  final String category;
  final String date;
  final String content;
  final String sender;

  Announcement({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.content,
    required this.sender,
  });
}

class GradeRecord {
  final String subject;
  final String type; // Teori, Praktik, Al-Quran
  final int attendance; // percentage
  final double midterm;
  final double finalExam;
  final String notes;

  GradeRecord({
    required this.subject,
    required this.type,
    required this.attendance,
    required this.midterm,
    required this.finalExam,
    required this.notes,
  });

  double get average => (midterm + finalExam) / 2.0;

  String get letterGrade {
    double avg = average;
    if (avg >= 85) return 'A';
    if (avg >= 75) return 'B';
    if (avg >= 60) return 'C';
    if (avg >= 50) return 'D';
    return 'E';
  }
}

class Invoice {
  final String id;
  final String title;
  final String period;
  final int amount;
  final String dueDate;
  bool isPaid;
  final String? paidDate;

  Invoice({
    required this.id,
    required this.title,
    required this.period,
    required this.amount,
    required this.dueDate,
    required this.isPaid,
    this.paidDate,
  });

  Invoice copyWith({bool? isPaid, String? paidDate}) {
    return Invoice(
      id: id,
      title: title,
      period: period,
      amount: amount,
      dueDate: dueDate,
      isPaid: isPaid ?? this.isPaid,
      paidDate: paidDate ?? this.paidDate,
    );
  }
}

class AppState extends ChangeNotifier {
  bool _isAuthenticated = false;
  String _userRole = 'wali'; // wali (parent) or santri (student)
  String _username = '';
  String _studentName = 'Muhammad Faalih';
  String _studentClass = 'Kelas VIII-A (Takhassus)';
  String _studentNis = '2026081023';
  
  List<String> _bookmarkedAnnouncementIds = [];
  List<Invoice> _invoices = [];
  
  bool get isAuthenticated => _isAuthenticated;
  String get userRole => _userRole;
  String get username => _username;
  String get studentName => _studentName;
  String get studentClass => _studentClass;
  String get studentNis => _studentNis;
  List<String> get bookmarkedAnnouncementIds => _bookmarkedAnnouncementIds;
  List<Invoice> get invoices => _invoices;

  AppState() {
    _loadFromPrefs();
    _initializeData();
  }

  // Pre-configured mock announcements
  final List<Announcement> allAnnouncements = [
    Announcement(
      id: '1',
      title: 'Ujian Akhir Semester (UAS) Genap 2026',
      category: 'Akademik',
      date: '04 Juli 2026',
      content: 'Pengumuman kepada seluruh wali santri bahwa UAS Genap akan diselenggarakan mulai tanggal 12 Juli 2026. Mohon untuk memantau persiapan belajar putra-putri di rumah.',
      sender: 'Kesiswaan & Kurikulum',
    ),
    Announcement(
      id: '2',
      title: 'Pengajian Bulanan Kitab Al-Hikam & Silaturahmi Wali Santri',
      category: 'Kegiatan',
      date: '01 Juli 2026',
      content: 'Silaturahmi wali santri beserta pengajian bulanan bersama Pengasuh KH. Ahmad Ridwan Lc., M.A. akan diadakan pada hari Ahad depan pukul 08.00 WIB di Aula Pesantren.',
      sender: 'Sekretariat Ponpes',
    ),
    Announcement(
      id: '3',
      title: 'Pemeliharaan Asrama & Penyemprotan Disinfektan Rutin',
      category: 'Infrastruktur',
      date: '28 Juni 2026',
      content: 'Untuk menjaga kesehatan lingkungan, perihal pemeliharaan asrama putra dan putri akan dilakukan penyemprotan rutin. Seluruh kegiatan belajar tetap mandiri di masjid.',
      sender: 'Divisi Kebersihan & K3',
    ),
    Announcement(
      id: '4',
      title: 'Pendaftaran Ulang & Pembayaran SPP Semester Ganjil',
      category: 'Finansial',
      date: '25 Juni 2026',
      content: 'Rincian pembiayaan ajaran baru semester ganjil dapat dilihat pada menu Keuangan aplikasi. Pembayaran paling lambat dilunasi sebelum tanggal 20 Juli 2026.',
      sender: 'Bendahara Pesantren',
    ),
  ];

  // Pre-configured academic records
  final List<GradeRecord> academicRecords = [
    GradeRecord(
      subject: 'Tahfidz Al-Quran',
      type: 'Al-Quran',
      attendance: 98,
      midterm: 88,
      finalExam: 92,
      notes: 'Kelancaran hafalan juz 29 sangat baik, perlu review juz 28.',
    ),
    GradeRecord(
      subject: 'Kitab Jurumiyah (Nahwu)',
      type: 'Teori',
      attendance: 95,
      midterm: 80,
      finalExam: 85,
      notes: 'Pemahaman i\'rab kalimat berfokus baik, aktif di kelas.',
    ),
    GradeRecord(
      subject: 'Bahasa Arab (Fusha)',
      type: 'Praktik',
      attendance: 92,
      midterm: 78,
      finalExam: 82,
      notes: 'Muhadatsah harian lancar, kosa kata bertambah banyak.',
    ),
    GradeRecord(
      subject: 'Hadits Arba\'in An-Nawawiyah',
      type: 'Teori',
      attendance: 100,
      midterm: 90,
      finalExam: 94,
      notes: 'Hafal 30 hadits pertama dengan sanad lengkap.',
    ),
    GradeRecord(
      subject: 'Aqidah Akhlaq',
      type: 'Teori',
      attendance: 96,
      midterm: 85,
      finalExam: 89,
      notes: 'Penilaian akhlak harian sangat memuaskan, sopan santun terjaga.',
    ),
  ];

  // Activities list
  final List<Map<String, String>> scheduleList = [
    {'time': '04.00 - 05.30', 'activity': 'Shalat Shubuh Berjamaah & Halaqah Subuh'},
    {'time': '05.30 - 06.30', 'activity': 'Mandi pagi, sarapan & persiapan sekolah'},
    {'time': '07.00 - 12.00', 'activity': 'Sekolah Formal (KBM)'},
    {'time': '12.00 - 13.00', 'activity': 'Shalat Zhuhur jamaah & makan siang'},
    {'time': '13.30 - 15.00', 'activity': 'Istirahat siang / tidur siang'},
    {'time': '15.30 - 17.00', 'activity': 'Shalat Ashar jamaah & Halaqah Sore (Tahfidz)'},
    {'time': '18.00 - 19.30', 'activity': 'Shalat Maghrib jamaah, Makan malam & Kajian Kitab'},
    {'time': '19.30 - 21.00', 'activity': 'Shalat Isya jamaah & Belajar mandiri'},
  ];

  void _initializeData() {
    _invoices = [
      Invoice(
        id: 'INV-2026-001',
        title: 'SPP Syahriah & Makan Juli 2026',
        period: 'Juli 2026',
        amount: 850000,
        dueDate: '10 Juli 2026',
        isPaid: false,
      ),
      Invoice(
        id: 'INV-2026-002',
        title: 'Uang Buku & Modul UAS Genap',
        period: 'Semester Genap',
        amount: 250000,
        dueDate: '20 Juni 2026',
        isPaid: true,
        paidDate: '18 Juni 2026 09:12 WIB',
      ),
      Invoice(
        id: 'INV-2026-003',
        title: 'SPP Syahriah & Makan Juni 2026',
        period: 'Juni 2026',
        amount: 850000,
        dueDate: '10 Juni 2026',
        isPaid: true,
        paidDate: '09 Juni 2026 14:35 WIB',
      ),
    ];
  }

  // Load preferences
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('is_authenticated') ?? false;
    _userRole = prefs.getString('user_role') ?? 'wali';
    _username = prefs.getString('username') ?? '';
    _studentName = prefs.getString('student_name') ?? 'Muhammad Faalih';
    _bookmarkedAnnouncementIds = prefs.getStringList('bookmarks') ?? [];
    notifyListeners();
  }

  // Save to preferences
  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', _isAuthenticated);
    await prefs.setString('user_role', _userRole);
    await prefs.setString('username', _username);
    await prefs.setString('student_name', _studentName);
    await prefs.setStringList('bookmarks', _bookmarkedAnnouncementIds);
  }

  // Mock Authentication logic
  Future<bool> login(String username, String password, String role) async {
    // Simulating authentication delay
    await Future.delayed(const Duration(milliseconds: 1000));
    
    // Accept valid format credentials for prototype demo
    if (username.isNotEmpty && password.length >= 6) {
      _isAuthenticated = true;
      _userRole = role;
      _username = username;
      if (role == 'wali') {
        _studentName = 'Muhammad Faalih';
      } else {
        _studentName = username;
      }
      await _saveToPrefs();
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() async {
    _isAuthenticated = false;
    _username = '';
    await _saveToPrefs();
    notifyListeners();
  }

  // Toggle Announcement bookmark
  void toggleBookmark(String announcementId) async {
    if (_bookmarkedAnnouncementIds.contains(announcementId)) {
      _bookmarkedAnnouncementIds.remove(announcementId);
    } else {
      _bookmarkedAnnouncementIds.add(announcementId);
    }
    await _saveToPrefs();
    notifyListeners();
  }

  // Check if bookmarked
  bool isBookmarked(String id) {
    return _bookmarkedAnnouncementIds.contains(id);
  }

  // Pay invoice simulation
  void payInvoice(String id) {
    int index = _invoices.indexWhere((inv) => inv.id == id);
    if (index != -1) {
      final now = DateTime.now();
      final dateString = "${now.day} ${_getIndonesianMonth(now.month)} ${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB";
      _invoices[index] = _invoices[index].copyWith(
        isPaid: true,
        paidDate: dateString,
      );
      notifyListeners();
    }
  }

  int get unpaidBillsTotal {
    return _invoices
        .where((inv) => !inv.isPaid)
        .fold(0, (sum, inv) => sum + inv.amount);
  }

  String _getIndonesianMonth(int m) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    if (m >= 1 && m <= 12) {
      return months[m - 1];
    }
    return '';
  }
}
