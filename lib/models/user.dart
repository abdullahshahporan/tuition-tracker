class AppUser {
  final String email;
  final String password;

  AppUser({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        email: json['email'] ?? '',
        password: json['password'] ?? '',
      );

  AppUser copyWith({String? email, String? password}) =>
      AppUser(
        email: email ?? this.email,
        password: password ?? this.password,
      );
}
