import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../model/jadwal_dokter.dart';
import '../service/jadwal_dokter_service.dart';
import '../widget/sidebar.dart';

class JadwalDokterPage extends StatefulWidget {
  const JadwalDokterPage({super.key});

  @override
  State<JadwalDokterPage> createState() => _JadwalDokterPageState();
}

class _JadwalDokterPageState extends State<JadwalDokterPage> {
  static const _brand = Color(0xFF42A99D);
  static const _brandDark = Color(0xFF237A70);
  static const _surface = Color(0xFFF7FCFB);
  static const _border = Color(0xFFDDEEEB);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _danger = Color(0xFFC62828);
  static const _dangerBg = Color(0xFFFFEBEE);
  static const _warning = Color(0xFFEF6C00);
  static const _warningBg = Color(0xFFFFF3E0);
  static const _success = Color(0xFF2E7D32);
  static const _successBg = Color(0xFFE8F5E9);

  static const _daftarPoli = <String>[
    'Poli Umum',
    'Poli Gigi',
    'Poli Anak',
    'Poli Kandungan',
  ];

  static const _daftarHari = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  final JadwalDokterService _service = JadwalDokterService();
  final TextEditingController _searchController = TextEditingController();

  List<JadwalDokter> _jadwalList = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _busyIds = {};

  String _searchQuery = '';
  String _selectedHari = 'Semua';
  String _selectedPoli = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _loadData({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final data = await _service.listData();
      if (!mounted) return;
      setState(() {
        _jadwalList = data;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final message = _cleanError(e);
      setState(() {
        _isLoading = false;
        if (_jadwalList.isEmpty || !silent) {
          _errorMessage = message;
        }
      });
      if (silent && _jadwalList.isNotEmpty) {
        _showMessage('Gagal memuat ulang: $message', isError: true);
      }
    }
  }

  List<JadwalDokter> get _filteredJadwal {
    final query = _searchQuery.trim().toLowerCase();
    return _jadwalList.where((item) {
      final matchHari = _selectedHari == 'Semua' || item.hari == _selectedHari;
      final matchPoli = _selectedPoli == 'Semua' || item.poli == _selectedPoli;
      final matchSearch = query.isEmpty ||
          item.namaDokter.toLowerCase().contains(query) ||
          item.spesialisasi.toLowerCase().contains(query) ||
          item.poli.toLowerCase().contains(query) ||
          item.hari.toLowerCase().contains(query) ||
          item.ruangan.toLowerCase().contains(query);
      return matchHari && matchPoli && matchSearch;
    }).toList();
  }

  bool get _hasActiveFilter =>
      _searchQuery.trim().isNotEmpty ||
      _selectedHari != 'Semua' ||
      _selectedPoli != 'Semua';

  int get _totalAktif => _jadwalList.where((e) => e.aktif).length;
  int get _totalCuti => _jadwalList.where((e) => !e.aktif).length;

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedHari = 'Semua';
      _selectedPoli = 'Semua';
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? _danger : _textDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Future<void> _toggleStatus(String id) async {
    if (_busyIds.contains(id)) return;
    final index = _jadwalList.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final targetStatus = !_jadwalList[index].aktif;
    setState(() => _busyIds.add(id));

    try {
      final updated = await _service.ubahStatus(id, targetStatus);
      if (!mounted) return;
      final currentIndex = _jadwalList.indexWhere((e) => e.id == id);
      if (currentIndex != -1) {
        setState(() => _jadwalList[currentIndex] = updated);
      }
      _showMessage(
        '${updated.namaDokter} diubah ke status ${updated.aktif ? 'Aktif' : 'Cuti'}.',
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage('Gagal mengubah status: ${_cleanError(e)}', isError: true);
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(id));
      }
    }
  }

  Future<void> _openForm({JadwalDokter? existing}) async {
    final resultMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _JadwalFormSheet(
        existing: existing,
        daftarPoli: _daftarPoli,
        daftarHari: _daftarHari,
        onSubmit: (item) async {
          if (existing == null) {
            final created = await _service.simpan(item);
            if (mounted) {
              setState(() {
                _jadwalList.insert(0, created);
                _errorMessage = null;
              });
            }
            return 'Jadwal ${created.namaDokter} berhasil ditambahkan.';
          } else {
            final updated = await _service.ubah(item, existing.id);
            if (mounted) {
              final index =
                  _jadwalList.indexWhere((e) => e.id == existing.id);
              if (index != -1) {
                setState(() => _jadwalList[index] = updated);
              }
            }
            return 'Jadwal ${updated.namaDokter} berhasil diperbarui.';
          }
        },
      ),
    );

    if (!mounted || resultMessage == null) return;
    _showMessage(resultMessage);
  }

  Future<void> _confirmDelete(JadwalDokter item) async {
    if (_busyIds.contains(item.id)) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Jadwal?'),
        content: Text(
          'Hapus jadwal ${item.namaDokter} (${item.hari}, ${item.jamMulai}–${item.jamSelesai})?',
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || shouldDelete != true) return;

    setState(() => _busyIds.add(item.id));
    try {
      await _service.hapus(item.id);
      if (!mounted) return;
      setState(() {
        _jadwalList.removeWhere((e) => e.id == item.id);
      });
      _showMessage('Jadwal ${item.namaDokter} dihapus.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Gagal menghapus jadwal: ${_cleanError(e)}', isError: true);
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(item.id));
      }
    }
  }

  String _getInitials(String nama) {
    final beforeComma = nama.split(',').first.trim();
    final cleaned = beforeComma
        .replaceFirst(RegExp(r'^(drg?|prof)\.\s*', caseSensitive: false), '')
        .trim();
    final parts =
        cleaned.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'DR';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredJadwal;

    return Scaffold(
      backgroundColor: _surface,
      drawer: const Sidebar(activeMenu: 'jadwal_dokter'),
      appBar: AppBar(
        titleSpacing: 4,
        title: const Text(
          'Jadwal Dokter',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : () => _loadData(),
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: _brandDark,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Jadwal',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            color: _brandDark,
            backgroundColor: Colors.white,
            onRefresh: () => _loadData(silent: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBannerCard(),
                            const SizedBox(height: 14),
                            _buildSearchField(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildFilterSection(
                        label: 'Hari Praktik',
                        items: const ['Semua', ..._daftarHari],
                        selected: _selectedHari,
                        onSelected: (value) =>
                            setState(() => _selectedHari = value),
                      ),
                      const SizedBox(height: 10),
                      _buildFilterSection(
                        label: 'Poli',
                        items: const ['Semua', ..._daftarPoli],
                        selected: _selectedPoli,
                        onSelected: (value) =>
                            setState(() => _selectedPoli = value),
                      ),
                      if (!_isLoading && _errorMessage == null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                          child: _buildListHeader(
                            total: _jadwalList.length,
                            shown: filtered.length,
                          ),
                        )
                      else
                        const SizedBox(height: 12),
                    ],
                  ),
                ),
                if (_isLoading)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    sliver: SliverToBoxAdapter(child: _buildLoadingState()),
                  )
                else if (_errorMessage != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    sliver: SliverToBoxAdapter(child: _buildErrorState()),
                  )
                else if (filtered.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    sliver: SliverToBoxAdapter(child: _buildEmptyState()),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) =>
                          _buildDoctorCard(filtered[index]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14237A70),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.asset(
              'assets/images/banner_jadwal_dokter.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: _activeBg,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.schedule_rounded,
                    size: 56,
                    color: _brandDark,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _activeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.schedule_rounded,
                        color: _brandDark,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jadwal Praktik Dokter',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Atur jam praktik, ruangan, kuota, dan status aktif dokter.',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: 'Total Jadwal',
                        value: _isLoading ? '-' : '${_jadwalList.length}',
                        icon: Icons.calendar_today_rounded,
                        iconColor: _brandDark,
                        iconBg: _activeBg,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        title: 'Aktif',
                        value: _isLoading ? '-' : '$_totalAktif',
                        icon: Icons.check_circle_outline_rounded,
                        iconColor: _success,
                        iconBg: _successBg,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        title: 'Cuti',
                        value: _isLoading ? '-' : '$_totalCuti',
                        icon: Icons.event_busy_rounded,
                        iconColor: _warning,
                        iconBg: _warningBg,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, color: iconColor, size: 14),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: _textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 13.5, color: _textDark),
      decoration: InputDecoration(
        hintText: 'Cari nama dokter, spesialisasi, poli, atau ruangan...',
        hintStyle: const TextStyle(color: _textMuted, fontSize: 13.5),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: _brandDark,
          size: 21,
        ),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                tooltip: 'Hapus pencarian',
                icon: const Icon(
                  Icons.close_rounded,
                  color: _textMuted,
                  size: 18,
                ),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _brand, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFilterSection({
    required String label,
    required List<String> items,
    required String selected,
    required ValueChanged<String> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: _textMuted,
            ),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, index) {
              final item = items[index];
              final isSelected = item == selected;
              return ChoiceChip(
                label: Text(item),
                selected: isSelected,
                showCheckmark: false,
                onSelected: (_) => onSelected(item),
                selectedColor: _brandDark,
                backgroundColor: Colors.white,
                side: BorderSide(color: isSelected ? _brandDark : _border),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : _textDark,
                ),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildListHeader({required int total, required int shown}) {
    return Row(
      children: [
        const Text(
          'Daftar Jadwal',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: _textDark,
          ),
        ),
        const Spacer(),
        if (_hasActiveFilter)
          InkWell(
            onTap: _resetFilters,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                'Reset ($shown/$total)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _brandDark,
                ),
              ),
            ),
          )
        else
          Text(
            'Total $total jadwal',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _textMuted,
            ),
          ),
      ],
    );
  }

  Widget _buildDoctorCard(JadwalDokter item) {
    final statusColor = item.aktif ? _brandDark : _warning;
    final statusBg = item.aktif ? _activeBg : _warningBg;
    final isBusy = _busyIds.contains(item.id);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: item.aktif ? _activeBg : const Color(0xFFECEFF1),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: item.aktif
                          ? const Color(0xFFBCE3DC)
                          : const Color(0xFFD6DCE0),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _getInitials(item.namaDokter),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: item.aktif ? _brandDark : _textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.namaDokter,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 1.5),
                      Text(
                        item.spesialisasi,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _textMuted,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF6F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.medical_services_outlined,
                              size: 12,
                              color: _brandDark,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                item.poli,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: _brandDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isBusy)
                  const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _brandDark,
                      ),
                    ),
                  )
                else
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: _textMuted,
                      size: 20,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _openForm(existing: item);
                      } else if (value == 'delete') {
                        _confirmDelete(item);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_rounded,
                              size: 18,
                              color: _brandDark,
                            ),
                            SizedBox(width: 8),
                            Text('Edit Jadwal'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: _danger,
                            ),
                            SizedBox(width: 8),
                            Text('Hapus', style: TextStyle(color: _danger)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 11),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildInfoPill(
                  icon: Icons.calendar_month_rounded,
                  iconColor: _brandDark,
                  text: '${item.hari} • ${item.jamMulai}–${item.jamSelesai}',
                ),
                _buildInfoPill(
                  icon: Icons.meeting_room_outlined,
                  iconColor: const Color(0xFF1E88E5),
                  text: item.ruangan,
                ),
                _buildInfoPill(
                  icon: Icons.groups_outlined,
                  iconColor: _warning,
                  text: 'Kuota ${item.kuota}',
                ),
              ],
            ),
            const SizedBox(height: 11),
            const Divider(height: 1, color: _border),
            const SizedBox(height: 7),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.aktif
                            ? Icons.check_circle_rounded
                            : Icons.pause_circle_rounded,
                        size: 13.5,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.aktif ? 'Aktif' : 'Cuti',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  item.aktif ? 'Buka' : 'Tutup',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                  ),
                ),
                const SizedBox(width: 2),
                Transform.scale(
                  scale: 0.82,
                  child: Switch(
                    value: item.aktif,
                    onChanged: isBusy ? null : (_) => _toggleStatus(item.id),
                    thumbColor:
                        WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.selected)) {
                        return _brandDark;
                      }
                      return const Color(0xFF7A8E8C);
                    }),
                    trackColor:
                        WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Color(0x5542A99D);
                      }
                      return _dangerBg;
                    }),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPill({
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 5),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: iconColor),
          const SizedBox(width: 4.5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: const Column(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.8,
              color: _brand,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'Memuat jadwal dokter...',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3C68F)),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: _dangerBg,
            child: Icon(
              Icons.cloud_off_rounded,
              size: 26,
              color: _danger,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gagal Memuat Jadwal Dokter',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ?? 'Periksa API key dan koneksi internet.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: _textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _loadData(),
            style: FilledButton.styleFrom(
              backgroundColor: _brandDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/empty_state_klinik.jpg',
              width: 165,
              height: 165,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: _activeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.event_busy_rounded,
                    size: 48,
                    color: _brandDark,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _hasActiveFilter
                ? 'Jadwal Tidak Ditemukan'
                : 'Belum Ada Jadwal Dokter',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _hasActiveFilter
                ? 'Coba ubah kata kunci pencarian atau filter hari dan poli.'
                : 'Tambahkan jadwal praktik dokter baru untuk mulai mengatur layanan.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: _textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _hasActiveFilter ? _resetFilters : () => _openForm(),
            style: FilledButton.styleFrom(
              backgroundColor: _brandDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(
              _hasActiveFilter
                  ? Icons.filter_alt_off_rounded
                  : Icons.add_rounded,
              size: 18,
            ),
            label: Text(
              _hasActiveFilter ? 'Reset Filter' : 'Tambah Jadwal',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _JadwalFormSheet extends StatefulWidget {
  final JadwalDokter? existing;
  final List<String> daftarPoli;
  final List<String> daftarHari;
  final Future<String> Function(JadwalDokter item) onSubmit;

  const _JadwalFormSheet({
    required this.existing,
    required this.daftarPoli,
    required this.daftarHari,
    required this.onSubmit,
  });

  @override
  State<_JadwalFormSheet> createState() => _JadwalFormSheetState();
}

class _JadwalFormSheetState extends State<_JadwalFormSheet> {
  static const _brand = Color(0xFF42A99D);
  static const _brandDark = Color(0xFF237A70);
  static const _border = Color(0xFFDDEEEB);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _danger = Color(0xFFC62828);
  static const _dangerBg = Color(0xFFFFEBEE);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _spesialisasiController;
  late final TextEditingController _ruanganController;
  late final TextEditingController _kuotaController;

  late String _selectedPoli;
  late String _selectedHari;
  late TimeOfDay _jamMulai;
  late TimeOfDay _jamSelesai;
  late bool _aktif;
  String? _timeError;
  String? _submitError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _namaController = TextEditingController(text: e?.namaDokter ?? '');
    _spesialisasiController =
        TextEditingController(text: e?.spesialisasi ?? '');
    _ruanganController = TextEditingController(text: e?.ruangan ?? '');
    _kuotaController =
        TextEditingController(text: e != null ? '${e.kuota}' : '20');

    _selectedPoli = (e != null && widget.daftarPoli.contains(e.poli))
        ? e.poli
        : widget.daftarPoli.first;
    _selectedHari = (e != null && widget.daftarHari.contains(e.hari))
        ? e.hari
        : widget.daftarHari.first;

    _jamMulai = _parseTime(e?.jamMulai, const TimeOfDay(hour: 8, minute: 0));
    _jamSelesai =
        _parseTime(e?.jamSelesai, const TimeOfDay(hour: 12, minute: 0));
    _aktif = e?.aktif ?? true;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _spesialisasiController.dispose();
    _ruanganController.dispose();
    _kuotaController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String? raw, TimeOfDay fallback) {
    if (raw == null || !raw.contains(':')) return fallback;
    final parts = raw.split(':');
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return fallback;
    }
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  int _toMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _jamMulai : _jamSelesai,
    );
    if (!mounted || picked == null) return;

    setState(() {
      if (isStart) {
        _jamMulai = picked;
      } else {
        _jamSelesai = picked;
      }
      _timeError = _toMinutes(_jamSelesai) <= _toMinutes(_jamMulai)
          ? 'Jam selesai harus lebih akhir dari jam mulai.'
          : null;
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final validForm = _formKey.currentState?.validate() ?? false;
    final invalidTime = _toMinutes(_jamSelesai) <= _toMinutes(_jamMulai);

    setState(() {
      _timeError = invalidTime
          ? 'Jam selesai harus lebih akhir dari jam mulai.'
          : null;
      _submitError = null;
    });

    if (!validForm || invalidTime) return;

    setState(() => _isSaving = true);

    final item = JadwalDokter(
      id: widget.existing?.id ?? '',
      namaDokter: _namaController.text.trim(),
      spesialisasi: _spesialisasiController.text.trim(),
      poli: _selectedPoli,
      hari: _selectedHari,
      jamMulai: _formatTime(_jamMulai),
      jamSelesai: _formatTime(_jamSelesai),
      ruangan: _ruanganController.text.trim(),
      kuota: int.parse(_kuotaController.text.trim()),
      aktif: _aktif,
    );

    try {
      final message = await widget.onSubmit(item);
      if (!mounted) return;
      Navigator.pop(context, message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _brandDark, size: 20),
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF7FCFB),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _brand, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _danger, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      canPop: !_isSaving,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: viewInsets),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
              maxWidth: 640,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCFD8D7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _activeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isEdit
                                ? Icons.edit_calendar_rounded
                                : Icons.event_available_rounded,
                            color: _brandDark,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEdit
                                ? 'Edit Jadwal Dokter'
                                : 'Tambah Jadwal Dokter',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed:
                              _isSaving ? null : () => Navigator.pop(context),
                          icon:
                              const Icon(Icons.close_rounded, color: _textMuted),
                        ),
                      ],
                    ),
                    if (_submitError != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _dangerBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _submitError!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: _danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _namaController,
                      enabled: !_isSaving,
                      decoration: _inputDecoration(
                        'Nama Dokter',
                        Icons.person_rounded,
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Nama dokter wajib diisi.'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _spesialisasiController,
                      enabled: !_isSaving,
                      decoration: _inputDecoration(
                        'Spesialisasi',
                        Icons.medical_information_rounded,
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Spesialisasi wajib diisi.'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedPoli,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        'Poli',
                        Icons.medical_services_rounded,
                      ),
                      items: widget.daftarPoli
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _selectedPoli = value);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedHari,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        'Hari Praktik',
                        Icons.calendar_today_rounded,
                      ),
                      items: widget.daftarHari
                          .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                          .toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _selectedHari = value);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimeButton(
                            label: 'Jam Mulai',
                            time: _jamMulai,
                            onTap: _isSaving
                                ? null
                                : () => _pickTime(isStart: true),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTimeButton(
                            label: 'Jam Selesai',
                            time: _jamSelesai,
                            onTap: _isSaving
                                ? null
                                : () => _pickTime(isStart: false),
                          ),
                        ),
                      ],
                    ),
                    if (_timeError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _timeError!,
                        style: const TextStyle(fontSize: 12, color: _danger),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _ruanganController,
                            enabled: !_isSaving,
                            decoration: _inputDecoration(
                              'Ruangan',
                              Icons.meeting_room_outlined,
                            ),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                    ? 'Wajib diisi.'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _kuotaController,
                            enabled: !_isSaving,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _inputDecoration(
                              'Kuota',
                              Icons.groups_rounded,
                            ),
                            validator: (value) {
                              final parsed = int.tryParse(value?.trim() ?? '');
                              if (parsed == null || parsed <= 0) {
                                return 'Min. 1';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FCFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _border),
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Status Aktif',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                        subtitle: Text(
                          _aktif
                              ? 'Jadwal dibuka untuk pendaftaran'
                              : 'Dokter sedang cuti / jadwal tutup',
                          style:
                              const TextStyle(fontSize: 12, color: _textMuted),
                        ),
                        value: _aktif,
                        thumbColor:
                            WidgetStateProperty.resolveWith<Color>((states) {
                          if (states.contains(WidgetState.selected)) {
                            return _brandDark;
                          }
                          return const Color(0xFF7A8E8C);
                        }),
                        trackColor:
                            WidgetStateProperty.resolveWith<Color>((states) {
                          if (states.contains(WidgetState.selected)) {
                            return const Color(0x5542A99D);
                          }
                          return _dangerBg;
                        }),
                        onChanged: _isSaving
                            ? null
                            : (value) => setState(() => _aktif = value),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: _brandDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_rounded),
                      label: Text(
                        _isSaving
                            ? 'Menyimpan...'
                            : (isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeButton({
    required String label,
    required TimeOfDay time,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: _inputDecoration(label, Icons.schedule_rounded),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _formatTime(time),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
        ),
      ),
    );
  }
}