import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import '../utils/app_theme.dart';
import '../database/database_helper.dart';
import '../models/appointment_model.dart';
import 'add_appointment_screen.dart';

class ManageAppointmentScreen extends StatefulWidget {
  const ManageAppointmentScreen({super.key});

  @override
  State<ManageAppointmentScreen> createState() =>
      _ManageAppointmentScreenState();
}

class _ManageAppointmentScreenState extends State<ManageAppointmentScreen> {
  List<AppointmentModel> _appointments = [];
  String _filter = 'All';
  bool _loading = true;

  final List<String> _filters = ['All', 'Pending', 'Approved', 'Rejected'];

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    final doctorId = context.read<AppProvider>().currentUser?.id;
    if (doctorId == null) return;
    final appts = await DatabaseHelper.instance.getAppointmentsByDoctor(
      doctorId,
    );
    if (mounted)
      setState(() {
        _appointments = appts;
        _loading = false;
      });
  }

  List<AppointmentModel> get _filtered => _filter == 'All'
      ? _appointments
      : _appointments.where((a) => a.status == _filter).toList();

  Color _statusColor(String status) => status == 'Approved'
      ? AppColors.success
      : status == 'Pending'
      ? AppColors.warning
      : AppColors.pending;

  Future<void> _deleteAppointment(AppointmentModel appt) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Appointment'),
        content: Text('Delete appointment for ${appt.patientName}?'),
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
      await DatabaseHelper.instance.deleteAppointment(appt.id!);
      _loadAppointments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Appointments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAppointments,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddAppointmentScreen()),
          );
          _loadAppointments();
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : Column(
              children: [
                // Filter chips
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filters.map((f) {
                        final count = f == 'All'
                            ? _appointments.length
                            : _appointments.where((a) => a.status == f).length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('$f ($count)'),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: _filter == f ? Colors.white : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                Expanded(
                  child: _filtered.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.event_busy,
                                size: 60,
                                color: AppColors.textGrey,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No appointments found',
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
                            final appt = _filtered[i];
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
                                border: Border(
                                  left: BorderSide(
                                    color: _statusColor(appt.status),
                                    width: 4,
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: AppColors.primary
                                              .withOpacity(0.1),
                                          child: Text(
                                            appt.patientName[0].toUpperCase(),
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                appt.patientName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                '${appt.date} at ${appt.time} • ${appt.duration}min',
                                                style: const TextStyle(
                                                  color: AppColors.textGrey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              Text(
                                                appt.type,
                                                style: const TextStyle(
                                                  color: AppColors.textGrey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _statusColor(
                                              appt.status,
                                            ).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            appt.status,
                                            style: TextStyle(
                                              color: _statusColor(appt.status),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (appt.notes?.isNotEmpty == true) ...[
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[50],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.notes,
                                              size: 14,
                                              color: AppColors.textGrey,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                appt.notes!,
                                                style: const TextStyle(
                                                  color: AppColors.textGrey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (appt.status == 'Pending') ...[
                                          _actionBtn(
                                            'Approve',
                                            AppColors.success,
                                            () async {
                                              await DatabaseHelper.instance
                                                  .updateAppointmentStatus(
                                                    appt.id!,
                                                    'Approved',
                                                  );
                                              _loadAppointments();
                                            },
                                          ),
                                          const SizedBox(width: 6),
                                          _actionBtn(
                                            'Reject',
                                            AppColors.pending,
                                            () async {
                                              await DatabaseHelper.instance
                                                  .updateAppointmentStatus(
                                                    appt.id!,
                                                    'Rejected',
                                                  );
                                              _loadAppointments();
                                            },
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        _iconBtn(
                                          Icons.edit_outlined,
                                          AppColors.primary,
                                          () async {
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AddAppointmentScreen(
                                                      appointment: appt,
                                                    ),
                                              ),
                                            );
                                            _loadAppointments();
                                          },
                                        ),
                                        const SizedBox(width: 6),
                                        _iconBtn(
                                          Icons.delete_outline,
                                          AppColors.pending,
                                          () => _deleteAppointment(appt),
                                        ),
                                      ],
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

  Widget _actionBtn(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
