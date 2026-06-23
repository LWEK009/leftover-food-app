import 'package:khalili_app/features/donation/domain/reservation_model.dart';

class ReservationService {
  static final List<ReservationModel> _reservations = [];

  static List<ReservationModel> getReservations() {
    return List.unmodifiable(_reservations);
  }

  static void addReservation(ReservationModel reservation) {
    _reservations.insert(0, reservation); // Add to front for newest first
  }

  static void updateReservationStatus(String id, ReservationStatus status) {
    final index = _reservations.indexWhere((r) => r.id == id);
    if (index != -1) {
      final reservation = _reservations[index];
      _reservations[index] = ReservationModel(
        id: reservation.id,
        donationId: reservation.donationId,
        donationTitle: reservation.donationTitle,
        donorName: reservation.donorName,
        pickupLocation: reservation.pickupLocation,
        wilaya: reservation.wilaya,
        quantity: reservation.quantity,
        totalPrice: reservation.totalPrice,
        pickupTime: reservation.pickupTime,
        reservedAt: reservation.reservedAt,
        imageUrl: reservation.imageUrl,
        status: status,
      );
    }
  }

  static void cancelReservation(String id) {
    updateReservationStatus(id, ReservationStatus.cancelled);
  }
}
