class UserModel {
  final int id;
  final String name;
  final String email;
  final String? avatarUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:        json['id'],
      name:      json['name'] ?? '',
      email:     json['email'] ?? '',
      avatarUrl: json['avatar_url'],
    );
  }
}
