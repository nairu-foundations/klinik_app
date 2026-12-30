import 'package:flutter/material.dart';
import '../service/poli_service.dart';
import 'poli_update_form.dart';
import 'poli_page.dart';
import '../model/poli.dart';

class PoliDetail extends StatefulWidget {
  final Poli poli;

  const PoliDetail({super.key, required this.poli});

  @override
  State<PoliDetail> createState() => _PoliDetailState();
}

class _PoliDetailState extends State<PoliDetail> {
  bool _dataBerubah = false;

  // Mengambil data poli berdasarkan ID
  Stream<Poli> getData() async* {
    Poli data = await PoliService().getById(widget.poli.id.toString());
    yield data;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _dataBerubah);
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xffF7FCFB),
        appBar: AppBar(
          title: const Text(
            "Detail Poli",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: const Color(0xff76C9BF),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: StreamBuilder(
          stream: getData(),
          builder: (context, AsyncSnapshot snapshot) {
            if (snapshot.hasError) {
              return Text(snapshot.error.toString());
            }

            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (!snapshot.hasData) {
              return const Text('Data Tidak Ditemukan');
            }

            return Column(
              children: [
                const SizedBox(height: 25),
                Text(
                  "Nama Poli : ${snapshot.data.namaPoli}",
                  style: const TextStyle(
                    fontSize: 20,
                    color: Color(0xff34343D),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _tombolUbah(),
                    _tombolHapus(),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  _tombolUbah() {
    return StreamBuilder(
      stream: getData(),
      builder: (context, AsyncSnapshot snapshot) => ElevatedButton(
        onPressed: !snapshot.hasData
            ? null
            : () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PoliUpdateForm(poli: snapshot.data),
                  ),
                );

                if (result == true) {
                  _dataBerubah = true;
                  setState(() {});
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff31877c),
          foregroundColor: const Color(0xffffffff),
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text("Ubah"),
      ),
    );
  }

  _tombolHapus() {
    return ElevatedButton(
      onPressed: () {
        AlertDialog alertDialog = AlertDialog(
          content: const Text("Yakin ingin menghapus data ini?"),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            // Tombol ya
            StreamBuilder(
              stream: getData(),
              builder: (context, AsyncSnapshot snapshot) => ElevatedButton(
                onPressed: !snapshot.hasData
                    ? null
                    : () async {
                        await PoliService().hapus(snapshot.data).then((value) {
                          Navigator.pop(context);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PoliPage(),
                            ),
                          );
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffe45252),
                  foregroundColor: Colors.white,
                ),
                child: const Text("YA"),
              ),
            ),

            // Tombol batal
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff31877c),
                foregroundColor: Colors.white,
              ),
              child: const Text("Tidak"),
            ),
          ],
        );

        showDialog(
          context: context,
          builder: (context) => alertDialog,
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xffe45252),
        foregroundColor: const Color(0xffffffff),
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: const Text("Hapus"),
    );
  }
}
