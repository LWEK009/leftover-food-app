import 'package:khalili_app/core/constants/user_roles.dart';

class UserEntity {
  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final String? email; // For B2C Users
  final String? registerOfCommerce; // For B2B Users
  final String? businessName; // For B2B Users
  final String? address;
  final String? wilaya;
  final bool isAnonymous;
  final List<String> dietaryPreferences;
  final int rescuedMealsCount;

  UserEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.email,
    this.registerOfCommerce,
    this.businessName,
    this.address,
    this.wilaya,
    this.isAnonymous = false,
    this.dietaryPreferences = const [],
    this.rescuedMealsCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role.index,
      'email': email,
      'registerOfCommerce': registerOfCommerce,
      'businessName': businessName,
      'address': address,
      'wilaya': wilaya,
      'isAnonymous': isAnonymous,
      'dietaryPreferences': dietaryPreferences,
      'rescuedMealsCount': rescuedMealsCount,
    };
  }

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      role: UserRole.values[json['role']],
      email: json['email'],
      registerOfCommerce: json['registerOfCommerce'],
      businessName: json['businessName'],
      address: json['address'],
      wilaya: json['wilaya'],
      isAnonymous: json['isAnonymous'] ?? false,
      dietaryPreferences: List<String>.from(json['dietaryPreferences'] ?? []),
      rescuedMealsCount: json['rescuedMealsCount'] ?? 0,
    );
  }
}
