class CareProfile {
  const CareProfile({
    required this.id,
    required this.displayName,
    required this.createdAt,
  });

  final int id;
  final String displayName;
  final DateTime createdAt;

  factory CareProfile.fromMap(Map<String, Object?> map) => CareProfile(
    id: map['id']! as int,
    displayName: map['display_name']! as String,
    createdAt: DateTime.parse(map['created_at']! as String),
  );
}
