class UserModel {
  final int id;
  final String name;
  final String email;
  final String token;

  UserModel({required this.id, required this.name, required this.email, required this.token});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['first_name'],
      email: json['email'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': name,
      'email': email,
      'token': token,
    };
  }
}
