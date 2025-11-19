// lib/add_activity_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'model/activity_model.dart';

class AddActivityPage extends StatefulWidget {
  const AddActivityPage({super.key});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final _formKey = GlobalKey<FormState>();

  String _activityName = '';
  String _category = 'Belajar';
  double _duration = 1.0;
  String _notes = '';
  bool _isCompleted = false;

  bool _isFormValid = false;

  final List<String> _categories = [
    'Belajar', 'Ibadah', 'Olahraga', 'Hiburan', 'Lainnya'
  ];

  void _updateFormValidity() {
    setState(() {
      // Tombol aktif jika: Nama Aktivitas tidak kosong DAN Status Misi TRUE
      // Logika validasi tetap meminta MISI SELESAI agar tombol kirim aktif
      _isFormValid = _activityName.trim().isNotEmpty && _isCompleted;
    });
  }

  void _saveActivity() {
    if (_formKey.currentState!.validate() && _isFormValid) {

      final newActivity = Activity(
        name: _activityName.trim(),
        category: _category,
        duration: _duration,
        isCompleted: _isCompleted,
        notes: _notes,
        createdAt: DateTime.now(),
      );

      // Pastikan ActivityNotifier tersedia di context
      try {
        Provider.of<ActivityNotifier>(context, listen: false).addActivity(newActivity);
      } catch (e) {
        // Handle error jika Notifier tidak ditemukan (seharusnya tidak terjadi jika main.dart benar)
        debugPrint('Error accessing ActivityNotifier: $e');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aktivitas berhasil ditambahkan dan disimpan! Sistem Diinisialisasi.')),
      );

      Navigator.pop(context);
    } else {
      String errorMessage = 'Nama Aktivitas Wajib Diisi!';
      if (_activityName.trim().isEmpty) {
        errorMessage = 'Nama Aktivitas Wajib Diisi!';
      } else if (!_isCompleted) {
        // Pesan validasi tetap: harus memilih MISI SELESAI
        errorMessage = 'Status Misi harus diaktifkan (MISI SELESAI) untuk mengirim!';
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Validasi Gagal'),
          content: Text(errorMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  // Helper function untuk Container input kustom
  Widget _buildCustomInputContainer(BuildContext context, {required Widget child}) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryColor.withAlpha(0x66), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withAlpha(0x19),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        child: child
    );
  }

  // Tombol SIMPAN
  Widget _buildSaveButton(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    final isActive = _isFormValid;

    // Teks yang akan berubah
    final buttonText = isActive
        ? 'SIMPAN & KIRIM AKTIVITAS'
        : 'SILAKAN PENCET TOMBOL SELESAI DAN ISI AKTIVITAS';
    // Ikon yang akan berubah
    final buttonIcon = isActive
        ? Icons.lock_open_rounded
        : Icons.lock_rounded;

    // Warna border dan shadow yang bergantung pada status
    final borderColor = isActive ? secondaryColor.withAlpha(0xFF) : primaryColor.withAlpha(0x4C);
    final shadowColor = isActive ? secondaryColor.withAlpha(0x80) : primaryColor.withAlpha(0x19);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: borderColor, width: 2.5), // Border lebih tebal
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: isActive ? 20 : 10,
            offset: const Offset(0, 5),
            spreadRadius: isActive ? 1 : 0,
          ),
        ],
        gradient: LinearGradient( // Memberi sedikit gradasi untuk efek futuristik
          colors: isActive
              ? [secondaryColor.withAlpha(0xCC), secondaryColor.withAlpha(0x99)] // Neon Green cerah
              : [primaryColor.withAlpha(0x19), primaryColor.withAlpha(0x0A)], // Primary color sangat redup (hanya outline)
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent, // Penting agar InkWell tidak menutupi dekorasi
        borderRadius: BorderRadius.circular(16.0),
        child: InkWell(
          onTap: isActive ? _saveActivity : null,
          borderRadius: BorderRadius.circular(16.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(buttonIcon, color: isActive ? primaryColor : primaryColor.withAlpha(0xCC), size: 28), // Menggunakan primaryColor (Electric Cyan) untuk ikon agar kontras
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    buttonText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: isActive ? primaryColor : primaryColor.withAlpha(0xCC), // Menggunakan primaryColor untuk teks
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // WIDGET STATUS TOGGLE
  Widget _buildStatusToggle(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final successColor = Theme.of(context).colorScheme.secondary; // Neon Green
    const pendingColor = Color(0xFFE53935); // Merah Solid

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '// Status Misi (Wajib Diisi)',
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
              color: primaryColor.withAlpha(0xCC),
              letterSpacing: 1.0),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Pilihan TERTUNDA
            Expanded(
              child: _buildStatusChip(
                context,
                label: 'TERTUNDA',
                icon: Icons.error_outline_rounded,
                color: pendingColor,
                isSelected: !_isCompleted,
                onTap: () {
                  setState(() {
                    _isCompleted = false;
                    _updateFormValidity();
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            // Pilihan SELESAI
            Expanded(
              child: _buildStatusChip(
                context,
                label: 'SELESAI',
                icon: Icons.verified_user_rounded,
                color: successColor,
                isSelected: _isCompleted,
                onTap: () {
                  setState(() {
                    _isCompleted = true;
                    _updateFormValidity();
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // WIDGET CHIP STATUS DENGAN ESTETIKA BARU (NEON/FUTURISTIK)
  Widget _buildStatusChip(BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    // Warna tema
    final surfaceColor = Theme.of(context).colorScheme.surface;

    // Menentukan warna:
    final textColor = isSelected ? Colors.black : color;

    // Latar belakang chip non-selected dibuat lebih gelap dan ber-outline
    final backgroundColor = isSelected
        ? color
        : surfaceColor.withAlpha(0x19);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),

        // Border dibuat lebih tebal di kedua kondisi
        border: Border.all(color: color, width: isSelected ? 4.0 : 2.0),

        boxShadow: isSelected
            ? [
          BoxShadow(
            color: color.withAlpha(0xCC), // Neon glow lebih kuat (80%)
            blurRadius: 25, // Blur lebih luas
            offset: const Offset(0, 0), // Centered glow
            spreadRadius: 3,
          ),
        ]
            : [
          // Shadow/glow redup pada status tidak terpilih
          BoxShadow(
            color: color.withAlpha(0x33), // Glow tipis pada outline
            blurRadius: 10,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 8.0), // Padding sedikit lebih besar
            child: Column(
              children: [
                Icon(icon, size: 40, color: textColor), // Ikon lebih besar
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith( // Menggunakan titleSmall
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      letterSpacing: 1.0
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaman Form Activity'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // 1. Nama Aktivitas
              _buildCustomInputContainer(
                context,
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Nama',
                    hintText: 'Contoh: Eka Saputra',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.code_rounded, color: primaryColor),
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                  onChanged: (value) {
                    _activityName = value;
                    _updateFormValidity();
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 20.0),

              // 2. Kategori
              _buildCustomInputContainer(
                context,
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.category_outlined, color: primaryColor),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  value: _category,
                  items: _categories.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: Theme.of(context).textTheme.titleMedium),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _category = newValue!;
                    });
                  },
                ),
              ),
              const SizedBox(height: 20.0),

              // 3. Durasi
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withAlpha(0x66), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withAlpha(0x19),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Durasi (Jam): ${_duration.toStringAsFixed(1)} ',
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                    Slider(
                      value: _duration,
                      min: 1,
                      max: 8,
                      divisions: 14,
                      label: '${_duration.toStringAsFixed(1)} Jam',
                      activeColor: primaryColor,
                      inactiveColor: primaryColor.withAlpha(0x4C),
                      onChanged: (double value) {
                        setState(() {
                          _duration = (value * 2).round() / 2;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),

              // 4. Status Aktivitas
              _buildStatusToggle(context),
              const SizedBox(height: 20.0),

              // 5. Catatan Tambahan
              _buildCustomInputContainer(
                context,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Catatan Tambahan (Opsional)',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.notes_outlined, color: primaryColor),
                  ),
                  maxLines: 4,
                  style: Theme.of(context).textTheme.titleMedium,
                  onChanged: (value) => _notes = value,
                ),
              ),
              const SizedBox(height: 40.0),

              // Tombol SIMPAN
              _buildSaveButton(context),
            ],
          ),
        ),
      ),
    );
  }
}