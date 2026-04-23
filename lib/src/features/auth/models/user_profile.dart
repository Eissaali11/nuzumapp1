class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    this.role,
  });

  final int id;
  final String username;
  final String displayName;
  final String? role;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final parsedId = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;

    final username = (json['username'] ?? json['email'] ?? '') as String;
    final fullName = (json['full_name'] ?? json['name'] ?? '').toString();

    return UserProfile(
      id: parsedId,
      username: username,
      displayName: fullName.isEmpty ? username : fullName,
      role: json['role']?.toString(),
    );
  }
}
