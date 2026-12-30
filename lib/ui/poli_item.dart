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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
      child: Card(
        color: const Color(0xffE0F5F1),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          title: Text(
            poli.namaPoli,
            style: const TextStyle(
              color: Color(0xff34343D),
              fontSize: 16,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: Color(0xff42A99D),
            size: 25,
          ),
        ),
      ),
    );
  }
}
