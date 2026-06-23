enum UserRole { bakery, restaurant, family, ngo, receiver }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.bakery:
        return 'Bakery';
      case UserRole.restaurant:
        return 'Restaurant';
      case UserRole.family:
        return 'Family';
      case UserRole.ngo:
        return 'NGO';
      case UserRole.receiver:
        return 'Receiver';
    }
  }
}
