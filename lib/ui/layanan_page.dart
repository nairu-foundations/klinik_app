import 'package:flutter/material.dart';
import 'beranda.dart';

class LayananPage extends StatelessWidget {
  const LayananPage({Key? key}) : super(key: key);

  final Color warnaUtama = const Color(0xFF76C9BF);
  final Color warnaGelap = const Color(0xFF42A99D);
  final Color warnaBackground = const Color(0xFFF7FCFB);

  void _handleBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Beranda()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaBackground,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => _handleBack(context),
        ),
        title: const Text(
          'Layanan & Kontak',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF76C9BF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar utama klinik
            Container(
              margin: const EdgeInsets.all(16),
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/Gemini_Generated.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFE0F5F1),
                    child: const Icon(
                      Icons.local_hospital,
                      size: 75,
                      color: Color(0xFF42A99D),
                    ),
                  );
                },
              ),
            ),

            // Banner sambutan
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: warnaUtama,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kesehatan Anda, Prioritas Kami!',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pelayanan Kesehatan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Kami siap membantu menjaga kesehatan '
                    'Anda dengan pelayanan yang ramah, '
                    'nyaman, dan terpercaya.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Layanan Kami
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Layanan Kami',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  layananItem(
                    context,
                    Icons.medical_services,
                    'Pemeriksaan Umum',
                    'Pemeriksaan kesehatan umum untuk '
                        'mengetahui kondisi kesehatan pasien.',
                    warnaGelap,
                  ),
                  layananItem(
                    context,
                    Icons.local_hospital,
                    'Layanan Poli',
                    'Pelayanan kesehatan melalui poli '
                        'sesuai dengan kebutuhan pasien.',
                    const Color(0xFF4CAF50),
                  ),
                  layananItem(
                    context,
                    Icons.health_and_safety,
                    'Konsultasi Kesehatan',
                    'Konsultasi dan informasi kesehatan '
                        'untuk membantu menjaga kondisi tubuh.',
                    const Color(0xFF2196F3),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Jam Operasional
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Jam Operasional',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.07),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE0F5F1),
                        child: Icon(
                          Icons.access_time,
                          color: warnaGelap,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Senin - Sabtu',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '08.00 - 20.00 WIB',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const Divider(height: 25),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFFFF3E0),
                        child: Icon(
                          Icons.event_busy,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Minggu & Hari Libur',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tutup',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Contact Us
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Hubungi Kami',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.07),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  infoItem(
                    Icons.phone,
                    'Telepon',
                    '08xxxxxxxxxx',
                    warnaGelap,
                  ),
                  const Divider(height: 25),
                  infoItem(
                    Icons.email,
                    'Email',
                    'klinikkami@gmail.com',
                    Colors.blue,
                  ),
                  const Divider(height: 25),
                  infoItem(
                    Icons.location_on,
                    'Alamat Klinik',
                    'Alamat Klinik Sehat',
                    Colors.redAccent,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Tombol Hubungi Klinik
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Hubungi Klinik'),
                        content: const Text(
                          'Silakan hubungi klinik melalui '
                          'informasi telepon yang tersedia.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Tutup'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.phone),
                  label: const Text(
                    'Hubungi Klinik',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: warnaUtama,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Footer
            const Center(
              child: Text(
                'Terima kasih telah mempercayai '
                'layanan Klinik Sehat.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  // Widget tombol layanan
  Widget layananItem(
    BuildContext context,
    IconData icon,
    String judul,
    String deskripsi,
    Color warnaIcon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFE0F5F1),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(judul),
              content: Text(deskripsi),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Tutup'),
                ),
              ],
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: warnaIcon.withOpacity(0.12),
                child: Icon(
                  icon,
                  color: warnaIcon,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget informasi kontak
  Widget infoItem(
    IconData icon,
    String judul,
    String isi,
    Color warnaIcon,
  ) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: warnaIcon.withOpacity(0.12),
          child: Icon(
            icon,
            color: warnaIcon,
            size: 21,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isi,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}