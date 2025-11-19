// lib/activity_detail_page.dart

import 'package:flutter/material.dart';
import 'model/activity_model.dart';

class ActivityDetailPage extends StatelessWidget {
  final Activity activity;

  const ActivityDetailPage({
    super.key,
    required this.activity,
  });

  void _confirmDelete(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus Aktivitas'),
        content: Text('Anda yakin ingin menghapus Aktivitas ini "${activity.name}"?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
            ),
            child: const Text('HAPUS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ).then((shouldDelete) {
      if (shouldDelete == true) {
        Navigator.pop(context, true);
      }
    });
  }

  // WIDGET: Structured Terminal Block dengan Ikon Besar (Tidak Berubah)
  Widget _buildTerminalBlock(BuildContext context, String title, String value,
      IconData icon, Color edgeColor) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: edgeColor, width: 3.0),
        boxShadow: [
          BoxShadow(
            color: edgeColor.withAlpha(0x66),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 70,
              padding: const EdgeInsets.all(10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: edgeColor.withAlpha(0x20),
                border: Border(right: BorderSide(color: edgeColor, width: 3.0)),
              ),
              child: Icon(icon, size: 40, color: edgeColor),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title.toUpperCase(),
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // >>> MODIFIKASI: _buildStatusChipSimple untuk kejelasan tulisan <<<
  Widget _buildStatusChipSimple(BuildContext context, bool isCompleted, Color statusColor) {
    // Menggunakan warna onPrimary untuk teks/ikon di atas background solid
    // Ini akan menjadi warna yang kontras, misalnya hitam jika background cerah
    final textIconColor = Theme.of(context).colorScheme.onPrimary;

    final text = isCompleted ? 'MISI SELESAI' : 'AKSI DIBUTUHKAN';
    final icon = isCompleted ? Icons.check_circle_rounded : Icons.warning_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), // Padding sedikit lebih besar
      decoration: BoxDecoration(
        color: statusColor, // Background solid
        borderRadius: BorderRadius.circular(30), // Lebih membulat
        boxShadow: [
          BoxShadow(
            color: statusColor.withAlpha(0xCC),
            blurRadius: 12, // Glow sedikit lebih luas
            offset: const Offset(0, 4), // Shadow sedikit ke bawah
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: textIconColor), // Ikon lebih besar dan kontras
          const SizedBox(width: 10), // Spasi lebih lebar
          Text(
            text,
            style: Theme.of(context).textTheme.titleMedium!.copyWith( // Ukuran teks menjadi titleMedium
                color: textIconColor, // Warna teks kontras
                fontWeight: FontWeight.w900, // Sangat tebal
                letterSpacing: 1.2 // Letter spacing sedikit ditingkatkan
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final isCompleted = activity.isCompleted;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    final pendingColor = Colors.red.shade700;
    final statusColor = isCompleted ? secondaryColor : pendingColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaman Detail Aktivitas'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Nama Aktivitas dan Status
            Container(
              padding: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: primaryColor.withAlpha(0x80), width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.name,
                    style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                        letterSpacing: -0.5
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Chip Status yang Diperjelas
                  _buildStatusChipSimple(context, isCompleted, statusColor),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Kumpulan Detail Rows (Terminal Block Style)
            _buildTerminalBlock(context, 'KATEGORI', activity.category, Icons.label_important_outline_rounded, primaryColor),
            _buildTerminalBlock(context, 'DURASI', '${activity.duration.toStringAsFixed(1)} Jam', Icons.timer_rounded, secondaryColor),
            _buildTerminalBlock(context, 'WAKTU DI BUAT', activity.createdAt.toLocal().toString().substring(0, 16), Icons.calendar_today_rounded, Theme.of(context).colorScheme.tertiary),
            _buildTerminalBlock(
                context,
                'STATUS',
                isCompleted ? 'Selesai' : 'Belum',
                isCompleted ? Icons.verified_rounded : Icons.cancel_outlined,
                statusColor),
            const SizedBox(height: 30),

            // Catatan Log
            Text(
              '// Catatan tambahan',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w900,
                  color: primaryColor),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryColor.withAlpha(0x80), width: 2.0),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withAlpha(0x19),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                child: Text(
                  activity.notes.isEmpty ? '(Tidak ada log tambahan)' : activity.notes,
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontStyle: activity.notes.isEmpty ? FontStyle.italic : FontStyle.normal,
                      color: Theme.of(context).colorScheme.onSurface.withAlpha(0xCC)
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),

            // Tombol HAPUS (Solid Red - Tombol Darurat)
            ElevatedButton.icon(
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete_forever_rounded, color: Colors.black),
              label: const Text('HAPUS AKTIVITAS', style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              style: ElevatedButton.styleFrom(
                backgroundColor: pendingColor,
                padding: const EdgeInsets.symmetric(vertical: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                elevation: 12,
                shadowColor: pendingColor.withAlpha(0xCC),
              ),
            ),
            const SizedBox(height: 16),

            // Tombol KEMBALI (Outline Neon)
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, false),
              icon: Icon(Icons.arrow_back_rounded, color: primaryColor),
              label: Text('KEMBALI KE AKTIVITAS ', style: TextStyle(fontSize: 16, color: primaryColor, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                side: BorderSide(color: primaryColor, width: 2.5),
                elevation: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}