// lib/feedback_form_page.dart
// Halaman formulir input feedback mahasiswa

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'model/feedback_item.dart';

class FeedbackFormPage extends StatefulWidget {
  final Function(FeedbackItem) onFeedbackAdded;

  const FeedbackFormPage({super.key, required this.onFeedbackAdded});

  @override
  State<FeedbackFormPage> createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _pesanController = TextEditingController();

  String? _fakultasTerpilih;
  final List<String> _fakultasList = [
    'Fakultas Syariah',
    'Fakultas Tarbiyah dan Keguruan',
    'Fakultas Ushuluddin dan Studi Agama',
    'Fakultas Ekonomi dan Bisnis Islam',
    'Fakultas Dakwah',
    'Fakultas Adab dan Humaniora',
    'Fakultas Sains dan Teknologi',
  ];

  final Map<String, bool> _fasilitasMap = {
    'Perpustakaan': false,
    'Laboratorium Komputer': false,
    'Ruang Kelas': false,
    'Masjid': false,
    'Kantin': false,
    'Area Parkir': false,
    'WiFi Kampus': false,
  };

  double _nilaiKepuasan = 3.0;
  String _jenisFeedback = 'Saran';
  bool _setujuSyarat = false;

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _pesanController.dispose();
    super.dispose();
  }

  void _simpanFeedback() {
    if (_formKey.currentState!.validate()) {
      if (!_setujuSyarat) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Perhatian'),
            content: const Text(
              'Anda harus menyetujui syarat dan ketentuan sebelum menyimpan feedback.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      final fasilitasDipilih = _fasilitasMap.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      if (fasilitasDipilih.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal satu fasilitas yang dinilai'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final feedbackItem = FeedbackItem(
        nama: _namaController.text,
        nim: _nimController.text,
        fakultas: _fakultasTerpilih!,
        fasilitasDipilih: fasilitasDipilih,
        nilaiKepuasan: _nilaiKepuasan,
        jenisFeedback: _jenisFeedback,
        pesanTambahan: _pesanController.text.isEmpty ? null : _pesanController.text,
        setujuSyarat: _setujuSyarat,
      );

      widget.onFeedbackAdded(feedbackItem);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback berhasil disimpan!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Feedback Mahasiswa'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nama Mahasiswa
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Mahasiswa',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // NIM
            TextFormField(
              controller: _nimController,
              decoration: const InputDecoration(
                labelText: 'NIM',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'NIM wajib diisi';
                }
                if (value.length < 8) {
                  return 'NIM minimal 8 digit';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Fakultas
            DropdownButtonFormField<String>(
              value: _fakultasTerpilih,
              decoration: const InputDecoration(
                labelText: 'Fakultas',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.school),
              ),
              items: _fakultasList.map((fakultas) {
                return DropdownMenuItem(
                  value: fakultas,
                  child: Text(fakultas),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _fakultasTerpilih = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Pilih fakultas Anda';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Fasilitas yang Dinilai
            const Text(
              'Fasilitas yang Dinilai:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._fasilitasMap.keys.map((fasilitas) {
              return CheckboxListTile(
                title: Text(fasilitas),
                value: _fasilitasMap[fasilitas],
                onChanged: (value) {
                  setState(() {
                    _fasilitasMap[fasilitas] = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),
            const SizedBox(height: 24),

            // Nilai Kepuasan
            const Text(
              'Nilai Kepuasan:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                const Text('1'),
                Expanded(
                  child: Slider(
                    value: _nilaiKepuasan,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: _nilaiKepuasan.toStringAsFixed(0),
                    onChanged: (value) {
                      setState(() {
                        _nilaiKepuasan = value;
                      });
                    },
                  ),
                ),
                const Text('5'),
              ],
            ),
            Center(
              child: Text(
                'Nilai: ${_nilaiKepuasan.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Jenis Feedback
            const Text(
              'Jenis Feedback:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            RadioListTile<String>(
              title: const Text('Saran'),
              value: 'Saran',
              groupValue: _jenisFeedback,
              onChanged: (value) {
                setState(() {
                  _jenisFeedback = value!;
                });
              },
            ),
            RadioListTile<String>(
              title: const Text('Keluhan'),
              value: 'Keluhan',
              groupValue: _jenisFeedback,
              onChanged: (value) {
                setState(() {
                  _jenisFeedback = value!;
                });
              },
            ),
            RadioListTile<String>(
              title: const Text('Apresiasi'),
              value: 'Apresiasi',
              groupValue: _jenisFeedback,
              onChanged: (value) {
                setState(() {
                  _jenisFeedback = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Pesan Tambahan
            TextFormField(
              controller: _pesanController,
              decoration: const InputDecoration(
                labelText: 'Pesan Tambahan (Opsional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),

            // Switch Syarat dan Ketentuan
            SwitchListTile(
              title: const Text('Saya setuju dengan syarat dan ketentuan'),
              value: _setujuSyarat,
              onChanged: (value) {
                setState(() {
                  _setujuSyarat = value;
                });
              },
            ),
            const SizedBox(height: 24),

            // Tombol Simpan
            ElevatedButton(
              onPressed: _simpanFeedback,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Simpan Feedback',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}