enum DonationType { free, discounted }

enum DonationStatus { available, reserved, completed, cancelled }

enum FoodCategory { bread, meals, packaged, produce, other }

class DonationEntity {
  final String id;
  final String donorId;
  final String donorName;
  final String title;
  final String description;
  final FoodCategory category;
  final DonationType type;
  final double? price;
  final int quantity;
  final DateTime availableFrom;
  final DateTime availableUntil;
  final String pickupLocation;
  final String wilaya;
  final DonationStatus status;
  final List<String> imageUrls;
  final List<String> dietaryTags;
  final DateTime createdAt;

  DonationEntity({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    this.price,
    required this.quantity,
    required this.availableFrom,
    required this.availableUntil,
    required this.pickupLocation,
    required this.wilaya,
    this.status = DonationStatus.available,
    this.imageUrls = const [],
    this.dietaryTags = const [],
    required this.createdAt,
  });
}
