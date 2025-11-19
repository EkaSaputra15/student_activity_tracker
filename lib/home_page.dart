// lib/home_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'model/activity_model.dart';
import 'activity_detail_page.dart';
import 'search_delegate.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // [MODIFIKASI] Fungsi _getCategoryIcon untuk menyesuaikan ikon dengan kategori
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Belajar': return Icons.book_rounded;
      case 'Ibadah': return Icons.mosque_rounded; //
      case 'Olahraga': return Icons.fitness_center_rounded;
      case 'Hiburan': return Icons.videogame_asset_rounded;
      default: return Icons.category_rounded;
    }
  }

  // [MODIFIKASI] FUNGSI _buildThemeToggle
  Widget _buildThemeToggle(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context, listen: false);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return PopupMenuButton<ThemeMode>(
      icon: Icon(Icons.design_services_rounded, color: primaryColor),
      onSelected: (ThemeMode result) => themeNotifier.setThemeMode(result),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<ThemeMode>>[
        // Menambahkan Mode Sistem dan membuat teks lebih futuristik
        const PopupMenuItem<ThemeMode>(
            value: ThemeMode.light, child: Text('Mode Cerah (Light)')),
        const PopupMenuItem<ThemeMode>(
            value: ThemeMode.dark, child: Text('Mode Gelap (Dark)')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final activityNotifier = Provider.of<ActivityNotifier>(context);
    final activities = activityNotifier.activities;
    final isLoading = activityNotifier.isLoading;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    final errorColor = Theme.of(context).colorScheme.error; // Warna Merah untuk Pending

    void toggleStatus(Activity activity) async {
      final newStatus = !activity.isCompleted; // Status yang akan datang
      // Menggunakan ID atau properti unik untuk toggle
      await activityNotifier.toggleActivityStatus(activity);

      if(context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            // DIUBAH: Pesan SnackBar menggunakan Bahasa Indonesia
              content: Text(newStatus
                  ? 'Misi Selesai. Data Diperbarui! ✅'
                  : 'Misi Di Nonaktifkan. Status: BELUM! ❌')),
        );
      }
    }

    void deleteActivity(Activity activity) async {
      final undoActivity = activity;
      await activityNotifier.deleteActivity(activity);

      if(context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${activity.name} Berhasil Dihapus Dari Daftar Aktifitas.'),
            action: SnackBarAction(
              label: 'BATALKAN', // DIUBAH: UNDO
              onPressed: () {
                activityNotifier.addActivity(undoActivity);
              },
            ),
          ),
        );
      }
    }

    if (isLoading) {
      return Center(child: CircularProgressIndicator(color: primaryColor));
    }

    return Scaffold(
      appBar: AppBar(
        // [FINAL] Menambahkan _buildThemeToggle di bagian leading (kiri)
        leading: _buildThemeToggle(context),
        title: const Text('Student Activity Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ActivitySearchDelegate(activities),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: activities.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.terminal_rounded,
                  size: 100,
                  color: primaryColor.withAlpha(0xCC)), // withOpacity(0.8) -> withAlpha(0xCC)
              const SizedBox(height: 32),
              Text('Belum Ada Aktifitas. Buat Aktifitas Baru Sekarang!',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: activities.length,
        itemBuilder: (context, index) {
          final activity = activities[index];

          final isCompleted = activity.isCompleted;
          // Warna status: Neon Green untuk Selesai, Merah untuk Tertunda
          final statusColor = isCompleted ? secondaryColor : errorColor;
          final iconColor = primaryColor; // Warna ikon tetap Electric Cyan
          // DIUBAH: Label status dalam Bahasa Indonesia
          final statusLabel = isCompleted ? 'SELESAI' : 'BELUM';

          return Container(
            margin: const EdgeInsets.only(bottom: 18.0),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(20.0),
              // Border Neon Kuat
              border: Border.all(color: statusColor, width: 2.5),
              boxShadow: [
                BoxShadow(
                  // Efek Glow
                  color: statusColor.withAlpha(0x99), // Opacity 60%
                  blurRadius: 15,
                  spreadRadius: 2,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20.0),
              child: InkWell(
                borderRadius: BorderRadius.circular(20.0),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ActivityDetailPage(
                        activity: activity,
                      ),
                    ),
                  );

                  if (result != null && result is bool && result) {
                    deleteActivity(activity);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Ikon Kategori Kiri (dengan border)
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: statusColor, width: 2),
                        ),
                        child: Icon(_getCategoryIcon(activity.category), color: iconColor, size: 30),
                      ),
                      const SizedBox(width: 20),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Nama Aktivitas
                            Text(
                              activity.name,
                              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: 18.0,
                                color: iconColor, // Warna Electric Cyan
                                decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                                decorationColor: statusColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 4),
                            // Kategori & Durasi & Status
                            Text(
                              // MENGGUNAKAN LABEL STATUS BAHASA INDONESIA
                              '${activity.category} | ${activity.duration.toStringAsFixed(1)} Jam | $statusLabel',
                              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: statusColor, // Warna status
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Tombol Status Kanan (Toggle Ikon)
                      IconButton(
                        icon: Icon(
                          // Ikon menggunakan check untuk selesai, pending untuk tertunda
                          isCompleted ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                          color: statusColor,
                          size: 34,
                        ),
                        onPressed: () => toggleStatus(activity),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}