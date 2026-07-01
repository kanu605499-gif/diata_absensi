import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/custom_dropdown.dart';
import 'dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedBatch;
  String? _selectedTraining;
  String? _selectedGender;
  bool _batchTouched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).fetchTrainingsAndBatches();
    });
  }

  void _register() async {
    setState(() => _batchTouched = true);
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBatch == null || _selectedTraining == null || _selectedGender == null) return;
    
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      jenisKelamin: _selectedGender!,
      batchId: _selectedBatch!,
      trainingId: _selectedTraining!,
    );

    if (success && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );
    } else if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Gagal mendaftar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pendaftaran')),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Header ---
                  const SizedBox(height: 8),
                  Text(
                    'Isi data diri kamu untuk mendaftar',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 24),
                  CustomInputField(
                    label: 'Nama Lengkap',
                    icon: Icons.person,
                    controller: _nameController,
                    validator: (val) => val == null || val.isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    label: 'Email',
                    icon: Icons.email,
                    controller: _emailController,
                    validator: (val) => val == null || !val.contains('@') ? 'Email tidak valid' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    label: 'Password',
                    icon: Icons.lock,
                    isPassword: true,
                    controller: _passwordController,
                    validator: (val) => val == null || val.length < 6 ? 'Password minimal 6 karakter' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomDropdown<String>(
                    label: 'Jenis Kelamin',
                    icon: Icons.wc,
                    value: _selectedGender,
                    items: const [
                      DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                      DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _selectedGender = val;
                      });
                    },
                    validator: (val) => val == null ? 'Pilih jenis kelamin' : null,
                  ),
                  const SizedBox(height: 24),
                  CustomDropdown<String>(
                    label: 'Pilih Pelatihan',
                    icon: Icons.school,
                    value: _selectedTraining,
                    items: auth.trainings.map((t) => DropdownMenuItem(
                      value: t.id.toString(),
                      child: Text(t.title),
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedTraining = val),
                    validator: (val) => val == null ? 'Pilih pelatihan' : null,
                  ),
                  const SizedBox(height: 16),
                  // --- Batch Slider Selector ---
                  Builder(builder: (context) {
                    final accentColor = Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).primaryColor;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: Row(
                            children: [
                              Icon(Icons.group, size: 16, color: accentColor),
                              const SizedBox(width: 6),
                              Text(
                                'Pilih Batch',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: accentColor.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: auth.batches.take(3).toList().asMap().entries.map((entry) {
                              final index = entry.key + 1;
                              final b = entry.value;
                              final isSelected = _selectedBatch == b.id.toString();
                              return Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => setState(() => _selectedBatch = b.id.toString()),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeInOut,
                                    margin: const EdgeInsets.symmetric(horizontal: 2),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected ? accentColor : Colors.transparent,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Text(
                                      '$index',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? (Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white)
                                            : accentColor,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        if (_selectedBatch == null && _batchTouched)
                          Padding(
                            padding: const EdgeInsets.only(left: 12, top: 6),
                            child: Text(
                              'Pilih batch terlebih dahulu',
                              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.error),
                            ),
                          ),
                      ],
                    );
                  }),
                  const SizedBox(height: 32),
                  PrimaryButton(
                    text: 'DAFTAR',
                    isLoading: auth.isLoading,
                    onPressed: _register,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
