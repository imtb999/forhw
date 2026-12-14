/// A signed-in shopper. The token is kept only in encrypted secure storage.
class UserSession {
  const UserSession({
    required this.name,
    required this.email,
    required this.token,
  });

  final String name;
  final String email;
  final String token;
}
