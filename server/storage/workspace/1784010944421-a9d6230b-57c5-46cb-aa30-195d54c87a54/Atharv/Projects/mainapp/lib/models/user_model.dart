class UserModel {
  final int id;
  final String username;
  final String token;
  final int newProductCreation;
  final int existingProductEdit;

  UserModel({
    required this.id,
    required this.username,
    required this.token,
    required this.newProductCreation,
    required this.existingProductEdit,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      token: map['token'],
      newProductCreation: map['new_product_creation'],
      existingProductEdit: map['existing_product_edit'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'token': token,
      'new_product_creation': newProductCreation,
      'existing_product_edit': existingProductEdit,
    };
  }
}
