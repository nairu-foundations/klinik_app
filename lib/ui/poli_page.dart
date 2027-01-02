import 'package:flutter/material.dart';
import '../model/poli.dart';
import '../service/poli_service.dart';
import '../widget/sidebar.dart';
import 'poli_form.dart';
import 'poli_item.dart';

class PoliPage extends StatefulWidget {
  const PoliPage({super.key});

  @override
  State<PoliPage> createState() => _PoliPageState();
}

class _PoliPageState extends State<PoliPage> {
  static const Color _brand = Color(0xFF42A99D);
  static const Color _brandDark = Color(0xFF237A70);
  static const Color _surface = Color(0xFFF7FCFB);
  static const Color _border = Color(0xFFDDEEEB);
  static const Color _pillBg = Color(0xFFDDF3F0);
  static const Color _textDark = Color(0xFF1F3633);
  static const Color _textMuted = Color(0xFF5D7673);

  final PoliService _poliService = PoliService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Poli>> _poliFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _poliFuture = _poliService.listData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    final future = _poliService.listData();
    if (!mounted) return;
    setState(() {
      _poliFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // Ditangani oleh FutureBuilder agar tampilan error tetap rapi
    }
  }

  Future<void> _openForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PoliForm(),
      ),
    );
    if (mounted) {
      await _refreshData();
    }
  }

  bool _matchesQuery(Poli poli, String query) {
    if (query.isEmpty) return true;
    final json = poli.toJson();
    return json.values.any(
      (value) =>
          value != null && value.toString().toLowerCase().contains(query),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Sidebar(activeMenu: 'poli'),
      backgroundColor: _surface,
      appBar: AppBar(
        title: const Text(
          'Data Poli',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: _brandDark,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Poli',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: _brandDark,
        backgroundColor: Colors.white,
        child: FutureBuilder<List<Poli>>(
          future: _poliFuture,
          builder: (context, snapshot) {
            final allData = snapshot.data ?? const <Poli>[];
            final isInitialLoading =
                snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData;
            final hasError = snapshot.hasError;

            final query = _searchQuery.trim().toLowerCase();
            final filteredData = allData
                .where((item) => _matchesQuery(item, query))
                .toList();

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBannerCard(
                          totalCount: snapshot.hasData ? allData.length : null,
                        ),
                        const SizedBox(height: 14),
                        _buildSearchBar(),
                        const SizedBox(height: 16),
                        if (snapshot.hasData && !hasError)
                          _buildListHeader(
                            total: allData.length,
                            shown: filteredData.length,
                            isFiltering: query.isNotEmpty,
                          ),
                      ],
                    ),
                  ),
                ),
                if (isInitialLoading)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    sliver: SliverToBoxAdapter(
                      child: _buildLoadingState(),
                    ),
                  )
                else if (hasError)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    sliver: SliverToBoxAdapter(
                      child: _buildErrorState(snapshot.error),
                    ),
                  )
                else if (allData.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverToBoxAdapter(
                      child: _buildEmptyState(
                        title: 'Belum Ada Data Poli',
                        message:
                            'Tambahkan unit poli pertama agar siap dipakai pada layanan dan jadwal dokter.',
                        actionLabel: 'Tambah Poli',
                        actionIcon: Icons.add_rounded,
                        onAction: _openForm,
                      ),
                    ),
                  )
                else if (filteredData.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverToBoxAdapter(
                      child: _buildEmptyState(
                        title: 'Poli Tidak Ditemukan',
                        message:
                            'Tidak ada data poli yang cocok dengan "$_searchQuery".',
                        actionLabel: 'Reset Pencarian',
                        actionIcon: Icons.filter_alt_off_rounded,
                        onAction: _clearSearch,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 96),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: PoliItem(
                              poli: filteredData[index],
                              onRefresh: () {
                                _refreshData();
                              },
                            ),
                          );
                        },
                        childCount: filteredData.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBannerCard({required int? totalCount}) {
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
              'assets/images/banner_poli.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: _pillBg,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.local_hospital_rounded,
                    size: 56,
                    color: _brandDark,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _pillBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.medical_services_rounded,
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
                        'Unit & Layanan Poli',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Kelola daftar poli yang tersedia di klinik.',
                        style: TextStyle(
                          fontSize: 12,
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _pillBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    totalCount != null ? '$totalCount Poli' : '...',
                    style: const TextStyle(
                      fontSize: 11.5,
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
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 13.5, color: _textDark),
      decoration: InputDecoration(
        hintText: 'Cari nama poli...',
        hintStyle: const TextStyle(fontSize: 13.5, color: _textMuted),
        prefixIcon: const Icon(Icons.search_rounded, color: _brandDark),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: _clearSearch,
                icon: const Icon(Icons.close_rounded, color: _textMuted),
              )
            : null,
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
            'Daftar Poli',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const Spacer(),
          Text(
            isFiltering ? 'Menampilkan $shown dari $total' : 'Total $total data',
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
            'Memuat data poli...',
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

  Widget _buildErrorState(Object? error) {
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
            backgroundColor: Color(0xFFFFF4E5),
            child: Icon(
              Icons.wifi_off_rounded,
              color: Color(0xFFB25A00),
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gagal Memuat Data Poli',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            error?.toString() ?? 'Terjadi kesalahan koneksi ke Supabase.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: _textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _refreshData,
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

  Widget _buildEmptyState({
    required String title,
    required String message,
    required String actionLabel,
    required IconData actionIcon,
    required VoidCallback onAction,
  }) {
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
                    color: _pillBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.folder_open_rounded,
                    size: 48,
                    color: _brandDark,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: _textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: _brandDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(actionIcon, size: 18),
            label: Text(
              actionLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}