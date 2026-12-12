class UserProfile {
  final String name;
  final String email;
  final String photoUrl;
  const UserProfile({
    required this.name,
    required this.email,
    this.photoUrl = '',
  });

  factory UserProfile.fromMap(Map<String, dynamic> data) => UserProfile(
    name: data['name'] as String? ?? '',
    email: data['email'] as String? ?? '',
    photoUrl: data['photoUrl'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
  };

  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
    return words.isEmpty
        ? '?'
        : words.take(2).map((s) => s[0]).join().toUpperCase();
  }
}
