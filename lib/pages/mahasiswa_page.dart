import 'package:flutter/material.dart';
import '../services/mahasiswa_service.dart';
import '../models/mahasiswa.dart';

void main() {
  runApp(MaterialApp(home: MahasiswaPage()));
}

class MahasiswaPage extends StatefulWidget {
  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final MahasiswaService service = MahasiswaService();

  List<Mahasiswa> data = [];
  int? editingId;

  final TextEditingController namaController = TextEditingController();
  final TextEditingController nimController = TextEditingController();
  final TextEditingController jurusanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final result = await service.getAll();

    setState(() {
      data = result;
    });
  }

  void tambahMahasiswa() async {
    if (namaController.text.isEmpty ||
        nimController.text.isEmpty ||
        jurusanController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field harus diisi')));
      return;
    }

    if (editingId == null) {
      // Create baru
      final mahasiswa = Mahasiswa(
        nama: namaController.text,
        nim: nimController.text,
        jurusan: jurusanController.text,
      );
      await service.tambah(mahasiswa);
    } else {
      // Update data
      final mahasiswa = Mahasiswa(
        id: editingId,
        nama: namaController.text,
        nim: nimController.text,
        jurusan: jurusanController.text,
      );
      await service.update(mahasiswa);
      setState(() {
        editingId = null;
      });
    }

    loadData();

    namaController.clear();
    nimController.clear();
    jurusanController.clear();
  }

  void hapusMahasiswa(int id) async {
    await service.hapus(id);

    loadData();
  }

  void editMahasiswa(Mahasiswa mahasiswa) {
    setState(() {
      editingId = mahasiswa.id;
      namaController.text = mahasiswa.nama;
      nimController.text = mahasiswa.nim;
      jurusanController.text = mahasiswa.jurusan;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Daftar Mahasiswa")),

      body: Padding(
        padding: EdgeInsets.all(16),

        child: Column(
          children: [
            TextField(
              controller: namaController,
              decoration: InputDecoration(labelText: "Nama"),
            ),

            TextField(
              controller: nimController,
              decoration: InputDecoration(labelText: "NIM"),
            ),

            TextField(
              controller: jurusanController,
              decoration: InputDecoration(labelText: "Jurusan"),
            ),

            SizedBox(height: 10),

            ElevatedButton(onPressed: tambahMahasiswa, child: Text("Simpan")),

            SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final mhs = data[index];

                  return ListTile(
                    title: Text(mhs.nama),
                    subtitle: Text("${mhs.nim} - ${mhs.jurusan}"),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit),
                          onPressed: () {
                            editMahasiswa(mhs);
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () {
                            hapusMahasiswa(mhs.id!);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
