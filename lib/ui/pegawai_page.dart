import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../model/pegawai.dart';
import '../service/pegawai_service.dart';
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

String _cleanPegawaiError(Object error) {
  final msg = error.toString().replaceFirst('Exception: ', '');
  if (msg.contains('pegawai_nip_key')) {
    return 'NIP sudah terdaftar. Gunakan NIP lain.';
  }
  if (msg.contains('pegawai_email_key')) {
    return 'Email sudah terdaftar. Gunakan email lain.';
  }
  if (msg.contains('duplicate key')) {
    return 'NIP atau email sudah ada di database.';
  }
  return msg;
}

class PegawaiPage extends StatefulWidget {
  const PegawaiPage({super.key});

  @override
  State<PegawaiPage> createState() => _PegawaiPageState();
}

class _PegawaiPageState extends State<PegawaiPage> {
  static const _brand = Color(0xFF42A99D);
  static const _brandDark = Color(0xFF237A70);
  static const _surface = Color(0xFFF7FCFB);
  static const _border = Color(0xFFDDEEEB);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _danger = Color(0xFFC62828);
  static const _dangerBg = Color(0xFFFFEBEE);

  final PegawaiService _service = PegawaiService();
  final TextEditingController _searchController = TextEditingController();

  List<Pegawai> _pegawaiList = [];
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
        _pegawaiList = data;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final message = _cleanPegawaiError(e);
      setState(() {
        _isLoading = false;
        if (_pegawaiList.isEmpty || !silent) {
          _errorMessage = message;
        }
      });
      if (silent && _pegawaiList.isNotEmpty) {
        _showMessage('Gagal memuat ulang: $message', isError: true);
      }
    }
  }

  List<Pegawai> get _filteredPegawai {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _pegawaiList;
    return _pegawaiList.where((item) {
      return item.nama.toLowerCase().contains(query) ||
          item.nip.toLowerCase().contains(query) ||
          item.email.toLowerCase().contains(query) ||
          item.nomorTelepon.toLowerCase().contains(query);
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
    final beforeComma = nama.split(',').first.trim();
    final cleaned = beforeComma
        .replaceFirst(RegExp(r'^(drg?|prof)\.\s*', caseSensitive: false), '')
        .trim();
    final parts =
        cleaned.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'PG';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _openDetail(Pegawai item) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PegawaiDetailSheet(
        pegawai: item,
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

  Future<void> _openForm({Pegawai? existing}) async {
    final resultMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PegawaiFormSheet(
        existing: existing,
        onSubmit: (item) async {
          if (existing == null) {
            final created = await _service.simpan(item);
            if (mounted) {
              setState(() {
                _pegawaiList.insert(0, created);
                _errorMessage = null;
              });
            }
            return 'Data ${created.nama} berhasil ditambahkan.';
          } else {
            final id = existing.id;
            if (id == null || id.isEmpty) {
              throw Exception('ID pegawai tidak valid.');
            }
            final updated = await _service.ubah(item, id);
            if (mounted) {
              final index = _pegawaiList.indexWhere((e) => e.id == id);
              if (index != -1) {
                setState(() => _pegawaiList[index] = updated);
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

  Future<void> _confirmDelete(Pegawai item) async {
    final id = item.id;
    if (id == null || id.isEmpty || _busyIds.contains(id)) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Data Pegawai?'),
        content: Text('Hapus data ${item.nama} (NIP: ${item.nip})?'),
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
      setState(() => _pegawaiList.removeWhere((e) => e.id == id));
      _showMessage('Data ${item.nama} dihapus.');
    } catch (e) {
      if (!mounted) return;
      _showMessage(
        'Gagal menghapus data: ${_cleanPegawaiError(e)}',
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
    final filtered = _filteredPegawai;
    final isFiltering = _searchQuery.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: _surface,
      drawer: const Sidebar(activeMenu: 'pegawai'),
      appBar: AppBar(
        titleSpacing: 4,
        title: const Text(
          'Data Pegawai',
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
          'Tambah Pegawai',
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
                            total: _pegawaiList.length,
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
                          _buildPegawaiCard(filtered[index]),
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
              'assets/images/banner_pegawai.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: _activeBg,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.groups_rounded,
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
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.badge_rounded,
                        color: Color(0xFFEF6C00),
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tim & Staf Klinik',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Kelola data dokter, perawat, dan staf administrasi.',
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
                        title: 'Total Pegawai',
                        value: _isLoading ? '-' : '${_pegawaiList.length}',
                        icon: Icons.badge_outlined,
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
        hintText: 'Cari nama, NIP, email, atau nomor telepon...',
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
            'Daftar Pegawai',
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

  Widget _buildPegawaiCard(Pegawai item) {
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
                                  Icons.badge_outlined,
                                  size: 12,
                                  color: _brandDark,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'NIP: ${item.nip}',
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
                                Text('Edit Pegawai'),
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
                      icon: Icons.email_outlined,
                      iconColor: const Color(0xFF1E88E5),
                      text: item.email,
                    ),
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
            'Memuat data pegawai...',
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
            'Gagal Memuat Data Pegawai',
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
                    Icons.badge_outlined,
                    size: 48,
                    color: _brandDark,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hasSearch ? 'Pegawai Tidak Ditemukan' : 'Belum Ada Data Pegawai',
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
                ? 'Tidak ada data pegawai yang cocok dengan "$_searchQuery".'
                : 'Tambahkan data dokter, perawat, atau staf klinik baru.',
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
              hasSearch ? 'Reset Pencarian' : 'Tambah Pegawai',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _PegawaiDetailSheet extends StatefulWidget {
  final Pegawai pegawai;
  final String initials;

  const _PegawaiDetailSheet({
    required this.pegawai,
    required this.initials,
  });

  @override
  State<_PegawaiDetailSheet> createState() => _PegawaiDetailSheetState();
}

class _PegawaiDetailSheetState extends State<_PegawaiDetailSheet> {
  static const _brandDark = Color(0xFF237A70);
  static const _surface = Color(0xFFF7FCFB);
  static const _border = Color(0xFFDDEEEB);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _danger = Color(0xFFC62828);

  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.pegawai;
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
                      widget.initials,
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
                          p.nama,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Detail Pegawai',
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
                    _detailRow(Icons.badge_outlined, 'NIP', p.nip),
                    const Divider(height: 16, color: _border),
                    _detailRow(
                      Icons.cake_outlined,
                      'Tanggal Lahir',
                      _formatDateDisplay(p.tanggalLahir),
                    ),
                    const Divider(height: 16, color: _border),
                    _detailRow(
                      Icons.phone_outlined,
                      'Nomor Telepon',
                      p.nomorTelepon,
                    ),
                    const Divider(height: 16, color: _border),
                    _detailRow(Icons.email_outlined, 'Email', p.email),
                    const Divider(height: 16, color: _border),
                    Row(
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: _brandDark,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Password (Demo)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _textMuted,
                                ),
                              ),
                              Text(
                                _showPassword ? p.password : '••••••••',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: _textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: _showPassword ? 'Sembunyikan' : 'Tampilkan',
                          onPressed: () =>
                              setState(() => _showPassword = !_showPassword),
                          icon: Icon(
                            _showPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: _textMuted,
                          ),
                        ),
                      ],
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

class _PegawaiFormSheet extends StatefulWidget {
  final Pegawai? existing;
  final Future<String> Function(Pegawai item) onSubmit;

  const _PegawaiFormSheet({
    required this.existing,
    required this.onSubmit,
  });

  @override
  State<_PegawaiFormSheet> createState() => _PegawaiFormSheetState();
}

class _PegawaiFormSheetState extends State<_PegawaiFormSheet> {
  static const _brand = Color(0xFF42A99D);
  static const _brandDark = Color(0xFF237A70);
  static const _border = Color(0xFFDDEEEB);
  static const _activeBg = Color(0xFFDDF3F0);
  static const _textDark = Color(0xFF1F3633);
  static const _textMuted = Color(0xFF5D7673);
  static const _danger = Color(0xFFC62828);
  static const _dangerBg = Color(0xFFFFEBEE);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nipController;
  late final TextEditingController _namaController;
  late final TextEditingController _teleponController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  late DateTime _tanggalLahir;
  bool _obscurePassword = true;
  bool _isSaving = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nipController = TextEditingController(text: e?.nip ?? '');
    _namaController = TextEditingController(text: e?.nama ?? '');
    _teleponController = TextEditingController(text: e?.nomorTelepon ?? '');
    _emailController = TextEditingController(text: e?.email ?? '');
    _passwordController = TextEditingController(text: e?.password ?? '');

    final parsed = e != null ? DateTime.tryParse(e.tanggalLahir) : null;
    final now = DateTime.now();
    final minDate = DateTime(1940, 1, 1);
    if (parsed == null) {
      _tanggalLahir = DateTime(1995, 1, 1);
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
    _nipController.dispose();
    _namaController.dispose();
    _teleponController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir.isAfter(now) ? now : _tanggalLahir,
      firstDate: DateTime(1940, 1, 1),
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

    final item = Pegawai(
      id: widget.existing?.id,
      nip: _nipController.text.trim(),
      nama: _namaController.text.trim(),
      tanggalLahir: _formatDateApi(_tanggalLahir),
      nomorTelepon: _teleponController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    try {
      final message = await widget.onSubmit(item);
      if (!mounted) return;
      Navigator.pop(context, message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitError = _cleanPegawaiError(e);
      });
    }
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _brandDark, size: 20),
      suffixIcon: suffixIcon,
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
                            isEdit ? 'Edit Pegawai' : 'Tambah Pegawai',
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
                      controller: _nipController,
                      enabled: !_isSaving,
                      decoration: _inputDecoration('NIP', Icons.badge_rounded),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'NIP wajib diisi.'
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
                      controller: _emailController,
                      enabled: !_isSaving,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        'Email',
                        Icons.email_outlined,
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Email wajib diisi.';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(text)) {
                          return 'Format email tidak valid.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      enabled: !_isSaving,
                      obscureText: _obscurePassword,
                      decoration: _inputDecoration(
                        'Password',
                        Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Tampilkan password'
                              : 'Sembunyikan password',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 18,
                            color: _textMuted,
                          ),
                        ),
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Password wajib diisi.'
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
                            : (isEdit ? 'Simpan Perubahan' : 'Simpan Pegawai'),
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