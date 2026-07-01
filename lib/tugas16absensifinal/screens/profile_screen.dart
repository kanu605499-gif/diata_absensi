import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/primary_button.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _trainingController;
  late TextEditingController _batchController;
  String? _photoBase64;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.batches.isEmpty || auth.trainings.isEmpty) {
      auth.fetchTrainingsAndBatches();
    }
    
    final user = auth.user;
    
    _nameController = TextEditingController(text: user?.name);
    _emailController = TextEditingController(text: user?.email);
    _trainingController = TextEditingController(text: '-');
    _batchController = TextEditingController(text: '-');
  }

  void _saveProfile() async {
    final provider = Provider.of<AuthProvider>(context, listen: false);
    final success = await provider.updateProfile(
      _nameController.text.trim(),
      _emailController.text.trim(),
      profilePhotoBase64: _photoBase64,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil diperbarui')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error ?? 'Gagal')));
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);

    if (pickedFile != null) {
      final bytes = await File(pickedFile.path).readAsBytes();
      final base64String = "data:image/png;base64,${base64Encode(bytes)}";
      setState(() {
        _photoBase64 = base64String;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Pengguna')),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.user;
          
          // Gunakan urutan indeks (1, 2, 3) alih-alih batch_ke dari API
          String batchName = '';
          if (user?.batchId != null) {
            try {
              final batchIndex = auth.batches.indexWhere((b) => b.id.toString() == user!.batchId);
              if (batchIndex != -1) {
                batchName = (batchIndex + 1).toString();
              }
            } catch (_) {}
          }
          if (batchName.isEmpty) batchName = '-';

          String trainingName = user?.trainingName ?? '';
          if (trainingName.isEmpty && user?.trainingId != null) {
            try {
              final t = auth.trainings.firstWhere((t) => t.id.toString() == user!.trainingId);
              trainingName = t.title;
            } catch (_) {}
          }
          if (trainingName.isEmpty) trainingName = '-';
          
          if (_batchController.text != batchName) _batchController.text = batchName;
          if (_trainingController.text != trainingName) _trainingController.text = trainingName;

          final accentColor = Theme.of(context).brightness == Brightness.dark 
              ? Theme.of(context).colorScheme.secondary 
              : Theme.of(context).primaryColor;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // --- Avatar Section ---
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: accentColor.withOpacity(0.15),
                        backgroundImage: _photoBase64 != null
                            ? MemoryImage(base64Decode(_photoBase64!.split(',').last))
                            : (auth.user?.profilePhoto != null
                                ? NetworkImage(auth.user!.profilePhoto!)
                                : null) as ImageProvider?,
                        child: _photoBase64 == null && auth.user?.profilePhoto == null
                            ? Text(
                                _nameController.text.isNotEmpty ? _nameController.text[0].toUpperCase() : '?',
                                style: TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor, 
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            color: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // --- Name & Email Display ---
                Text(
                  auth.user?.name ?? _nameController.text,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  auth.user?.email ?? _emailController.text,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 28),
                // --- Edit Form in Card ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color ?? Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: accentColor.withOpacity(0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Edit Profil',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomInputField(
                        label: 'Nama Lengkap',
                        icon: Icons.person,
                        controller: _nameController,
                      ),
                      const SizedBox(height: 16),
                      CustomInputField(
                        label: 'Email',
                        icon: Icons.email,
                        controller: _emailController,
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      CustomInputField(
                        label: 'Jenis Pelatihan',
                        icon: Icons.school,
                        controller: _trainingController,
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      CustomInputField(
                        label: 'Batch',
                        icon: Icons.group,
                        controller: _batchController,
                        readOnly: true,
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        text: 'Simpan Perubahan',
                        isLoading: auth.isLoading,
                        onPressed: _saveProfile,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
