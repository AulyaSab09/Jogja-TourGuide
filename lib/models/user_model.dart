class User {
  final int? id;
  final String username;
  final String email;
  final String password;
  final String? fullName;
  final String? phone;
  final String? nationality;
  final String? gender;
  final String? dob;
  final String? photoPath;

  User({
    this.id,
    required this.username,
    required this.email,
    required this.password,
    this.fullName,
    this.phone,
    this.nationality,
    this.gender,
    this.dob,
    this.photoPath,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      password: map['password'],
      fullName: map['full_name'],
      phone: map['phone'],
      nationality: map['nationality'],
      gender: map['gender'],
      dob: map['dob'],
      photoPath: map['photo_path'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'full_name': fullName,
      'phone': phone,
      'nationality': nationality,
      'gender': gender,
      'dob': dob,
      'photo_path': photoPath,
    };
  }
}
