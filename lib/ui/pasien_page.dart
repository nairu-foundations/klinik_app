import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../model/pasien.dart';
import '../service/pasien_service.dart';
import '../widget/sidebar.dart';

const _bulanIndo = <String>[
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

String _formatDateDisplay(String raw) {
  final dt = DateTime.tryParse(raw);
  if (dt == null) return raw;
  final day = dt.day.toString().padLeft(2, '0');
  return '$day ${_bulanIndo[dt.month - 1]} ${dt.year}';
}

String _formatDateApi(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String _cleanPasienError(Object error) {
  final msg = error.toString().replaceFirst('Exception: ', '');
  if (msg.contains('pasien_nomor_rm_key') || msg.contains('duplicate key')) {
    return 'Nomor RM sudah terdaftar. Gunakan Nomor RM lain.';
  }
  return msg;
}

class PasienPage extends StatefulWidget {
  const PasienPage({super.key});

  @override
  State<PasienPage> createState() => _PasienPageState();
}

class _PasienPageState extends State<PasienPage> {
  static const _brand = Color(0xFF42A99D);
  static const _brandDark = Color(0xFF237A70);
  static const _surface = Color(0xFFF7FCFB);
  static const _border = Color(0xFFDDEEEB);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _danger = Color(0xFFC62828);
  static const _dangerBg = Color(0xFFFFEBEE);

  final PasienService _service = PasienService();
  final TextEditingController _searchController = TextEditingController();

  List<Pasien> _pasienList = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _busyIds = {};
  String _searchQuery = '';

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
        _pasienList = data;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final message = _cleanPasienError(e);
      setState(() {
        _isLoading = false;
        if (_pasienList.isEmpty || !silent) {
          _errorMessage = message;
        }
      });
      if (silent && _pasienList.isNotEmpty) {
        _showMessage('Gagal memuat ulang: $message', isError: true);
      }
    }
  }

  List<Pasien> get _filteredPasien {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _pasienList;
    return _pasienList.where((item) {
      return item.nama.toLowerCase().contains(query) ||
          item.nomorRm.toLowerCase().contains(query) ||
          item.nomorTelepon.toLowerCase().contains(query) ||
          item.alamat.toLowerCase().contains(query);
    }).toList();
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

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  String _getInitials(String nama) {
    final parts = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PS';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _openDetail(Pasien item) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PasienDetailSheet(
        pasien: item,
        initials: _getInitials(item.nama),
      ),
    );

    if (!mounted || action == null) return;
    if (action == 'edit') {
      await _openForm(existing: item);
    } else if (action == 'delete') {
      await _confirmDelete(item);
    }
  }

  Future<void> _openForm({Pasien? existing}) async {
    final resultMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PasienFormSheet(
        existing: existing,
        onSubmit: (item) async {
          if (existing == null) {
            final created = await _service.simpan(item);
            if (mounted) {
              setState(() {
                _pasienList.insert(0, created);
                _errorMessage = null;
              });
            }
            return 'Data ${created.nama} berhasil ditambahkan.';
          } else {
            final id = existing.id;
            if (id == null || id.isEmpty) {
              throw Exception('ID pasien tidak valid.');
            }
            final updated = await _service.ubah(item, id);
            if (mounted) {
              final index = _pasienList.indexWhere((e) => e.id == id);
              if (index != -1) {
                setState(() => _pasienList[index] = updated);
              }
            }
            return 'Data ${updated.nama} berhasil diperbarui.';
          }
        },
      ),
    );

    if (!mounted || resultMessage == null) return;
    _showMessage(resultMessage);
  }

  Future<void> _confirmDelete(Pasien item) async {
    final id = item.id;
    if (id == null || id.isEmpty || _busyIds.contains(id)) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Data Pasien?'),
        content: Text('Hapus data ${item.nama} (No. RM: ${item.nomorRm})?'),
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

    setState(() => _busyIds.add(id));
    try {
      await _service.hapus(id);
      if (!mounted) return;
      setState(() => _pasienList.removeWhere((e) => e.id == id));
      _showMessage('Data ${item.nama} dihapus.');
    } catch (e) {
      if (!mounted) return;
      _showMessage(
        'Gagal menghapus data: ${_cleanPasienError(e)}',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPasien;
    final isFiltering = _searchQuery.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: _surface,
      drawer: const Sidebar(activeMenu: 'pasien'),
      appBar: AppBar(
        titleSpacing: 4,
        title: const Text(
          'Data Pasien',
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
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Tambah Pasien',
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
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBannerCard(filtered.length),
                        const SizedBox(height: 14),
                        _buildSearchField(),
                        const SizedBox(height: 16),
                        if (!_isLoading && _errorMessage == null)
                          _buildListHeader(
                            total: _pasienList.length,
                            shown: filtered.length,
                            isFiltering: isFiltering,
                          ),
                      ],
                    ),
                  ),
                ),
                if (_isLoading)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverToBoxAdapter(child: _buildLoadingState()),
                  )
                else if (_errorMessage != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverToBoxAdapter(child: _buildErrorState()),
                  )
                else if (filtered.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverToBoxAdapter(child: _buildEmptyState()),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) =>
                          _buildPasienCard(filtered[index]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerCard(int filteredCount) {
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
              'assets/images/banner_pasien.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: _activeBg,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.people_alt_rounded,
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
                        color: const Color(0xFFE8F3FC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.people_alt_rounded,
                        color: Color(0xFF1E88E5),
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Arsip & Data Pasien',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Kelola identitas, nomor rekam medis, dan kontak pasien.',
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
                        title: 'Total Pasien',
                        value: _isLoading ? '-' : '${_pasienList.length}',
                        icon: Icons.people_alt_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        title: 'Ditampilkan',
                        value: _isLoading ? '-' : '$filteredCount',
                        icon: Icons.groups_rounded,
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
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _activeBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: _brandDark, size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                    height: 1.1,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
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

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 13.5, color: _textDark),
      decoration: InputDecoration(
        hintText: 'Cari nama, No. RM, telepon, atau alamat...',
        hintStyle: const TextStyle(color: _textMuted, fontSize: 13.5),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: _brandDark,
          size: 21,
        ),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                onPressed: _clearSearch,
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

  Widget _buildListHeader({
    required int total,
    required int shown,
    required bool isFiltering,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Text(
            'Daftar Pasien',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const Spacer(),
          if (isFiltering)
            InkWell(
              onTap: _clearSearch,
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
              'Total $total data',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _textMuted,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPasienCard(Pasien item) {
    final isBusy = item.id != null && _busyIds.contains(item.id);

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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isBusy ? null : () => _openDetail(item),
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
                        color: _activeBg,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: const Color(0xFFBCE3DC)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _getInitials(item.nama),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: _brandDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.nama,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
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
                                  Icons.confirmation_number_outlined,
                                  size: 12,
                                  color: _brandDark,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'No. RM: ${item.nomorRm}',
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
                          if (value == 'detail') {
                            _openDetail(item);
                          } else if (value == 'edit') {
                            _openForm(existing: item);
                          } else if (value == 'delete') {
                            _confirmDelete(item);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'detail',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.visibility_outlined,
                                  size: 18,
                                  color: _brandDark,
                                ),
                                SizedBox(width: 8),
                                Text('Detail'),
                              ],
                            ),
                          ),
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
                                Text('Edit Pasien'),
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
                                Text(
                                  'Hapus',
                                  style: TextStyle(color: _danger),
                                ),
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
                      icon: Icons.phone_outlined,
                      iconColor: const Color(0xFF2E7D32),
                      text: item.nomorTelepon,
                    ),
                    _buildInfoPill(
                      icon: Icons.cake_outlined,
                      iconColor: _brandDark,
                      text: _formatDateDisplay(item.tanggalLahir),
                    ),
                    _buildInfoPill(
                      icon: Icons.location_on_outlined,
                      iconColor: const Color(0xFFE53935),
                      text: item.alamat,
                    ),
                  ],
                ),
              ],
            ),
          ),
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
            'Memuat data pasien...',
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
            'Gagal Memuat Data Pasien',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ?? 'Periksa koneksi internet dan konfigurasi API.',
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
    final hasSearch = _searchQuery.trim().isNotEmpty;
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
                    Icons.people_outline_rounded,
                    size: 48,
                    color: _brandDark,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hasSearch ? 'Pasien Tidak Ditemukan' : 'Belum Ada Data Pasien',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasSearch
                ? 'Tidak ada data pasien yang cocok dengan "$_searchQuery".'
                : 'Tambahkan data pasien baru untuk mulai mengelola arsip klinik.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: _textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: hasSearch ? _clearSearch : () => _openForm(),
            style: FilledButton.styleFrom(
              backgroundColor: _brandDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(
              hasSearch ? Icons.filter_alt_off_rounded : Icons.add_rounded,
              size: 18,
            ),
            label: Text(
              hasSearch ? 'Reset Pencarian' : 'Tambah Pasien',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasienDetailSheet extends StatelessWidget {
  final Pasien pasien;
  final String initials;

  const _PasienDetailSheet({
    required this.pasien,
    required this.initials,
  });

  static const _brandDark = Color(0xFF237A70);
  static const _surface = Color(0xFFF7FCFB);
  static const _border = Color(0xFFDDEEEB);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _danger = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          maxWidth: 640,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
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
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _activeBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFBCE3DC)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: _brandDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pasien.nama,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Detail Pasien',
                          style: TextStyle(
                            fontSize: 12,
                            color: _textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: _textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  children: [
                    _detailRow(
                      Icons.confirmation_number_outlined,
                      'Nomor Rekam Medis',
                      pasien.nomorRm,
                    ),
                    const Divider(height: 16, color: _border),
                    _detailRow(
                      Icons.cake_outlined,
                      'Tanggal Lahir',
                      _formatDateDisplay(pasien.tanggalLahir),
                    ),
                    const Divider(height: 16, color: _border),
                    _detailRow(
                      Icons.phone_outlined,
                      'Nomor Telepon',
                      pasien.nomorTelepon,
                    ),
                    const Divider(height: 16, color: _border),
                    _detailRow(
                      Icons.location_on_outlined,
                      'Alamat',
                      pasien.alamat,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context, 'delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _danger,
                        side: const BorderSide(color: _danger),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Hapus'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(context, 'edit'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _brandDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit'),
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

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: _brandDark),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: _textMuted),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PasienFormSheet extends StatefulWidget {
  final Pasien? existing;
  final Future<String> Function(Pasien item) onSubmit;

  const _PasienFormSheet({
    required this.existing,
    required this.onSubmit,
  });

  @override
  State<_PasienFormSheet> createState() => _PasienFormSheetState();
}

class _PasienFormSheetState extends State<_PasienFormSheet> {
  static const _brand = Color(0xFF42A99D);
  static const _brandDark = Color(0xFF237A70);
  static const _border = Color(0xFFDDEEEB);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _danger = Color(0xFFC62828);
  static const _dangerBg = Color(0xFFFFEBEE);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomorRmController;
  late final TextEditingController _namaController;
  late final TextEditingController _teleponController;
  late final TextEditingController _alamatController;

  late DateTime _tanggalLahir;
  bool _isSaving = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nomorRmController = TextEditingController(text: e?.nomorRm ?? '');
    _namaController = TextEditingController(text: e?.nama ?? '');
    _teleponController = TextEditingController(text: e?.nomorTelepon ?? '');
    _alamatController = TextEditingController(text: e?.alamat ?? '');

    final parsed = e != null ? DateTime.tryParse(e.tanggalLahir) : null;
    final now = DateTime.now();
    final minDate = DateTime(1920, 1, 1);
    if (parsed == null) {
      _tanggalLahir = DateTime(2000, 1, 1);
    } else if (parsed.isBefore(minDate)) {
      _tanggalLahir = minDate;
    } else if (parsed.isAfter(now)) {
      _tanggalLahir = now;
    } else {
      _tanggalLahir = parsed;
    }
  }

  @override
  void dispose() {
    _nomorRmController.dispose();
    _namaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir.isAfter(now) ? now : _tanggalLahir,
      firstDate: DateTime(1920, 1, 1),
      lastDate: now,
    );
    if (!mounted || picked == null) return;
    setState(() => _tanggalLahir = picked);
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    final item = Pasien(
      id: widget.existing?.id,
      nomorRm: _nomorRmController.text.trim(),
      nama: _namaController.text.trim(),
      tanggalLahir: _formatDateApi(_tanggalLahir),
      nomorTelepon: _teleponController.text.trim(),
      alamat: _alamatController.text.trim(),
    );

    try {
      final message = await widget.onSubmit(item);
      if (!mounted) return;
      Navigator.pop(context, message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitError = _cleanPasienError(e);
      });
    }
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      alignLabelWithHint: alignLabelWithHint,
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
                                ? Icons.edit_rounded
                                : Icons.person_add_alt_1_rounded,
                            color: _brandDark,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEdit ? 'Edit Pasien' : 'Tambah Pasien',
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
                          icon: const Icon(
                            Icons.close_rounded,
                            color: _textMuted,
                          ),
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
                      controller: _nomorRmController,
                      enabled: !_isSaving,
                      decoration: _inputDecoration(
                        'Nomor RM (cth: RM-003)',
                        Icons.confirmation_number_outlined,
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Nomor RM wajib diisi.'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _namaController,
                      enabled: !_isSaving,
                      decoration: _inputDecoration(
                        'Nama Lengkap',
                        Icons.person_rounded,
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Nama wajib diisi.'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _isSaving ? null : _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: _inputDecoration(
                          'Tanggal Lahir',
                          Icons.cake_outlined,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _formatDateDisplay(
                                  _formatDateApi(_tanggalLahir),
                                ),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: _textDark,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 18,
                              color: _textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _teleponController,
                      enabled: !_isSaving,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+\-\s]'),
                        ),
                      ],
                      decoration: _inputDecoration(
                        'Nomor Telepon',
                        Icons.phone_outlined,
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Nomor telepon wajib diisi.';
                        final digits = RegExp(r'\d').allMatches(text).length;
                        if (digits < 6) return 'Nomor telepon minimal 6 angka.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _alamatController,
                      enabled: !_isSaving,
                      minLines: 2,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _inputDecoration(
                        'Alamat Lengkap',
                        Icons.location_on_outlined,
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Alamat wajib diisi.'
                              : null,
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
                            : (isEdit ? 'Simpan Perubahan' : 'Simpan Pasien'),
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
}