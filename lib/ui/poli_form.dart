import 'package:flutter/material.dart';
import '../model/poli.dart';
import '../service/poli_service.dart';

class PoliForm extends StatefulWidget {
  const PoliForm({Key? key}) : super(key: key);

  @override
  _PoliFormState createState() => _PoliFormState();
}

class _PoliFormState extends State<PoliForm> {
  final _formKey = GlobalKey<FormState>();
  final _namaPoliCtrl = TextEditingController();

  @override
  void dispose() {
    _namaPoliCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Tambah Poli",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: const Color(0xff76C9BF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _fieldNamaPoli(),
              const SizedBox(height: 20),
              _tombolSimpan(),
            ],
          ),
        ),
      ),
    );
  }

  // Fungsi untuk menampilkan TextField Nama Poli
  _fieldNamaPoli() {
    return TextField(
      controller: _namaPoliCtrl,
      decoration: const InputDecoration(
        labelText: "Nama Poli",

        // WARNA SAAT TEXTFIELD DIKLIK
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: Color(0xffE75A9D),
          ),
        ),

        // WARNA LABEL SAAT TEXTFIELD AKTIF
        floatingLabelStyle: TextStyle(
          color: Color(0xffE75A9D),
        ),
      ),
    );
  }

  // Fungsi untuk menampilkan tombol Simpan
  _tombolSimpan() {
    return ElevatedButton(
      onPressed: () async {
        Poli poli = Poli(
          namaPoli: _namaPoliCtrl.text,
        );

        await PoliService().simpan(poli);

        // Kembali ke halaman Data Poli
        if (!mounted) return;
        Navigator.pop(context);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xff42A99D),
        foregroundColor: Colors.white,
      ),
      child: const Text("Simpan"),
    );
  }
}
