import 'package:flutter/material.dart';
import '../model/jadwal_dokter.dart';
import '../service/jadwal_dokter_service.dart';
import '../service/pasien_service.dart';
import '../service/pegawai_service.dart';
import '../service/poli_service.dart';
import '../widget/sidebar.dart';
import 'jadwal_dokter_page.dart';
import 'layanan_page.dart';
import 'pasien_page.dart';
import 'pegawai_page.dart';
import 'poli_page.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  static const Color _brand = Color(0xFF42A99D);
  static const Color _brandDark = Color(0xFF237A70);
  static const Color _surface = Color(0xFFF6F9F9);
  static const Color _border = Color(0xFFDDEEEB);
  static const Color _textDark = Color(0xFF1F3633);
  static const Color _textMuted = Color(0xFF5D7673);

  static const List<String> _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  final PoliService _poliService = PoliService();
  final PegawaiService _pegawaiService = PegawaiService();
  final PasienService _pasienService = PasienService();
  final JadwalDokterService _jadwalService = JadwalDokterService();

  bool _isLoading = true;
  bool _isInitialLoad = true;
  bool _jadwalError = false;
  String? _errorMessage;
  DateTime? _lastUpdated;

  int? _poliCount;
  int? _pegawaiCount;
  int? _pasienCount;
  List<JadwalDokter>? _jadwalList;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final failedModules = <String>[];
    int? poliCount;
    int? pegawaiCount;
    int? pasienCount;
    List<JadwalDokter>? jadwalList;
    bool jadwalFailed = false;

    Future<void> loadPoli() async {
      try {
        final data = await _poliService.listData();
        poliCount = data.length;
      } catch (_) {
        failedModules.add('Poli');
      }
    }

    Future<void> loadPegawai() async {
      try {
        final data = await _pegawaiService.listData();
        pegawaiCount = data.length;
      } catch (_) {
        failedModules.add('Pegawai');
      }
    }

    Future<void> loadPasien() async {
      try {
        final data = await _pasienService.listData();
        pasienCount = data.length;
      } catch (_) {
        failedModules.add('Pasien');
      }
    }

    Future<void> loadJadwal() async {
      try {
        final data = await _jadwalService.listData();
        jadwalList = data;
      } catch (_) {
        jadwalFailed = true;
        failedModules.add('Jadwal Dokter');
      }
    }

    await Future.wait([
      loadPoli(),
      loadPegawai(),
      loadPasien(),
      loadJadwal(),
    ]);

    if (!mounted) return;
    setState(() {
      if (poliCount != null) _poliCount = poliCount;
      if (pegawaiCount != null) _pegawaiCount = pegawaiCount;
      if (pasienCount != null) _pasienCount = pasienCount;
      if (jadwalList != null) _jadwalList = jadwalList;
      _jadwalError = jadwalFailed && _jadwalList == null;
      _isLoading = false;
      _isInitialLoad = false;

      if (failedModules.isNotEmpty) {
        _errorMessage =
            'Gagal memuat: ${failedModules.join(', ')}. Periksa koneksi lalu coba lagi.';
      } else {
        _lastUpdated = DateTime.now();
      }
    });
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (mounted) {
      _loadData();
    }
  }

  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String _formatDate(DateTime now) {
    final hari = _namaHari[now.weekday - 1];
    final bulan = _namaBulan[now.month - 1];
    return '$hari, ${now.day} $bulan ${now.year}';
  }

  String _formatClock(DateTime time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatJam(String raw) {
    final trimmed = raw.trim();
    final parts = trimmed.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return trimmed.isEmpty ? '-' : trimmed;
  }

  String _initials(String name) {
    final cleaned = name
        .replaceAll(RegExp(r'\b(dr|drg|prof|sp\.[a-z]+)\b\.?', caseSensitive: false), '')
        .trim();
    final words = cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 'DR';
    if (words.length == 1) {
      return words.first.substring(0, 1).toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  bool _isTodaySchedule(JadwalDokter item, String todayName) {
    return item.hari.toLowerCase().contains(todayName.toLowerCase());
  }

  List<JadwalDokter> _previewActiveSchedules(String todayName) {
    final list = _jadwalList;
    if (list == null) return const [];
    final aktif = list.where((j) => j.aktif).toList();
    aktif.sort((a, b) {
      final aToday = _isTodaySchedule(a, todayName) ? 0 : 1;
      final bToday = _isTodaySchedule(b, todayName) ? 0 : 1;
      if (aToday != bToday) return aToday.compareTo(bToday);
      return a.jamMulai.compareTo(b.jamMulai);
    });
    return aktif.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayName = _namaHari[now.weekday - 1];
    final isSunday = now.weekday == DateTime.sunday;

    final totalJadwal = _jadwalList?.length;
    final aktifCount = _jadwalList?.where((j) => j.aktif).length;
    final nonAktifCount =
        (totalJadwal != null && aktifCount != null) ? totalJadwal - aktifCount : null;
    final previewJadwal = _previewActiveSchedules(todayName);

    return Scaffold(
      backgroundColor: _surface,
      drawer: const Sidebar(activeMenu: 'beranda'),
      appBar: AppBar(
        title: const Text(
          'Beranda',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            onPressed: _isLoading ? null : _loadData,
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: _brandDark,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroCard(
                now: now,
                isSunday: isSunday,
                aktifCount: aktifCount,
                nonAktifCount: nonAktifCount,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                _buildErrorBanner(_errorMessage!),
              ],
              const SizedBox(height: 22),
              _buildSectionHeader(
                title: 'Ringkasan Data',
                trailingText: _lastUpdated != null
                    ? 'Update ${_formatClock(_lastUpdated!)}'
                    : (_isInitialLoad ? 'Memuat...' : null),
              ),
              const SizedBox(height: 12),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 108,
                ),
                children: [
                  _StatCard(
                    title: 'Pasien',
                    value: _isInitialLoad ? '...' : (_pasienCount?.toString() ?? '-'),
                    subtitle: 'Data terdaftar',
                    icon: Icons.people_alt_rounded,
                    iconColor: const Color(0xFF1E88E5),
                    iconBg: const Color(0xFFE8F3FC),
                    onTap: () => _openPage(const PasienPage()),
                  ),
                  _StatCard(
                    title: 'Pegawai',
                    value: _isInitialLoad ? '...' : (_pegawaiCount?.toString() ?? '-'),
                    subtitle: 'Dokter & staf',
                    icon: Icons.badge_rounded,
                    iconColor: const Color(0xFFEF6C00),
                    iconBg: const Color(0xFFFFF3E0),
                    onTap: () => _openPage(const PegawaiPage()),
                  ),
                  _StatCard(
                    title: 'Poli',
                    value: _isInitialLoad ? '...' : (_poliCount?.toString() ?? '-'),
                    subtitle: 'Unit layanan',
                    icon: Icons.medical_services_rounded,
                    iconColor: const Color(0xFF2E7D32),
                    iconBg: const Color(0xFFE8F5E9),
                    onTap: () => _openPage(PoliPage()),
                  ),
                  _StatCard(
                    title: 'Jadwal Dokter',
                    value: _isInitialLoad ? '...' : (totalJadwal?.toString() ?? '-'),
                    subtitle: aktifCount != null && nonAktifCount != null
                        ? '$aktifCount aktif • $nonAktifCount cuti'
                        : 'Status praktik',
                    icon: Icons.schedule_rounded,
                    iconColor: _brandDark,
                    iconBg: const Color(0xFFDDF3F0),
                    onTap: () => _openPage(const JadwalDokterPage()),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(title: 'Menu Utama'),
              const SizedBox(height: 12),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 86,
                ),
                children: [
                  _QuickMenuCard(
                    title: 'Data Poli',
                    subtitle: 'Unit & kategori poli',
                    icon: Icons.medical_services_rounded,
                    accent: const Color(0xFF2E7D32),
                    accentBg: const Color(0xFFE8F5E9),
                    onTap: () => _openPage(PoliPage()),
                  ),
                  _QuickMenuCard(
                    title: 'Data Pegawai',
                    subtitle: 'Dokter & staf klinik',
                    icon: Icons.badge_rounded,
                    accent: const Color(0xFFEF6C00),
                    accentBg: const Color(0xFFFFF3E0),
                    onTap: () => _openPage(const PegawaiPage()),
                  ),
                  _QuickMenuCard(
                    title: 'Data Pasien',
                    subtitle: 'Arsip & identitas pasien',
                    icon: Icons.people_alt_rounded,
                    accent: const Color(0xFF1E88E5),
                    accentBg: const Color(0xFFE8F3FC),
                    onTap: () => _openPage(const PasienPage()),
                  ),
                  _QuickMenuCard(
                    title: 'Jadwal Dokter',
                    subtitle: 'Jam praktik & status',
                    icon: Icons.schedule_rounded,
                    accent: _brandDark,
                    accentBg: const Color(0xFFDDF3F0),
                    onTap: () => _openPage(const JadwalDokterPage()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildLayananBannerCard(),
              const SizedBox(height: 24),
              _buildSectionHeader(
                title: 'Jadwal Dokter Aktif',
                actionLabel: 'Lihat Semua',
                onAction: () => _openPage(const JadwalDokterPage()),
              ),
              const SizedBox(height: 12),
              _buildJadwalPreview(previewJadwal, todayName),
              const SizedBox(height: 22),
              _buildInfoKlinikCard(),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Klinik App • Sistem Manajemen Klinik',
                  style: TextStyle(
                    fontSize: 11,
                    color: _textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard({
    required DateTime now,
    required bool isSunday,
    required int? aktifCount,
    required int? nonAktifCount,
  }) {
    final String statusJadwal;
    if (_isInitialLoad) {
      statusJadwal = 'Menyinkronkan data dari Supabase...';
    } else if (aktifCount != null && nonAktifCount != null) {
      statusJadwal = '$aktifCount jadwal aktif • $nonAktifCount nonaktif/cuti';
    } else {
      statusJadwal = 'Data jadwal belum tersedia';
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_brandDark, _brand],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28237A70),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              top: -28,
              child: Container(
                width: 118,
                height: 118,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x1FFFFFFF),
                ),
              ),
            ),
            Positioned(
              left: -34,
              bottom: -44,
              child: Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x14FFFFFF),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0x66FFFFFF),
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/logo_klinik.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.local_hospital_rounded,
                            color: _brandDark,
                            size: 30,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_greeting(now)}, Admin!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _formatDate(now),
                              style: const TextStyle(
                                color: Color(0xE6FFFFFF),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ringkasan operasional & akses cepat ke data Poli, Pegawai, Pasien, dan Jadwal Dokter.',
                    style: TextStyle(
                      color: Color(0xF0FFFFFF),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeroPill(
                        icon: isSunday
                            ? Icons.event_busy_rounded
                            : Icons.access_time_rounded,
                        text: isSunday
                            ? 'Tutup (Minggu)'
                            : 'Buka 08.00–20.00 WIB',
                      ),
                      _HeroPill(
                        icon: Icons.sync_rounded,
                        text: statusJadwal,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF3C68F)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: Color(0xFFB25A00),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF7A3E00),
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
          TextButton(
            onPressed: _isLoading ? null : _loadData,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFB25A00),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Coba Lagi',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? trailingText,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
        ),
        if (trailingText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF3F0),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              trailingText,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _brandDark,
              ),
            ),
          ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: _brandDark,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLayananBannerCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openPage(const LayananPage()),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 82,
                  height: 62,
                  child: Image.asset(
                    'assets/images/Gemini_Generated.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFDDF3F0),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: _brandDark,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Layanan & Kontak Klinik',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Info pemeriksaan, jam operasional, dan kontak resmi klinik.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: _textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: _brandDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJadwalPreview(List<JadwalDokter> previewJadwal, String todayName) {
    if (_isInitialLoad) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: _brand),
          ),
        ),
      );
    }

    if (_jadwalError) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Column(
          children: [
            const Icon(Icons.cloud_off_rounded, color: _textMuted, size: 28),
            const SizedBox(height: 8),
            const Text(
              'Tidak dapat memuat jadwal dokter.',
              style: TextStyle(fontSize: 13, color: _textDark, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _loadData,
              child: const Text('Muat Ulang'),
            ),
          ],
        ),
      );
    }

    if (previewJadwal.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: const Column(
          children: [
            Icon(Icons.event_available_rounded, color: _brand, size: 30),
            SizedBox(height: 8),
            Text(
              'Belum ada jadwal dokter aktif.',
              style: TextStyle(
                fontSize: 13,
                color: _textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: previewJadwal.map((item) {
        final isToday = _isTodaySchedule(item, todayName);
        final subTitle = item.spesialisasi.trim().isNotEmpty
            ? '${item.spesialisasi} • ${item.poli}'
            : item.poli;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openPage(const JadwalDokterPage()),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFDDF3F0),
                      child: Text(
                        _initials(item.namaDokter),
                        style: const TextStyle(
                          color: _brandDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.namaDokter.isNotEmpty
                                      ? item.namaDokter
                                      : 'Dokter',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: _textDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? const Color(0xFFE8F5E9)
                                      : const Color(0xFFDDF3F0),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isToday ? 'Hari Ini' : 'Aktif',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: isToday
                                        ? const Color(0xFF2E7D32)
                                        : _brandDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              _MetaTag(
                                icon: Icons.access_time_rounded,
                                text:
                                    '${item.hari}, ${_formatJam(item.jamMulai)}–${_formatJam(item.jamSelesai)}',
                              ),
                              _MetaTag(
                                icon: Icons.meeting_room_outlined,
                                text: item.ruangan.trim().isNotEmpty
                                    ? item.ruangan
                                    : '-',
                              ),
                              _MetaTag(
                                icon: Icons.groups_outlined,
                                text: 'Kuota ${item.kuota}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoKlinikCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: Color(0xFFDDF3F0),
            child: Icon(
              Icons.info_outline_rounded,
              color: _brandDark,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi Klinik App',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Terhubung langsung dengan Supabase untuk mengelola Data Poli, Data Pegawai, Data Pasien, dan Jadwal Dokter, dilengkapi halaman Layanan & Kontak.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: _textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x2EFFFFFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDDEEEB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  const Spacer(),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F3633),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F3633),
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF5D7673),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color accentBg;
  final VoidCallback onTap;

  const _QuickMenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.accentBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDDEEEB)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F3633),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF5D7673),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: const Color(0xFF5D7673)),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF5D7673),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}