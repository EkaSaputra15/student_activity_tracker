// lib/profile_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'model/activity_model.dart';
import 'about_me_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // [DIHAPUS] Fungsi _buildThemeToggle dihapus

  // FUNGSI STATISTIK DATA & LAPORAN (Tidak Berubah)
  void _showDataStatistics(BuildContext context, ActivityNotifier notifier) {
    // Ambil data real-time
    final activities = notifier.activities;
    final totalActivities = activities.length;
    final completedActivities = activities.where((a) => a.isCompleted).length;
    final pendingActivities = totalActivities - completedActivities;
    final totalDuration = activities.fold(0.0, (sum, item) => sum + item.duration);

    // Tentukan Kategori Paling Sering
    final categoryCounts = activities.fold<Map<String, int>>({}, (map, activity) {
      map[activity.category] = (map[activity.category] ?? 0) + 1;
      return map;
    });
    final favoriteCategory = categoryCounts.entries.fold('', (prev, entry) {
      return (entry.value > (categoryCounts[prev] ?? 0)) ? entry.key : prev;
    });

    final primaryColor = Theme.of(context).colorScheme.primary;
    final errorColor = Theme.of(context).colorScheme.error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Laporan Data Aktivitas',
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w900,
                  color: primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const Divider(height: 30),

              _buildStatCard(context, 'Total Aktivitas', totalActivities.toString(), Icons.playlist_add_check_rounded, Theme.of(context).colorScheme.tertiary),
              _buildStatCard(context, 'Aktivitas Selesai', '$completedActivities (${(totalActivities > 0 ? (completedActivities / totalActivities * 100) : 0).toStringAsFixed(1)}%)', Icons.verified_user_rounded, Theme.of(context).colorScheme.secondary),
              _buildStatCard(context, 'Aktivitas Belum Selesai', '$pendingActivities (${(totalActivities > 0 ? (pendingActivities / totalActivities * 100) : 0).toStringAsFixed(1)}%)', Icons.pending_actions_rounded, errorColor),
              _buildStatCard(context, 'Total Durasi (Jam)', totalDuration.toStringAsFixed(1), Icons.timer_rounded, primaryColor),
              _buildStatCard(context, 'Kategori Favorit', favoriteCategory.isEmpty ? 'N/A' : favoriteCategory, Icons.category_rounded, primaryColor.withAlpha(0xAA)),

              const SizedBox(height: 30),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('TUTUP LAPORAN', style: TextStyle(color: primaryColor)),
              ),
            ],
          ),
        );
      },
    );
  }

  // WIDGET KARTU STATISTIK (UNTUK BOTTOM SHEET) - Tidak Berubah
  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(0x66), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(0x19),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 30, color: color),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: 1.0),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  // Helper untuk membuat ListTile kustom dengan card effect
  Widget _buildCustomListTile(BuildContext context, {required Widget leading, required String title, required String subtitle, required VoidCallback onTap, Color? color}) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withAlpha(0x4C), width: 1.5), // withOpacity(0.3) -> withAlpha(0x4C)
        boxShadow: [
          BoxShadow(
            color: color?.withAlpha(0x33) ?? primaryColor.withAlpha(0x26), // withOpacity(0.2/0.15) -> withAlpha(0x33/0x26)
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
            child: ListTile(
              leading: leading,
              title: Text(title, style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w800)),
              subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(0xB3))), // withOpacity(0.7) -> withAlpha(0xB3)
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 18, color: primaryColor),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activityNotifier = Provider.of<ActivityNotifier>(context, listen: false);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Sistem'),
        // [DIHAPUS] Menghapus leading (ikon tema)
        leading: null,
        actions: [
          // actions juga kosong
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 70,
                  backgroundColor: primaryColor.withAlpha(0x19),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/eka saputra.png',
                      width: 140,
                      height: 140,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Aplikasi Eka Saputra',
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w900, color: primaryColor)),
                const SizedBox(height: 6),
                Text('STATUS: AKTIF',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Theme.of(context).colorScheme.onSurface.withAlpha(0xB3))),
              ],
            ),
          ),

          const Divider(height: 40, indent: 24, endIndent: 24),

          _buildCustomListTile(
            context,
            leading: Icon(Icons.analytics_rounded, color: Colors.purple.shade400, size: 30),
            title: 'Statistik Data & Laporan',
            subtitle: 'Lihat ringkasan aktivitas, durasi total, dan kategori favorit.',
            onTap: () => _showDataStatistics(context, activityNotifier),
            color: Colors.purple.shade400,
          ),

          _buildCustomListTile(
            context,
            leading: Icon(Icons.support_agent_rounded, color: Theme.of(context).colorScheme.secondary, size: 30),
            title: 'Dukungan & Informasi',
            subtitle: 'Akses dokumentasi sistem dan kontak support.',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Student Activity Tracker',
                applicationVersion: '1.0.0',
                children: [
                  const Text('Aplikasi ini adalah sebuah "Terminal" pelacak aktivitas yang membantu pengguna mengelola kegiatan.'),
                  const SizedBox(height: 10),
                  const Text('Kontak developer untuk masalah sistem.'),
                ],
              );
            },
            color: Theme.of(context).colorScheme.secondary,
          ),

          _buildCustomListTile(
            context,
            leading: Icon(Icons.person_pin_rounded, color: primaryColor, size: 30),
            title: 'Lihat Profil Saya',
            subtitle: 'Melihat identitas dan kredensial developer sistem.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutMePage()),
              );
            },
            color: primaryColor,
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}