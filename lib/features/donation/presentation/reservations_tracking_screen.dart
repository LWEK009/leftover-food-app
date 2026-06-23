import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../domain/reservation_model.dart';
import '../../../core/services/reservation_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/l10n/app_localizations.dart';

class ReservationsTrackingScreen extends StatefulWidget {
  const ReservationsTrackingScreen({super.key});

  @override
  State<ReservationsTrackingScreen> createState() =>
      _ReservationsTrackingScreenState();
}

class _ReservationsTrackingScreenState
    extends State<ReservationsTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRTL = Provider.of<LocaleProvider>(context).locale.languageCode == 'ar';
    final reservations = ReservationService.getReservations();

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FBF9),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          title: Text(
            l10n.myReservations,
            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        body: reservations.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 90,
                      color: Colors.grey.shade300,
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .moveY(begin: 0, end: -12, duration: 1500.ms, curve: Curves.easeInOut)
                        .then()
                        .shimmer(duration: 1200.ms, color: AppColors.primary.withValues(alpha: 0.3)),
                    const SizedBox(height: 16),
                    Text(
                      l10n.noReservations,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 8),
                    Text(
                      l10n.noReservationsSub,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 400.ms),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: reservations.length,
                itemBuilder: (context, index) {
                  return _ReservationCard(
                    reservation: reservations[index],
                    onStatusChanged: () => setState(() {}),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 50 * index))
                      .slideY(begin: 0.05, duration: 400.ms, delay: Duration(milliseconds: 50 * index));
                },
              ),
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  final VoidCallback onStatusChanged;

  const _ReservationCard({
    required this.reservation,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hoursUntilPickup = reservation.pickupTime.difference(DateTime.now()).inHours;
    final minutesUntilPickup = reservation.pickupTime.difference(DateTime.now()).inMinutes;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image header with status badge
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Stack(
              children: [
                Image.asset(
                  reservation.imageUrl,
                  width: double.infinity,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 120,
                      color: AppColors.primary.withValues(alpha: 0.05),
                      child: const Icon(Icons.restaurant, size: 50, color: AppColors.primary),
                    );
                  },
                ),
                // Status badge
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(reservation.status),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_getStatusIcon(reservation.status), size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          _getStatusText(context, reservation.status),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and donor
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reservation.donationTitle,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            reservation.donorName,
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${reservation.quantity} ${l10n.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),

                // Location
                Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${reservation.pickupLocation} • ${reservation.wilaya}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Pickup time
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: hoursUntilPickup < 2 ? AppColors.error : AppColors.success,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        minutesUntilPickup < 60
                            ? 'Within $minutesUntilPickup minutes'
                            : hoursUntilPickup < 24
                                ? 'Within $hoursUntilPickup hours'
                                : 'Within ${(hoursUntilPickup / 24).floor()} days',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: hoursUntilPickup < 2 ? AppColors.error : AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),

                if (reservation.totalPrice != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.discountTag.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.totalPrice, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text(
                          '${reservation.totalPrice} DA',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.discountTag),
                        ),
                      ],
                    ),
                  ),
                ],

                if (reservation.status == ReservationStatus.confirmed) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showCancelDialog(context),
                          icon: const Icon(Icons.cancel_outlined, size: 16),
                          label: Text(l10n.cancelReservation, style: const TextStyle(fontSize: 13)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ReservationService.updateReservationStatus(
                              reservation.id,
                              ReservationStatus.pickedUp,
                            );
                            onStatusChanged();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.confirmReceived),
                                backgroundColor: AppColors.success,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.white),
                          label: Text(l10n.received, style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.cancelReservation, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(l10n.cancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(l10n.no),
          ),
          ElevatedButton(
            onPressed: () {
              ReservationService.cancelReservation(reservation.id);
              Navigator.pop(c);
              onStatusChanged();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.cancelReservation),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(l10n.yesCancel),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.confirmed:
        return AppColors.success;
      case ReservationStatus.pickedUp:
        return AppColors.primary;
      case ReservationStatus.cancelled:
        return AppColors.error;
    }
  }

  IconData _getStatusIcon(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.confirmed:
        return Icons.check_circle;
      case ReservationStatus.pickedUp:
        return Icons.task_alt;
      case ReservationStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getStatusText(BuildContext context, ReservationStatus status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case ReservationStatus.confirmed:
        return l10n.reserved;
      case ReservationStatus.pickedUp:
        return l10n.completed;
      case ReservationStatus.cancelled:
        return l10n.cancelled;
    }
  }
}
