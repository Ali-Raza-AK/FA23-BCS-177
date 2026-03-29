class PatientModel {
  int? id;
  int doctorId;
  String name;
  int? age;
  String? gender;
  String? phone;
  String? email;
  String? bloodGroup;
  String? disease;
  String? notes;
  String? profileImage;
  String createdAt;

  PatientModel({
    this.id,
    required this.doctorId,
    required this.name,
    this.age,
    this.gender,
    this.phone,
    this.email,
    this.bloodGroup,
    this.disease,
    this.notes,
    this.profileImage,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'doctorId': doctorId,
    'name': name,
    'age': age,
    'gender': gender,
    'phone': phone,
    'email': email,
    'bloodGroup': bloodGroup,
    'disease': disease,
    'notes': notes,
    'profileImage': profileImage,
    'createdAt': createdAt,
  };

  factory PatientModel.fromMap(Map<String, dynamic> map) => PatientModel(
    id: map['id'],
    doctorId: map['doctorId'],
    name: map['name'],
    age: map['age'],
    gender: map['gender'],
    phone: map['phone'],
    email: map['email'],
    bloodGroup: map['bloodGroup'],
    disease: map['disease'],
    notes: map['notes'],
    profileImage: map['profileImage'],
    createdAt: map['createdAt'],
  );

  PatientModel copyWith({
    int? id,
    int? doctorId,
    String? name,
    int? age,
    String? gender,
    String? phone,
    String? email,
    String? bloodGroup,
    String? disease,
    String? notes,
    String? profileImage,
    String? createdAt,
  }) => PatientModel(
    id: id ?? this.id,
    doctorId: doctorId ?? this.doctorId,
    name: name ?? this.name,
    age: age ?? this.age,
    gender: gender ?? this.gender,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    bloodGroup: bloodGroup ?? this.bloodGroup,
    disease: disease ?? this.disease,
    notes: notes ?? this.notes,
    profileImage: profileImage ?? this.profileImage,
    createdAt: createdAt ?? this.createdAt,
  );
}
