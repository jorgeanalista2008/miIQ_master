class UserModel {
  final int? id;
  final String name;
  final int age;
  final String gender; // 'M', 'F', 'OTHER'
  final DateTime createdAt;

  UserModel({
    this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      age: map['age'] as int,
      gender: map['gender'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
