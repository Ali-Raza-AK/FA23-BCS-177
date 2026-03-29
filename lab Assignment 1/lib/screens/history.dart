import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import '../utils/app_theme.dart';
import '../database/database_helper.dart';
import '../models/patient_model.dart';
import 'add_patient_screen.dart';
import 'patient_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<PatientModel> _patients = [];
  List<PatientModel> _filtered = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPatients();
    _searchCtrl.addListener(_filterPatients);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    final doctorId = context.read<AppProvider>().currentUser?.id;
    if (doctorId == null) return;
    final patients = await DatabaseHelper.instance.getPatientsByDoctor(
      doctorId,
    );
    if (mounted)
      setState(() {
        _patients = patients;
        _filtered = patients;
        _loading = false;
      });
  }

  void _filterPatients() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _patients
          .where(
            (p) =>
                p.name.toLowerCase().contains(q) ||
                (p.disease?.toLowerCase().contains(q) ?? false) ||
                (p.phone?.contains(q) ?? false),
          )
          .toList();
    });
  }

  Future<void> _deletePatient(PatientModel patient) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Patient'),
        content: Text('Remove ${patient.name} and all their appointments?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.pending),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deletePatient(patient.id!);
      _loadPatients();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
        : Scaffold(
            floatingActionButton: FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddPatientScreen()),
                );
                _loadPatients();
              },
              icon: const Icon(Icons.person_add, color: Colors.white),
              label: const Text(
                'Add Patient',
                style: TextStyle(color: Colors.white),
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search patients by name, disease...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.primary,
                      ),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                _filterPatients();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        '${_filtered.length} Patients',
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _filtered.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 60,
                                color: AppColors.textGrey,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No patients found',
                                style: TextStyle(
                                  color: AppColors.textGrey,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) {
                            final p = _filtered[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PatientDetailScreen(patient: p),
                                    ),
                                  );
                                  _loadPatients();
                                },
                                leading: CircleAvatar(
                                  radius: 26,
                                  backgroundColor: AppColors.primary
                                      .withOpacity(0.1),
                                  child: Text(
                                    p.name[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (p.disease != null &&
                                        p.disease!.isNotEmpty)
                                      Text(
                                        p.disease!,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    Row(
                                      children: [
                                        if (p.age != null)
                                          Text(
                                            '${p.age} yrs',
                                            style: const TextStyle(
                                              color: AppColors.textGrey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        if (p.gender != null)
                                          Text(
                                            ' • ${p.gender}',
                                            style: const TextStyle(
                                              color: AppColors.textGrey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        if (p.bloodGroup != null)
                                          Text(
                                            ' • ${p.bloodGroup}',
                                            style: const TextStyle(
                                              color: AppColors.pending,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: AppColors.primary,
                                      ),
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AddPatientScreen(patient: p),
                                          ),
                                        );
                                        _loadPatients();
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AppColors.pending,
                                      ),
                                      onPressed: () => _deletePatient(p),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
  }
}
