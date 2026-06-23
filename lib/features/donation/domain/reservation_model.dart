class ReservationModel {
  final String id;
  final String donationId;
  final String donationTitle;
  final String donorName;
  final String pickupLocation;
  final String wilaya;
  final int quantity;
  final int? totalPrice;
  final DateTime pickupTime;
  final DateTime reservedAt;
  final String imageUrl;
  final ReservationStatus status;

  ReservationModel({
    required this.id,
    required this.donationId,
    required this.donationTitle,
    required this.donorName,
    required this.pickupLocation,
    required this.wilaya,
    required this.quantity,
    this.totalPrice,
    required this.pickupTime,
    required this.reservedAt,
    required this.imageUrl,
    this.status = ReservationStatus.confirmed,
  });
}

enum ReservationStatus { confirmed, pickedUp, cancelled }
