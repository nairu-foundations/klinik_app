import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../ui/beranda.dart';
import '../ui/login.dart';
import '../ui/poli_page.dart';
import '../ui/layanan_page.dart';
import '../ui/jadwal_dokter_page.dart';
import '../ui/pegawai_page.dart';
import '../ui/pasien_page.dart';
import '../helpers/user_info.dart';

class _NavItem {
  final String id;
  final String label;
  final IconData icon;
  final String? badgeText;

  const _NavItem({
    required this.id,
    required this.label,
    required this.icon,
    this.badgeText,
  });
}

class Sidebar extends StatelessWidget {
  final String? activeMenu;
  final String userName;
  final String userEmail;
  final String userRole;

  const Sidebar({
    super.key,
    this.activeMenu,
    this.userName = 'Admin',
    this.userEmail = 'admin@admin.com',
    this.userRole = 'Administrator',
  });

  static const _brand = Color(0xFF42A99D);
  static const _brandDark = Color(0xFF237A70);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _activeText = Color(0xFF155E56);
  static const _surface = Color(0xFFF6F9F9);
  static const _border = Color(0xFFDDE7E6);
  static const _danger = Color(0xFFC62828);
  static const _iconInactive = Color(0xFF4A6360);
  static const _textDark = Color(0xFF243836);
  static const _sectionLabelColor = Color(0xFF6B8481);

  static const _mainMenus = <_NavItem>[
    _NavItem(id: 'beranda', label: 'Beranda', icon: Icons.dashboard_rounded),
    _NavItem(
      id: 'antrean',
      label: 'Antrean',
      icon: Icons.confirmation_number_rounded,
      badgeText: 'BARU',
    ),
    _NavItem(
      id: 'janji_temu',
      label: 'Janji Temu',
      icon: Icons.calendar_month_rounded,
      badgeText: 'BARU',
    ),
  ];

  static const _masterMenus = <_NavItem>[
    _NavItem(id: 'poli', label: 'Poli', icon: Icons.medical_services_rounded),
    _NavItem(id: 'pegawai', label: 'Pegawai', icon: Icons.badge_rounded),
    _NavItem(id: 'pasien', label: 'Pasien', icon: Icons.people_alt_rounded),
    _NavItem(
      id: 'jadwal_dokter',
      label: 'Jadwal Dokter',
      icon: Icons.schedule_rounded,
    ),
  ];

  static const _serviceMenus = <_NavItem>[
    _NavItem(
      id: 'layanan',
      label: 'Layanan Klinik',
      icon: Icons.health_and_safety_rounded,
    ),
    _NavItem(
      id: 'rekam_medis',
      label: 'Rekam Medis',
      icon: Icons.assignment_rounded,
      badgeText: 'BARU',
    ),
    _NavItem(
      id: 'resep_obat',
      label: 'Resep & Obat',
      icon: Icons.medication_rounded,
      badgeText: 'BARU',
    ),
    _NavItem(
      id: 'pembayaran',
      label: 'Pembayaran',
      icon: Icons.point_of_sale_rounded,
      badgeText: 'BARU',
    ),
  ];

  static const _systemMenus = <_NavItem>[
    _NavItem(
      id: 'laporan',
      label: 'Laporan',
      icon: Icons.bar_chart_rounded,
      badgeText: 'BARU',
    ),
    _NavItem(
      id: 'pengaturan',
      label: 'Pengaturan',
      icon: Icons.settings_rounded,
    ),
  ];

  void _openMenu(BuildContext context, _NavItem item) {
    final navigator = Navigator.of(context);
    navigator.pop();

    if (activeMenu != null && item.id == activeMenu) return;

    Widget targetPage;
    switch (item.id) {
      case 'beranda':
        targetPage = const Beranda();
        break;
      case 'poli':
        targetPage = PoliPage();
        break;
      case 'layanan':
        targetPage = const LayananPage();
        break;
      case 'jadwal_dokter':
        targetPage = const JadwalDokterPage();
        break;
      case 'pegawai':
        targetPage = const PegawaiPage();
        break;
      case 'pasien':
        targetPage = const PasienPage();
        break;
      default:
        targetPage = FiturSegeraPage(
          activeId: item.id,
          title: item.label,
          icon: item.icon,
          description:
          'Fitur ${item.label} siap dibuat dan dihubungkan ke API klinik.',
        );
    }

    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => targetPage),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Keluar dari Aplikasi?'),
        content: const Text(
          'Sesi admin saat ini akan ditutup dan kamu perlu login kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !navigator.mounted) return;

    await UserInfo().logout();
    if (!navigator.mounted) return;

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => Login()),
          (Route<dynamic> route) => false,
    );

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => Login()),
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final drawerWidth = math.min(screenWidth * 0.82, 304.0);
    final topPadding = MediaQuery.paddingOf(context).top;

    return Drawer(
      width: drawerWidth,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          _buildHeader(context, topPadding),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              children: [
                _buildSectionLabel('MENU UTAMA'),
                ..._mainMenus.map((item) => _buildTile(context, item)),
                const SizedBox(height: 10),
                _buildSectionLabel('DATA MASTER'),
                ..._masterMenus.map((item) => _buildTile(context, item)),
                const SizedBox(height: 10),
                _buildSectionLabel('PELAYANAN & TRANSAKSI'),
                ..._serviceMenus.map((item) => _buildTile(context, item)),
                const SizedBox(height: 10),
                _buildSectionLabel('LAPORAN & SISTEM'),
                ..._systemMenus.map((item) => _buildTile(context, item)),
              ],
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double topPadding) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(topRight: Radius.circular(24)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(18, topPadding + 14, 10, 16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_brandDark, _brand],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -28,
              top: -28,
              child: Container(
                width: 96,
                height: 96,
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
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x14FFFFFF),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0x4DFFFFFF),
                      ),
                      child: const CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.local_hospital_rounded,
                          color: _brandDark,
                          size: 26,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Tutup menu',
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  userEmail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xE0FFFFFF),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0x33FFFFFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    userRole,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: _sectionLabelColor,
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, _NavItem item) {
    final isActive = activeMenu != null && item.id == activeMenu;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isActive ? _activeBg : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openMenu(context, item),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 4,
                  height: isActive ? 22 : 0,
                  decoration: BoxDecoration(
                    color: _brandDark,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(width: isActive ? 8 : 6),
                Icon(
                  item.icon,
                  size: 20,
                  color: isActive ? _brandDark : _iconInactive,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive ? _activeText : _textDark,
                    ),
                  ),
                ),
                if (item.badgeText != null)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive ? _brandDark : const Color(0x1F237A70),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.badgeText!,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isActive ? Colors.white : _brandDark,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 12, bottomPadding + 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Material(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _confirmLogout(context),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout_rounded, color: _danger, size: 20),
                SizedBox(width: 8),
                Text(
                  'Keluar',
                  style: TextStyle(
                    color: _danger,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FiturSegeraPage extends StatelessWidget {
  final String activeId;
  final String title;
  final IconData icon;
  final String description;

  const FiturSegeraPage({
    super.key,
    required this.activeId,
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF42A99D),
        foregroundColor: Colors.white,
      ),
      drawer: Sidebar(activeMenu: activeId),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: const Color(0xFFDDF3F0),
                child: Icon(icon, size: 36, color: const Color(0xFF237A70)),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF243836),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF4A6360)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}