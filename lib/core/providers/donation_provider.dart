import 'package:flutter/material.dart';
import '../../features/donation/domain/donation_entity.dart';
import '../data/mock_data_service.dart';

class DonationProvider extends ChangeNotifier {
  final List<DonationEntity> _donations = [];

  List<DonationEntity> get donations => List.unmodifiable(_donations);

  DonationProvider() {
    _loadInitialDonations();
  }

  void _loadInitialDonations() {
    _donations.addAll(MockDataService.getDonations());
    notifyListeners();
  }

  // Deploy/publish a new donation (B2B user action)
  void addDonation(DonationEntity donation) {
    _donations.insert(0, donation); // Add to the top of the feed
    notifyListeners();
  }

  // Reserve quantity from a donation (B2C user action)
  bool reserveQuantity(String donationId, int quantityToReserve) {
    final index = _donations.indexWhere((d) => d.id == donationId);
    if (index != -1) {
      final donation = _donations[index];
      if (donation.quantity >= quantityToReserve) {
        _donations[index] = DonationEntity(
          id: donation.id,
          donorId: donation.donorId,
          donorName: donation.donorName,
          title: donation.title,
          description: donation.description,
          category: donation.category,
          type: donation.type,
          price: donation.price,
          quantity: donation.quantity - quantityToReserve,
          availableFrom: donation.availableFrom,
          availableUntil: donation.availableUntil,
          pickupLocation: donation.pickupLocation,
          wilaya: donation.wilaya,
          createdAt: donation.createdAt,
          imageUrls: donation.imageUrls,
        );
        notifyListeners();
        return true;
      }
    }
    return false;
  }
}
