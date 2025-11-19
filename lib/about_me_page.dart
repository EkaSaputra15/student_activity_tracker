// lib/about_me_page.dart

import 'package:flutter/material.dart';

class AboutMePage extends StatelessWidget {
  const AboutMePage({super.key});

  // Helper Widget untuk baris informasi yang rapi
  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const Text(' :  ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge!
                  .copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Saya'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // FOTO PENGEMBANG
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20.0),
                child: Image.asset(
                  'assets/images/Gemini_Generated_Image_nmbvrxnmbvrxnmbv.png',
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // INFORMASI TUGAS & MATA KULIAH (Menggunakan Card Kustom)
            Card(
              margin: EdgeInsets.zero,
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Tugas & Mata Kuliah',
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                      ),
                    ),
                    const Divider(height: 20, thickness: 2),
                    _buildInfoRow(context, 'Mata Kuliah',
                        'Pemrograman Perangkat Bergerak'),
                    _buildInfoRow(context, 'UTS',
                        'Pemrograman Mobile'),
                    _buildInfoRow(context, 'Dosen Pengampu',
                        'Ahmad Nasukha, S.Hum., M.Si'),
                    _buildInfoRow(context, 'Program Studi', 'Sistem Informasi'),
                    _buildInfoRow(context, 'Tahun Akademik', '2024/2025'),
                    const SizedBox(height: 24),
                    Text(
                      'Kredensial Developer',
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                      ),
                    ),
                    const Divider(height: 20, thickness: 2),
                    _buildInfoRow(
                        context, 'Nama', 'Eka Saputra'),
                    _buildInfoRow(
                        context, 'NIM', '701230018'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Tombol Kembali
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: secondaryColor),
              label: Text('KEMBALI KE DATA SISTEM', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: secondaryColor)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                side: BorderSide(color: secondaryColor, width: 2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}