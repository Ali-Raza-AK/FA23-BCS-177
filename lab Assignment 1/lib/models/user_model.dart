class UserModel {
  int? id;
  String name;
  String email;
  String password;
  String? specialization;
  String? phone;
  String? hospital;
  int experience;
  double rating;
  String? profileImage;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.specialization,
    this.phone,
    this.hospital,
    this.experience = 0,
    this.rating = 4.5,
    this.profileImage,
  });

  // SQLite insert ke liye Map mein convert
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
    'specialization': specialization,
    'phone': phone,
    'hospital': hospital,
    'experience': experience,
    'rating': rating,
    'profileImage': profileImage,
  };

  // SQLite se read karke UserModel banao
  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'],
    name: map['name'],
    email: map['email'],
    password: map['password'],
    specialization: map['specialization'],
    phone: map['phone'],
    hospital: map['hospital'],
    experience: map['experience'] ?? 0,
    rating: (map['rating'] ?? 4.5).toDouble(),
    profileImage: map['profileImage'],
  );

  // Copy with updated fields
  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? specialization,
    String? phone,
    String? hospital,
    int? experience,
    double? rating,
    String? profileImage,
  }) => UserModel(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    password: password ?? this.password,
    specialization: specialization ?? this.specialization,
    phone: phone ?? this.phone,
    hospital: hospital ?? this.hospital,
    experience: experience ?? this.experience,
    rating: rating ?? this.rating,
    profileImage: profileImage ?? this.profileImage,
  );
}
