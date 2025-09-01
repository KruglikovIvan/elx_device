class AuthResult {
  const AuthResult({required this.ok, this.message, this.token});
  final bool ok;
  final String? message;
  final String? token;
}