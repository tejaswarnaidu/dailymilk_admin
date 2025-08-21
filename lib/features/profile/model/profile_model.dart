class Profile {
  final String username;
  final String password;
  final String mobile;

  Profile({
    required this.username,
    required this.password,
    required this.mobile,
  });

  Profile copyWith({String? password, String? mobile}) {
    return Profile(
      username: username,
      password: password ?? this.password,
      mobile: mobile ?? this.mobile,
    );
  }
}
