import 'package:flutter/material.dart';
import '../model/poli.dart';
import 'poli_detail.dart';

class PoliItem extends StatelessWidget {
  final Poli poli;
  final VoidCallback onRefresh;

  const PoliItem({
    super.key,
    required this.poli,
    required this.onRefresh,
  });

  static const Color _brandDark = Color(0xFF237A70);
  static const Color _surface = Color(0xFFF7FCFB);
  static const Color _border = Color(0xFFDDEEEB);
  static const Color _textDark = Color(0xFF1F3633);
  static const Color _pillBg = Color(0xFFEBF6F4);

  _PoliVisual _resolveVisual(String namaPoli) {
    final lower = namaPoli.toLowerCase();

    if (lower.contains('gigi')) {
      return const _PoliVisual(
        icon: Icons.sentiment_satisfied_alt_rounded,
        color: Color(0xFF00838F),
        bg: Color(0xFFE0F7FA),
        border: Color(0xFFB2EBF2),
      );
    }
    if (lower.contains('anak')) {
      return const _PoliVisual(
        icon: Icons.child_care_rounded,
        color: Color(0xFFEF6C00),
        bg: Color(0xFFFFF3E0),
        border: Color(0xFFFFE0B2),
      );
    }
    if (lower.contains('kandungan') ||
        lower.contains('obgyn') ||
        lower.contains('kia') ||
        lower.contains('ibu')) {
      return const _PoliVisual(
        icon: Icons.pregnant_woman_rounded,
        color: Color(0xFFD81B60),
        bg: Color(0xFFFCE4EC),
        border: Color(0xFFF8BBD0),
      );
    }
    if (lower.contains('umum')) {
      return const _PoliVisual(
        icon: Icons.local_hospital_rounded,
        color: Color(0xFF2E7D32),
        bg: Color(0xFFE8F5E9),
        border: Color(0xFFC8E6C9),
      );
    }
    if (lower.contains('mata')) {
      return const _PoliVisual(
        icon: Icons.visibility_rounded,
        color: Color(0xFF1E88E5),
        bg: Color(0xFFE8F3FC),
        border: Color(0xFFBBDEFB),
      );
    }
    if (lower.contains('jantung')) {
      return const _PoliVisual(
        icon: Icons.favorite_rounded,
        color: Color(0xFFC62828),
        bg: Color(0xFFFFEBEE),
        border: Color(0xFFFFCDD2),
      );
    }
    if (lower.contains('tht')) {
      return const _PoliVisual(
        icon: Icons.hearing_rounded,
        color: Color(0xFF5E35B1),
        bg: Color(0xFFEDE7F6),
        border: Color(0xFFD1C4E9),
      );
    }
    if (lower.contains('kulit')) {
      return const _PoliVisual(
        icon: Icons.spa_rounded,
        color: Color(0xFF00897B),
        bg: Color(0xFFE0F2F1),
        border: Color(0xFFB2DFDB),
      );
    }
    if (lower.contains('saraf') || lower.contains('syaraf')) {
      return const _PoliVisual(
        icon: Icons.psychology_rounded,
        color: Color(0xFF3949AB),
        bg: Color(0xFFE8EAF6),
        border: Color(0xFFC5CAE9),
      );
    }
    if (lower.contains('dalam')) {
      return const _PoliVisual(
        icon: Icons.monitor_heart_rounded,
        color: _brandDark,
        bg: Color(0xFFDDF3F0),
        border: Color(0xFFBCE3DC),
      );
    }
    if (lower.contains('lab')) {
      return const _PoliVisual(
        icon: Icons.biotech_rounded,
        color: Color(0xFF00796B),
        bg: Color(0xFFE0F2F1),
        border: Color(0xFFB2DFDB),
      );
    }
    if (lower.contains('farmasi') || lower.contains('obat')) {
      return const _PoliVisual(
        icon: Icons.medication_rounded,
        color: Color(0xFF6A1B9A),
        bg: Color(0xFFF3E5F5),
        border: Color(0xFFE1BEE7),
      );
    }

    return const _PoliVisual(
      icon: Icons.medical_services_rounded,
      color: _brandDark,
      bg: Color(0xFFDDF3F0),
      border: Color(0xFFBCE3DC),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visual = _resolveVisual(poli.namaPoli);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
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
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PoliDetail(
                  poli: poli,
                ),
              ),
            );

            if (result == true) {
              onRefresh();
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: visual.bg,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: visual.border),
                  ),
                  child: Icon(
                    visual.icon,
                    color: visual.color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        poli.namaPoli,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _textDark,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: _pillBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.touch_app_outlined,
                              size: 11.5,
                              color: _brandDark,
                            ),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Unit layanan • Detail & kelola',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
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
                const SizedBox(width: 10),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _border),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: _brandDark,
                    size: 20,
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

class _PoliVisual {
  final IconData icon;
  final Color color;
  final Color bg;
  final Color border;

  const _PoliVisual({
    required this.icon,
    required this.color,
    required this.bg,
    required this.border,
  });
}