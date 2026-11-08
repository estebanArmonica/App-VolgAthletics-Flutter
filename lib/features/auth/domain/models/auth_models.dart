class UserData {
  final String nombre;
  final String email;
  final List<String> roles;

  UserData({
    required this.nombre,
    required this.email,
    required this.roles,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      nombre: json['nombre'] ?? '',
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }
}

class LoginResponse {
  final String token;
  final UserData user;

  LoginResponse({required this.token, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] ?? '',
      user: UserData(
        nombre: json['nombre'] ?? '',
        email: json['email'] ?? '',
        roles: List<String>.from(json['roles'] ?? []),
      ),
    );
  }
}