// lib/search_delegate.dart
import 'package:flutter/material.dart';
import 'model/activity_model.dart';
import 'activity_detail_page.dart';
import 'package:provider/provider.dart';

class ActivitySearchDelegate extends SearchDelegate<Activity?> {
  final List<Activity> activities;

  ActivitySearchDelegate(this.activities);

  // [MODIFIKASI] Fungsi _getCategoryIcon untuk menyesuaikan ikon dengan kategori
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Belajar': return Icons.book_rounded;
      case 'Ibadah': return Icons.mosque_rounded;
      case 'Olahraga': return Icons.fitness_center_rounded;
      case 'Hiburan': return Icons.videogame_asset_rounded;
      default: return Icons.category_rounded;
    }
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: theme.colorScheme.surface,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.onSurface.withAlpha(0x99)), // withOpacity(0.6) -> withAlpha(0x99)
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear, color: Theme.of(context).colorScheme.primary),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = activities.where((activity) {
      final activityName = activity.name.toLowerCase();
      final input = query.toLowerCase();
      return activityName.contains(input);
    }).toList();

    return _buildResultList(context, results);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = activities.where((activity) {
      final activityName = activity.name.toLowerCase();
      final input = query.toLowerCase();
      return activityName.contains(input);
    }).toList();

    return _buildResultList(context, suggestions);
  }

  Widget _buildResultList(BuildContext context, List<Activity> list) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final tertiaryColor = Theme.of(context).colorScheme.tertiary;

    if (list.isEmpty && query.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sentiment_dissatisfied_rounded,
                  size: 60,
                  color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'Tidak ditemukan untuk pencarian "$query"',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final activity = list[index];
        final statusColor = activity.isCompleted
            ? Theme.of(context).colorScheme.secondary
            : primaryColor;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: statusColor.withAlpha(0x4C), width: 1.5), // withOpacity(0.3) -> withAlpha(0x4C)
            boxShadow: [
              BoxShadow(
                color: statusColor.withAlpha(0x26), // withOpacity(0.15) -> withAlpha(0x26)
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            leading: Icon(_getCategoryIcon(activity.category), color: tertiaryColor, size: 30),
            title: Text(activity.name, style: TextStyle(fontWeight: FontWeight.w800, decoration: activity.isCompleted ? TextDecoration.lineThrough : TextDecoration.none)),
            subtitle: Text('${activity.category} | ${activity.duration.toStringAsFixed(1)} Jam'),
            trailing: activity.isCompleted ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.secondary) : null,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => ActivityDetailPage(
                    activity: activity,
                  ),
                ),
              );

              // Menutup delegate dan memicu refresh jika penghapusan terjadi
              if (result != null && result is bool && result) {
                // Panggil deleteActivity dari Notifier saat kembali
                Provider.of<ActivityNotifier>(context, listen: false).deleteActivity(activity);
              }
              close(context, null);
            },
          ),
        );
      },
    );
  }
}