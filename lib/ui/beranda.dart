import 'package:flutter/material.dart';
import '../widget/sidebar.dart';

class Beranda extends StatelessWidget {
  const Beranda({super.key});

  static const Color warnaUtama = Color(0xff76C9BF);
  static const Color warnaBackground = Color(0xffF7FCFB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Sidebar(),
      appBar: AppBar(
        title: const Text(
          "Beranda",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: warnaUtama,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: warnaBackground,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER SAMBUTAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: warnaUtama,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.local_hospital,
                      color: Colors.white,
                      size: 38,
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Selamat Datang Admin!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Sistem Manajemen Klinik",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "Kelola data klinik dengan mudah dan praktis.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // RINGKASAN DATA
              const Text(
                "Ringkasan Data",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: const [
                  _StatCard(
                    title: "Pasien",
                    jumlah: "120",
                    icon: Icons.people,
                    warna: Colors.blue,
                  ),
                  _StatCard(
                    title: "Pegawai",
                    jumlah: "15",
                    icon: Icons.badge,
                    warna: Colors.orange,
                  ),
                  _StatCard(
                    title: "Poli",
                    jumlah: "6",
                    icon: Icons.local_hospital,
                    warna: Colors.green,
                  ),
                  _StatCard(
                    title: "Obat",
                    jumlah: "45",
                    icon: Icons.medication,
                    warna: Colors.purple,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // MENU UTAMA
              const Text(
                "Menu Utama",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.3,
                children: const [
                  _MenuCard(
                    title: "Data Pasien",
                    icon: Icons.people,
                  ),
                  _MenuCard(
                    title: "Data Pegawai",
                    icon: Icons.badge,
                  ),
                  _MenuCard(
                    title: "Data Poli",
                    icon: Icons.local_hospital,
                  ),
                  _MenuCard(
                    title: "Data Obat",
                    icon: Icons.medication,
                  ),
                  _MenuCard(
                    title: "Data Ruangan",
                    icon: Icons.meeting_room,
                  ),
                  _MenuCard(
                    title: "Layanan Klinik",
                    icon: Icons.medical_services,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // INFORMASI KLINIK
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xffE0F5F1),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: warnaUtama,
                          size: 23,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Informasi Klinik",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Aplikasi Klinik merupakan aplikasi "
                      "yang digunakan untuk membantu pengelolaan "
                      "data pasien, pegawai, poli, obat, dan ruangan "
                      "agar lebih mudah dan praktis.",
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Center(
                child: Text(
                  "Sistem Manajemen Klinik",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// KARTU RINGKASAN
class _StatCard extends StatelessWidget {
  final String title;
  final String jumlah;
  final IconData icon;
  final Color warna;

  const _StatCard({
    required this.title,
    required this.jumlah,
    required this.icon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: warna, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jumlah,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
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

// KARTU MENU
class _MenuCard extends StatelessWidget {
  final String title;
  final IconData icon;

  const _MenuCard({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xffE0F5F1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xff76C9BF),
            size: 27,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
