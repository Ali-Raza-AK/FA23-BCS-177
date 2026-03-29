class AppointmentModel {
  int? id;
  int patientId;
  int doctorId;
  String patientName;
  String date; // Format: 2024-01-15
  String time; // Format: 10:30 AM
  int duration; // Minutes: 15, 30, 45, 60...
  String type; // Consultation, Follow-up, Emergency...
  String status; // Pending, Approved, Rejected
  String? notes;
  String createdAt;

  AppointmentModel({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.date,
    required this.time,
    this.duration = 30,
    this.type = 'Consultation',
    this.status = 'Pending',
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'patientId': patientId,
    'doctorId': doctorId,
    'patientName': patientName,
    'date': date,
    'time': time,
    'duration': duration,
    'type': type,
    'status': status,
    'notes': notes,
    'createdAt': createdAt,
  };

  factory AppointmentModel.fromMap(Map<String, dynamic> map) =>
      AppointmentModel(
        id: map['id'],
        patientId: map['patientId'],
        doctorId: map['doctorId'],
        patientName: map['patientName'],
        date: map['date'],
        time: map['time'],
        duration: map['duration'] ?? 30,
        type: map['type'] ?? 'Consultation',
        status: map['status'] ?? 'Pending',
        notes: map['notes'],
        createdAt: map['createdAt'],
      );

  AppointmentModel copyWith({
    int? id,
    int? patientId,
    int? doctorId,
    String? patientName,
    String? date,
    String? time,
    int? duration,
    String? type,
    String? status,
    String? notes,
    String? createdAt,
  }) => AppointmentModel(
    id: id ?? this.id,
    patientId: patientId ?? this.patientId,
    doctorId: doctorId ?? this.doctorId,
    patientName: patientName ?? this.patientName,
    date: date ?? this.date,
    time: time ?? this.time,
    duration: duration ?? this.duration,
    type: type ?? this.type,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
}
