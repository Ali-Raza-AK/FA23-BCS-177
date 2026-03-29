import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../utils/app_provider.dart';
import '../utils/app_theme.dart';
import '../database/database_helper.dart';
import '../models/appointment_model.dart';
import '../models/patient_model.dart';

class AddAppointmentScreen extends StatefulWidget {
  final AppointmentModel? appointment;
  const AddAppointmentScreen({super.key, this.appointment});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesCtrl = TextEditingController();
  List<PatientModel> _patients = [];
  PatientModel? _selectedPatient;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _duration = 30;
  String _type = 'Consultation';
  bool _loading = false;
  bool get _isEditing => widget.appointment != null;

  final List<String> _types = [
    'Consultation',
    'Follow-up',
    'Emergency',
    'Check-up',
    'Surgery',
  ];
  final List<int> _durations = [15, 30, 45, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    _loadPatients();
    if (_isEditing) {
      final a = widget.appointment!;
      _selectedDate = DateTime.parse(a.date);
      final parts = a.time.split(':');
      _selectedTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1].split(' ')[0]),
      );
      _duration = a.duration;
      _type = a.type;
      _notesCtrl.text = a.notes ?? '';
    }
  }

  Future<void> _loadPatients() async {
    final doctorId = context.read<AppProvider>().currentUser?.id;
    if (doctorId == null) return;
    final patients = await DatabaseHelper.instance.getPatientsByDoctor(
      doctorId,
    );
    setState(() {
      _patients = patients;
      if (_isEditing) {
        _selectedPatient = patients.firstWhere(
          (p) => p.id == widget.appointment!.patientId,
          orElse: () => patients.first,
        );
      }
    });
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (_, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (_, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a patient'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    final doctorId = context.read<AppProvider>().currentUser!.id!;
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final timeStr = _selectedTime.format(context);
    final now = DateTime.now().toIso8601String();

    if (_isEditing) {
      final updated = widget.appointment!.copyWith(
        patientId: _selectedPatient!.id,
        patientName: _selectedPatient!.name,
        date: dateStr,
        time: timeStr,
        duration: _duration,
        type: _type,
        notes: _notesCtrl.text.trim(),
      );
      await DatabaseHelper.instance.updateAppointment(updated);
    } else {
      final appt = AppointmentModel(
        patientId: _selectedPatient!.id!,
        doctorId: doctorId,
        patientName: _selectedPatient!.name,
        date: dateStr,
        time: timeStr,
        duration: _duration,
        type: _type,
        notes: _notesCtrl.text.trim(),
        createdAt: now,
      );
      await DatabaseHelper.instance.insertAppointment(appt);
    }

    setState(() => _loading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Appointment updated!' : 'Appointment added!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Appointment' : 'Add Appointment'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Patient select
              const Text(
                'Select Patient *',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              _patients.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_amber, color: AppColors.warning),
                          SizedBox(width: 8),
                          Text(
                            'No patients found. Add a patient first.',
                            style: TextStyle(color: AppColors.warning),
                          ),
                        ],
                      ),
                    )
                  : DropdownButtonFormField<PatientModel>(
                      value: _selectedPatient,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                        ),
                      ),
                      hint: const Text('Select a patient'),
                      items: _patients
                          .map(
                            (p) =>
                                DropdownMenuItem(value: p, child: Text(p.name)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedPatient = v),
                      validator: (v) => v == null ? 'Select a patient' : null,
                    ),
              const SizedBox(height: 20),

              // Date & Time
              const Text(
                'Date & Time *',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: AppColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              DateFormat('MMM dd, yyyy').format(_selectedDate),
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickTime,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: AppColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _selectedTime.format(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Duration
              const Text(
                'Duration',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _durations
                    .map(
                      (d) => ChoiceChip(
                        label: Text('${d}min'),
                        selected: _duration == d,
                        onSelected: (_) => setState(() => _duration = d),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _duration == d ? Colors.white : null,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),

              // Type
              const Text(
                'Appointment Type',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.medical_information_outlined,
                    color: AppColors.primary,
                  ),
                ),
                items: _types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  prefixIcon: Icon(
                    Icons.notes_outlined,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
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
                      : Text(
                          _isEditing ? 'Update Appointment' : 'Add Appointment',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
