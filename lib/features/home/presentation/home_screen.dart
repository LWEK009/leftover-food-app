import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/donation_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/user_roles.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../donation/domain/donation_entity.dart';
import '../../donation/presentation/reservations_tracking_screen.dart';
import '../../donation/presentation/reservation_dialog.dart';
import '../../donation/presentation/add_donation_screen.dart';
import '../../auth/presentation/auth_screen.dart';
import '../../auth/presentation/edit_profile_screen.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/services/reservation_service.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isRTL = localeProvider.locale.languageCode == 'ar';

    final user = authProvider.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isB2B = user.role != UserRole.receiver;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7F5), // Ultra light grey/green bg
        extendBody: true, // This is key for the floating nav bar
        body: _buildBody(l10n, user, isB2B),
        floatingActionButton: isB2B && _currentIndex == 0
            ? Padding(
                padding: const EdgeInsets.only(bottom: 80.0), // Above nav bar
                child: FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const AddDonationScreen()),
                    );
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: Text(l10n.createDonation, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  backgroundColor: AppColors.primary,
                  elevation: 8,
                ).animate().scale(begin: const Offset(0.8, 0.8), duration: 500.ms, curve: Curves.easeOutBack),
              )
            : null,
        bottomNavigationBar: _buildPremiumFloatingNavBar(l10n, isB2B),
      ),
    );
  }

  Widget _buildPremiumFloatingNavBar(AppLocalizations l10n, bool isB2B) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, l10n.home),
                  _buildNavItem(1, isB2B ? Icons.storefront : Icons.volunteer_activism, 
                                   isB2B ? Icons.storefront_outlined : Icons.volunteer_activism_outlined, 
                                   isB2B ? l10n.myDonations : l10n.donations),
                  _buildNavItem(2, Icons.receipt_long, Icons.receipt_long_outlined, l10n.myReservations),
                  _buildNavItem(3, Icons.person, Icons.person_outline, l10n.profile),
                ],
              ),
            ),
          ),
        ),
      ).animate().slideY(begin: 1.0, duration: 600.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected ? AppColors.primary : Colors.grey.shade400,
              size: 26,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ).animate().fadeIn(duration: 200.ms).slideX(begin: 0.2),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, user, bool isB2B) {
    Widget content;
    switch (_currentIndex) {
      case 0:
        content = _buildHomeTab(l10n, user);
        break;
      case 1:
        content = isB2B ? _buildMyDonationsTab(l10n, user) : _buildDonationsTab(l10n);
        break;
      case 2:
        content = const ReservationsTrackingScreen();
        break;
      case 3:
        content = _buildProfileTab(l10n, user);
        break;
      default:
        content = _buildHomeTab(l10n, user);
    }
    
    // Add padding to bottom to avoid overlapping with floating nav bar
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: KeyedSubtree(
        key: ValueKey<int>(_currentIndex),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 90.0),
          child: content,
        ),
      ),
    );
  }

  Widget _buildHomeTab(AppLocalizations l10n, user) {
    final donationProvider = Provider.of<DonationProvider>(context);
    
    // Filter active donations based on Dietary Preferences
    final activeDonations = donationProvider.donations.where((d) {
      if (d.quantity <= 0) return false;
      
      if (user.dietaryPreferences.isEmpty) return true; // No preferences set

      // Check if donation has ANY of the user's preferred tags
      // If the donation has NO tags, we might want to exclude it if the user has strict preferences.
      for (final pref in user.dietaryPreferences) {
        if (d.dietaryTags.contains(pref)) return true;
      }
      return false; // Does not match dietary preferences
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          floating: false,
          pinned: true,
          backgroundColor: AppColors.primary,
          elevation: 0,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Abstract background pattern
                Positioned(
                  right: -50,
                  top: -50,
                  child: Container(
                    width: 250, height: 250,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.1)),
                  ),
                ),
                Positioned(
                  left: -80,
                  bottom: -20,
                  child: Container(
                    width: 200, height: 200,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 70, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8)]),
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                              child: Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            ),
                          ),
                          Consumer<NotificationProvider>(
                            builder: (context, notifProvider, child) {
                              return Stack(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.notifications_active_outlined, color: Colors.white, size: 28),
                                    onPressed: () => _showNotificationsSheet(context),
                                  ),
                                  if (notifProvider.unreadCount > 0)
                                    Positioned(
                                      right: 8,
                                      top: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '${notifProvider.unreadCount}',
                                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text('${l10n.welcome},', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                      Text(user.businessName ?? user.name, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.restaurant, color: Colors.white, size: 20),
                            const SizedBox(width: 10),
                            Text('${activeDonations.length} ${l10n.available} Donations', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'Recommended for you',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade900),
            ),
          ),
        ),
        activeDonations.isEmpty
            ? SliverToBoxAdapter(
                child: SizedBox(
                  height: 300,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lunch_dining_outlined, size: 90, color: Colors.grey.shade300)
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .moveY(begin: 0, end: -12, duration: 1500.ms, curve: Curves.easeInOut)
                            .then()
                            .shimmer(duration: 1200.ms, color: AppColors.primary.withValues(alpha: 0.3)),
                        const SizedBox(height: 20),
                        Text('No donations available right now', style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Check back soon!', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return _DonationCard(donation: activeDonations[index])
                          .animate()
                          .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 100 * index))
                          .slideY(begin: 0.1, duration: 400.ms, curve: Curves.easeOutQuad);
                    },
                    childCount: activeDonations.length,
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildMyDonationsTab(AppLocalizations l10n, user) {
    final donationProvider = Provider.of<DonationProvider>(context);
    final myDonations = donationProvider.donations.where((d) => d.donorId == user.id).toList();

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Icon(Icons.storefront, color: AppColors.primary, size: 32),
                const SizedBox(width: 12),
                Text('${l10n.myDonations} (${myDonations.length})', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
          ),
        ),
        Expanded(
          child: myDonations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.storefront_outlined, size: 90, color: Colors.grey.shade300)
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .moveY(begin: 0, end: -12, duration: 1500.ms, curve: Curves.easeInOut)
                          .then()
                          .shimmer(duration: 1200.ms, color: AppColors.primary.withValues(alpha: 0.3)),
                      const SizedBox(height: 20),
                      Text('No donations published yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Tap + to create your first donation', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: myDonations.length,
                  itemBuilder: (context, index) {
                    final donation = myDonations[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: Icon(_getCategoryIcon(donation.category), color: AppColors.primary),
                        ),
                        title: Text(donation.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text('${donation.quantity} units left • ${donation.wilaya}', style: TextStyle(color: Colors.grey.shade600)),
                        ),
                        trailing: Chip(
                          label: Text(donation.type == DonationType.free ? l10n.free : '${donation.price} DA', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          backgroundColor: donation.type == DonationType.free ? AppColors.freeTag : AppColors.discountTag,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide.none),
                        ),
                      ),
                    ).animate().fadeIn().slideX(begin: 0.05);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDonationsTab(AppLocalizations l10n) {
    final reservations = ReservationService.getReservations();

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Icon(Icons.shopping_bag_outlined, color: AppColors.primary, size: 32),
                const SizedBox(width: 12),
                Text('My Reservations (${reservations.length})', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
          ),
        ),
        Expanded(
          child: reservations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.volunteer_activism, size: 100, color: Colors.grey.shade300)
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .moveY(begin: 0, end: -12, duration: 1500.ms, curve: Curves.easeInOut)
                          .then()
                          .shimmer(duration: 1200.ms, color: AppColors.primary.withValues(alpha: 0.3)),
                      const SizedBox(height: 24),
                      Text('No reservations yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Go to the Home feed to rescue some food!', style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: reservations.length,
                  itemBuilder: (context, index) {
                    final res = reservations[index];
                    return GestureDetector(
                      onTap: () => _showQRCodeDialog(context, res),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  res.imageUrl,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => Container(
                                    width: 70, height: 70,
                                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                                    child: const Icon(Icons.restaurant, color: AppColors.primary),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(res.donationTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 6),
                                    Text('From: ${res.donorName}', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.inventory_2_outlined, size: 14, color: Colors.orange.shade700),
                                        const SizedBox(width: 4),
                                        Text('Qty: ${res.quantity}', style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.bold, fontSize: 12)),
                                        const SizedBox(width: 12),
                                        Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade500),
                                        const SizedBox(width: 4),
                                        Flexible(child: Text(res.pickupLocation, style: TextStyle(color: Colors.grey.shade500, fontSize: 12), overflow: TextOverflow.ellipsis)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.qr_code_2, color: AppColors.primary, size: 28),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn().slideX(begin: 0.05);
                  },
                ),
        ),
      ],
    );
  }

  void _showQRCodeDialog(BuildContext context, ReservationModel reservation) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 40, spreadRadius: 5),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.verified, color: AppColors.primary, size: 36),
                ),
                const SizedBox(height: 16),
                const Text('Pickup QR Code', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Show this to ${reservation.donorName}', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                const SizedBox(height: 24),
                
                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 2),
                  ),
                  child: QrImageView(
                    data: 'KHALILI-RES-${reservation.id}-${reservation.donationId}-QTY${reservation.quantity}',
                    version: QrVersions.auto,
                    size: 200,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.roundedOuter, color: Color(0xFF006D44)),
                    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.roundedOutsideCorners, color: Color(0xFF004D2E)),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Reservation details
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _qrDetailRow(Icons.restaurant, reservation.donationTitle),
                      const SizedBox(height: 10),
                      _qrDetailRow(Icons.inventory_2_outlined, 'Quantity: ${reservation.quantity}'),
                      const SizedBox(height: 10),
                      _qrDetailRow(Icons.location_on_outlined, reservation.pickupLocation),
                      if (reservation.totalPrice != null) ...[
                        const SizedBox(height: 10),
                        _qrDetailRow(Icons.payments_outlined, '${reservation.totalPrice} DA'),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _qrDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
      ],
    );
  }

  Widget _buildProfileTab(AppLocalizations l10n, user) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile Header
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 40, left: 24, right: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, Color(0xFF0F9D58)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
            ),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 8))],
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ),
                ).animate().scale(curve: Curves.easeOutBack, duration: 600.ms),
                const SizedBox(height: 16),
                Text(user.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                  child: Text(user.role == UserRole.receiver ? 'Normal User' : 'B2B Partner', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // GAMIFICATION BADGES
                Text('Gamification', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueGrey.shade800)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: user.rescuedMealsCount >= 50
                              ? Colors.blue.withValues(alpha: 0.1)
                              : user.rescuedMealsCount >= 10
                                  ? Colors.amber.withValues(alpha: 0.1)
                                  : Colors.grey.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.workspace_premium,
                          size: 40,
                          color: user.rescuedMealsCount >= 50
                              ? Colors.blue
                              : user.rescuedMealsCount >= 10
                                  ? Colors.amber
                                  : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.rescuedMealsCount >= 50 ? 'Gold Food Hero' : user.rescuedMealsCount >= 10 ? 'Silver Food Hero' : 'Bronze Food Hero',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${user.rescuedMealsCount} Meals Rescued',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                Text('Account Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueGrey.shade800)),
                const SizedBox(height: 16),
                _buildPremiumInfoTile(Icons.phone_iphone, l10n.phone, user.phone),
                if (user.email != null) _buildPremiumInfoTile(Icons.alternate_email, l10n.email, user.email!),
                if (user.businessName != null) _buildPremiumInfoTile(Icons.storefront, l10n.businessName, user.businessName!),
                if (user.registerOfCommerce != null) _buildPremiumInfoTile(Icons.badge_outlined, l10n.registerOfCommerce, user.registerOfCommerce!),
                
                const SizedBox(height: 32),
                Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueGrey.shade800)),
                const SizedBox(height: 16),
                
                // Language Selector
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.language, color: AppColors.primary),
                    ),
                    title: Text(l10n.selectLanguage, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: DropdownButton<String>(
                      value: localeProvider.locale.languageCode,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                      onChanged: (String? value) {
                        if (value != null) localeProvider.setLocale(Locale(value));
                      },
                      items: const [
                        DropdownMenuItem(value: 'ar', child: Text('العربية', style: TextStyle(fontWeight: FontWeight.bold))),
                        DropdownMenuItem(value: 'fr', child: Text('Français', style: TextStyle(fontWeight: FontWeight.bold))),
                        DropdownMenuItem(value: 'en', child: Text('English', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Edit Profile Button (B2B only)
                if (user.role != UserRole.receiver) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
                    },
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.1)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 4,
                      shadowColor: Colors.blueGrey.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ],
                
                // Logout Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await authProvider.logout();
                      if (!mounted) return;
                      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const AuthScreen()));
                    },
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: Text(l10n.logout, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.1)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 4,
                      shadowColor: Colors.redAccent.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumInfoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(FoodCategory category) {
    switch (category) {
      case FoodCategory.bread: return Icons.bakery_dining;
      case FoodCategory.meals: return Icons.restaurant;
      case FoodCategory.packaged: return Icons.inventory_2;
      case FoodCategory.produce: return Icons.local_florist;
      case FoodCategory.other: return Icons.cake;
    }
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Consumer<NotificationProvider>(
          builder: (context, notifProvider, child) {
            final notifications = notifProvider.notifications;
            
            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: const BoxDecoration(
                color: Color(0xFFF5F7F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Notifications', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        if (notifications.isNotEmpty)
                          TextButton(
                            onPressed: () => notifProvider.markAllAsRead(),
                            child: const Text('Mark all as read', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: notifications.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey.shade300),
                                const SizedBox(height: 16),
                                Text('No notifications yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: notifications.length,
                            itemBuilder: (context, index) {
                              final notif = notifications[index];
                              return GestureDetector(
                                onTap: () => notifProvider.markAsRead(notif.id),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: notif.isRead ? Colors.white : AppColors.primary.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(20),
                                    border: notif.isRead ? null : Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: notif.isRead ? Colors.grey.shade100 : AppColors.primary.withValues(alpha: 0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(notif.icon, color: notif.isRead ? Colors.grey : AppColors.primary),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(notif.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: notif.isRead ? Colors.grey.shade700 : Colors.black)),
                                            const SizedBox(height: 4),
                                            Text(notif.message, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                                            const SizedBox(height: 8),
                                            Text('Just now', style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
                                          ],
                                        ),
                                      ),
                                      if (!notif.isRead)
                                        Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _DonationCard extends StatelessWidget {
  final DonationEntity donation;

  const _DonationCard({required this.donation});

  @override
  Widget build(BuildContext context) {
    final hoursRemaining = donation.availableUntil.difference(DateTime.now()).inHours;
    final l10n = AppLocalizations.of(context)!;
    
    // Dynamic Pricing Logic (Idea 2)
    double currentPrice = donation.price ?? 0;
    if (donation.type == DonationType.discounted) {
      final totalHours = donation.availableUntil.difference(donation.availableFrom).inHours;
      if (totalHours > 0 && hoursRemaining >= 0) {
        final hoursPassed = totalHours - hoursRemaining;
        final discountFactor = (hoursPassed * 0.1).clamp(0.0, 0.5); // Max 50% extra dynamic discount
        currentPrice = currentPrice * (1.0 - discountFactor);
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Edge to edge image header
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Stack(
              children: [
                donation.imageUrls.first.startsWith('http')
                    ? Image.network(
                        donation.imageUrls.first,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: double.infinity, height: 220, color: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.restaurant, size: 60, color: AppColors.primary),
                        ),
                      )
                    : Image.asset(
                        donation.imageUrls.first,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: double.infinity, height: 220, color: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.restaurant, size: 60, color: AppColors.primary),
                        ),
                      ),
                // Gradient overlay
                Container(
                  width: double.infinity, height: 220,
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)])),
                ),
                Positioned(
                  top: 16, right: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: donation.type == DonationType.free ? AppColors.freeTag.withValues(alpha: 0.9) : AppColors.discountTag.withValues(alpha: 0.9),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          donation.type == DonationType.free ? l10n.free : '${currentPrice.toInt()} DA',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 16, left: 16, right: 16,
                  child: Text(
                    donation.title,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: const Icon(Icons.storefront, color: AppColors.primary, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(donation.donorName, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 14, color: Colors.orange.shade800),
                          const SizedBox(width: 4),
                          Text('${donation.quantity} units', style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  donation.description,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 15, height: 1.4),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 20),
                
                // Logistics info
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 20, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(child: Text('${donation.pickupLocation} • ${donation.wilaya}', style: TextStyle(fontSize: 14, color: Colors.grey.shade800, fontWeight: FontWeight.w500))),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.timer_outlined, size: 20, color: hoursRemaining < 2 ? AppColors.error : Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hoursRemaining <= 0 ? 'Expiring soon' : 'Available for $hoursRemaining hours',
                        style: TextStyle(fontSize: 14, color: hoursRemaining < 2 ? AppColors.error : Colors.grey.shade800, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Premium Reserve Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        barrierColor: Colors.black87, // Darker premium backdrop
                        builder: (context) => ReservationDialog(donation: donation),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 4,
                      shadowColor: AppColors.primary.withValues(alpha: 0.4),
                    ),
                    child: Text(
                      l10n.reserve.toUpperCase(),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
