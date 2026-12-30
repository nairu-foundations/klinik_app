import 'package:flutter/material.dart';
import '../widget/sidebar.dart';
import '../model/poli.dart';
import '../service/poli_service.dart';
import 'poli_item.dart';
import 'poli_form.dart';

class PoliPage extends StatefulWidget {
  const PoliPage({super.key});

  @override
  State<PoliPage> createState() => _PoliPageState();
}

class _PoliPageState extends State<PoliPage> {
  Stream<List<Poli>> getList() async* {
    List<Poli> data = await PoliService().listData();
    yield data;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Sidebar(),
      backgroundColor: const Color(0xffF7FCFB),
      appBar: AppBar(
        title: const Text(
          "Data Poli",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          GestureDetector(
            child: const Icon(
              Icons.add,
              color: Colors.white,
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PoliForm(),
                ),
              );

              setState(() {});
            },
          ),
        ],
        backgroundColor: const Color(0xff76C9BF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder(
        stream: getList(),
        builder: (context, AsyncSnapshot snapshot) {
          if (snapshot.hasError) {
            return Text(snapshot.error.toString());
          }

          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data.isEmpty) {
            return const Center(
              child: Text('Data Kosong'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: snapshot.data.length,
            itemBuilder: (context, index) {
              return PoliItem(
                poli: snapshot.data[index],
                onRefresh: () {
                  setState(() {});
                },
              );
            },
          );
        },
      ),
    );
  }
}
