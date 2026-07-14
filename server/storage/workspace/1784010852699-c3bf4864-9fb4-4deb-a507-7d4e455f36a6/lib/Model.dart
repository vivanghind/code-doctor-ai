class User {
  final int? id;
  final String username;
  final String profilePic;

  User({
    this.id,
    required this.username,
    required this.profilePic,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'profilePic': profilePic,
    };
  }

  static User fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      profilePic: map['profilePic'],
    );
  }
}
