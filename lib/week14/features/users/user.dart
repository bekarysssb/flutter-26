class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.company,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    // num, not int: a JSON number may arrive as 1 or 1.0.
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    email: json['email'] as String,
    company:
        (json['company'] as Map<String, dynamic>?)?['name'] as String? ?? '',
  );

  final int id;
  final String name;
  final String email;
  final String company;
}
