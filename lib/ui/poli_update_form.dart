import 'package:flutter/material.dart';
import '../model/poli.dart';
import '../service/poli_service.dart';

class PoliUpdateForm extends StatefulWidget {
  final Poli poli;

  const PoliUpdateForm({Key? key, required this.poli}) : super(key: key);

  @override
  _PoliUpdateFormState createState() => _PoliUpdateFormState();
}

class _PoliUpdateFormState extends State<PoliUpdateForm> {
  final _formKey = GlobalKey<FormState>();
  final _namaPoliCtrl = TextEditingController();

  // Mengambil data poli berdasarkan ID
  Future<Poli> getData() async {
    Poli data = await PoliService().getById(widget.poli.id.toString());

    if (!mounted) return data;

    setState(() {
      _namaPoliCtrl.text = data.namaPoli;
    });

    return data;
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  void dispose() {
    _namaPoliCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ubah Poli")),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [_fieldNamaPoli(), SizedBox(height: 20), _tombolSimpan()],
          ),
        ),
      ),
    );
  }

  _fieldNamaPoli() {
    return TextField(
      decoration: const InputDecoration(
        labelText: "Nama Poli",
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: Color(0xffE75A9D),
          ),
        ),
        floatingLabelStyle: TextStyle(
          color: Color(0xffE75A9D),
        ),
      ),
      controller: _namaPoliCtrl,
    );
  }

  _tombolSimpan() {
    return ElevatedButton(
        onPressed: () async {
          Poli poli = Poli(namaPoli: _namaPoliCtrl.text);
          String id = widget.poli.id.toString();

          await PoliService().ubah(poli, id).then((value) {
            Navigator.pop(context, true);
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff76C9BF),
          foregroundColor: Colors.white,
        ),
        child: const Text("Simpan Perubahan"));
  }
}
