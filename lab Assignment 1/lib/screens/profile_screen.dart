import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import '../utils/app_theme.dart';
import '../models/user_model.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _specCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _hospitalCtrl;
  late TextEditingController _expCtrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final user = context.read<AppProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name);
    _emailCtrl = TextEditingController(text: user?.email);
    _specCtrl = TextEditingController(text: user?.specialization);
    _phoneCtrl = TextEditingController(text: user?.phone);
    _hospitalCtrl = TextEditingController(text: user?.hospital);
    _expCtrl = TextEditingController(text: user?.experience.toString());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _specCtrl.dispose();
    _phoneCtrl.dispose();
    _hospitalCtrl.dispose();
    _expCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AppProvider>().currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      specialization: _specCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      hospital: _hospitalCtrl.text.trim(),
      experience: int.tryParse(_expCtrl.text) ?? 0,
    );
    await context.read<AppProvider>().updateProfile(updated);
    setState(() => _isEditing = false);
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated!'),
          backgroundColor: AppColors.success,
        ),
      );
  }

  void _resetProfile() {
    setState(() {
      _isEditing = false;
      _initControllers();
    });
  }

  Widget _infoTile(String label, String? value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
              Text(
                value?.isNotEmpty == true ? value! : 'Not set',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _editField(
    String label,
    TextEditingController ctrl, {
    IconData? icon,
    bool required = false,
    TextInputType? type,
  }) {
    return Column(
      children: [
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.primary)
                : null,
          ),
          validator: required ? (v) => v!.isEmpty ? 'Required' : null : null,
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    if (user == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white24,
                      child: Text(
                        user.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => setState(() => _isEditing = true),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Dr. ${user.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user.specialization ?? 'General Practitioner',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statBadge('${user.experience}', 'Years Exp'),
                    _statBadge('${user.rating}', 'Rating'),
                    _statBadge(
                      user.hospital?.isNotEmpty == true
                          ? user.hospital!.split(' ').first
                          : 'N/A',
                      'Hospital',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (!_isEditing) ...[
            Row(
              children: [
                const Text(
                  'Personal Info',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton.icon(
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  onPressed: () => setState(() => _isEditing = true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _infoTile('Full Name', user.name, Icons.person_outline),
            _infoTile('Email', user.email, Icons.email_outlined),
            _infoTile(
              'Specialization',
              user.specialization,
              Icons.medical_information_outlined,
            ),
            _infoTile('Phone', user.phone, Icons.phone_outlined),
            _infoTile('Hospital', user.hospital, Icons.local_hospital_outlined),
            _infoTile(
              'Experience',
              '${user.experience} years',
              Icons.work_outline,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout, color: AppColors.pending),
                label: const Text(
                  'Logout',
                  style: TextStyle(color: AppColors.pending),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.pending),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  await context.read<AppProvider>().logout();
                  if (mounted)
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (_) => false,
                    );
                },
              ),
            ),
          ] else ...[
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Edit Profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _resetProfile,
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: AppColors.textGrey),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _editField(
                    'Full Name *',
                    _nameCtrl,
                    icon: Icons.person_outline,
                    required: true,
                  ),
                  _editField(
                    'Email *',
                    _emailCtrl,
                    icon: Icons.email_outlined,
                    required: true,
                    type: TextInputType.emailAddress,
                  ),
                  _editField(
                    'Specialization',
                    _specCtrl,
                    icon: Icons.medical_information_outlined,
                  ),
                  _editField(
                    'Phone',
                    _phoneCtrl,
                    icon: Icons.phone_outlined,
                    type: TextInputType.phone,
                  ),
                  _editField(
                    'Hospital / Clinic',
                    _hospitalCtrl,
                    icon: Icons.local_hospital_outlined,
                  ),
                  _editField(
                    'Years of Experience',
                    _expCtrl,
                    icon: Icons.work_outline,
                    type: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveProfile,
                      child: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _statBadge(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
      ],
    );
  }
}
