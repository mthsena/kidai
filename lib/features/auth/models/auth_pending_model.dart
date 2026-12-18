class AuthPendingModel {
  final String email;
  final String code;

  const AuthPendingModel({
    required this.email,
    required this.code,
  });

  factory AuthPendingModel.empty() {
    return const AuthPendingModel(email: '', code: '');
  }

  bool get isEmpty {
    return email.isEmpty;
  }
}
