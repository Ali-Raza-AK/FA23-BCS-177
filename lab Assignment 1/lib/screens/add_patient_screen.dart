import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import '../utils/app_theme.dart';
import '../database/database_helper.dart';
import '../models/patient_model.dart';

class AddPatientScreen extends StatefulWidget {
  final PatientModel? patient;
  const AddPatientScreen({super.key, this.patient});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl,
      _ageCtrl,
      _phoneCtrl,
      _emailCtrl,
      _diseaseCtrl,
      _notesCtrl;
  String? _gender, _bloodGroup;
  bool _loading = false;
  bool get _isEditing => widget.patient != null;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _nameCtrl = TextEditingController(text: p?.name);
    _ageCtrl = TextEditingController(text: p?.age?.toString());
    _phoneCtrl = TextEditingController(text: p?.phone);
    _emailCtrl = TextEditingController(text: p?.email);
    _diseaseCtrl = TextEditingController(text: p?.disease);
    _notesCtrl = TextEditingController(text: p?.notes);
    _gender = p?.gender;
    _bloodGroup = p?.bloodGroup;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _diseaseCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final doctorId = context.read<AppProvider>().currentUser!.id!;
    final now = DateTime.now().toIso8601String();

    if (_isEditing) {
      final updated = widget.patient!.copyWith(
        name: _nameCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        gender: _gender,
        bloodGroup: _bloodGroup,
        disease: _diseaseCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      await DatabaseHelper.instance.updatePatient(updated);
    } else {
      final patient = PatientModel(
        doctorId: doctorId,
        name: _nameCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        gender: _gender,
        bloodGroup: _bloodGroup,
        disease: _diseaseCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        createdAt: now,
      );
      await DatabaseHelper.instance.insertPatient(patient);
    }

    setState(() => _loading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Patient updated!' : 'Patient added!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    IconData? icon,
    bool required = false,
    TextInputType? type,
    int maxLines = 1,
  }) {
    return Column(
      children: [
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.primary)
                : null,
          ),
          validator: required ? (v) => v!.isEmpty ? 'Required' : null : null,
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Update Patient' : 'Add Patient'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: _nameCtrl.text.isNotEmpty
                      ? Text(
                          _nameCtrl.text[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.person,
                          size: 36,
                          color: AppColors.primary,
                        ),
                ),
              ),
              const SizedBox(height: 20),
              _field(
                'Patient Name *',
                _nameCtrl,
                icon: Icons.person_outline,
                required: true,
              ),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      'Age',
                      _ageCtrl,
                      icon: Icons.cake_outlined,
                      type: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        prefixIcon: Icon(Icons.wc, color: AppColors.primary),
                      ),
                      items: _genders
                          .map(
                            (g) => DropdownMenuItem(value: g, child: Text(g)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      'Phone',
                      _phoneCtrl,
                      icon: Icons.phone_outlined,
                      type: TextInputType.phone,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _bloodGroup,
                      decoration: const InputDecoration(
                        labelText: 'Blood Group',
                        prefixIcon: Icon(
                          Icons.bloodtype,
                          color: AppColors.primary,
                        ),
                      ),
                      items: _bloodGroups
                          .map(
                            (b) => DropdownMenuItem(value: b, child: Text(b)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _bloodGroup = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _field(
                'Email',
                _emailCtrl,
                icon: Icons.email_outlined,
                type: TextInputType.emailAddress,
              ),
              _field(
                'Disease / Diagnosis',
                _diseaseCtrl,
                icon: Icons.medical_information_outlined,
              ),
              _field(
                'Notes',
                _notesCtrl,
                icon: Icons.notes_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(_isEditing ? 'Update Patient' : 'Add Patient'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
