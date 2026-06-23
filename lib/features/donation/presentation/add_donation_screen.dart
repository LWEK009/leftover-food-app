import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/donation_provider.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/l10n/app_localizations.dart';
import '../domain/donation_entity.dart';

class AddDonationScreen extends StatefulWidget {
  const AddDonationScreen({super.key});

  @override
  State<AddDonationScreen> createState() => _AddDonationScreenState();
}

class _AddDonationScreenState extends State<AddDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _pickupLocController = TextEditingController();

  FoodCategory _selectedCategory = FoodCategory.meals;
  DonationType _selectedType = DonationType.free;
  String _selectedWilaya = 'الجزائر العاصمة';
  int _availableHours = 3;
  
  final List<String> _availableDietaryTags = ['Halal', 'Vegan', 'Vegetarian', 'Gluten-Free', 'Nut-Free'];
  final List<String> _selectedDietaryTags = [];

  // Image picker
  final ImagePicker _imagePicker = ImagePicker();
  final List<File> _pickedImages = [];

  final List<String> _wilayas = [
    'الجزائر العاصمة', 'وهران', 'قسنطينة', 'سطيف', 'تيزي وزو',
    'بجاية', 'بومرداس', 'عنابة', 'البليدة', 'تلمسان',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _pickupLocController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _pickedImages.add(File(image.path));
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 24),
            const Text('Add Photo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.camera_alt, size: 40, color: AppColors.primary),
                          SizedBox(height: 8),
                          Text('Camera', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.photo_library, size: 40, color: Colors.orange.shade800),
                          const SizedBox(height: 8),
                          Text('Gallery', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      _pickedImages.removeAt(index);
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final donationProvider = Provider.of<DonationProvider>(context, listen: false);
    final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;

    final currentUser = authProvider.currentUser;
    if (currentUser == null) return;

    // Use picked images or fallback to category default
    final List<String> imageUrls = _pickedImages.isNotEmpty
        ? _pickedImages.map((f) => f.path).toList()
        : [_getCategoryImagepath(_selectedCategory)];

    final newDonation = DonationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      donorId: currentUser.id,
      donorName: currentUser.businessName ?? currentUser.name,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory,
      type: _selectedType,
      price: _selectedType == DonationType.discounted ? (double.tryParse(_priceController.text) ?? 0.0) : null,
      quantity: int.tryParse(_quantityController.text) ?? 1,
      availableFrom: DateTime.now(),
      availableUntil: DateTime.now().add(Duration(hours: _availableHours)),
      pickupLocation: _pickupLocController.text.trim(),
      wilaya: _selectedWilaya,
      createdAt: DateTime.now(),
      imageUrls: imageUrls,
      dietaryTags: _selectedDietaryTags,
    );

    donationProvider.addDonation(newDonation);

    // Send a notification
    notifProvider.addNotification(
      title: 'Donation Published! 🎉',
      message: '"${_titleController.text.trim()}" is now live on the feed.',
      icon: Icons.check_circle,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.donationCreated),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  String _getCategoryImagepath(FoodCategory category) {
    switch (category) {
      case FoodCategory.bread: return 'assets/images/bread.png';
      case FoodCategory.meals: return 'assets/images/couscous.png';
      case FoodCategory.packaged: return 'assets/images/packaged.png';
      case FoodCategory.produce: return 'assets/images/vegetables.png';
      case FoodCategory.other: return 'assets/images/pastries.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRTL = Provider.of<LocaleProvider>(context).locale.languageCode == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7F5),
        appBar: AppBar(
          title: Text(l10n.addDonation),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ===== Photo Picker Section =====
                const Text('Photos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // Add Photo Button
                      GestureDetector(
                        onTap: _showImageSourceSheet,
                        child: Container(
                          width: 110,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2, strokeAlign: BorderSide.strokeAlignInside),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 32, color: AppColors.primary),
                              SizedBox(height: 8),
                              Text('Add Photo', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(duration: 300.ms),

                      // Picked images
                      ..._pickedImages.asMap().entries.map((entry) {
                        final index = entry.key;
                        final file = entry.value;
                        return Container(
                          width: 110,
                          margin: const EdgeInsets.only(right: 12),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(file, width: 110, height: 120, fit: BoxFit.cover),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                    child: const Icon(Icons.close, color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.9, 0.9));
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Title Input
                _buildFormField(
                  controller: _titleController,
                  label: l10n.title,
                  hint: l10n.donationTitleHint,
                  icon: Icons.title,
                  validator: (v) => v == null || v.isEmpty ? l10n.emptyFields : null,
                ),
                const SizedBox(height: 16),

                // Description Input
                _buildFormField(
                  controller: _descController,
                  label: l10n.description,
                  hint: l10n.donationDescHint,
                  icon: Icons.description,
                  maxLines: 3,
                  validator: (v) => v == null || v.isEmpty ? l10n.emptyFields : null,
                ),
                const SizedBox(height: 16),

                // Category Dropdown
                DropdownButtonFormField<FoodCategory>(
                  value: _selectedCategory,
                  decoration: _dropdownDecoration(l10n.category, Icons.category),
                  items: [
                    DropdownMenuItem(value: FoodCategory.bread, child: Text(l10n.bread)),
                    DropdownMenuItem(value: FoodCategory.meals, child: Text(l10n.meals)),
                    DropdownMenuItem(value: FoodCategory.packaged, child: Text(l10n.packaged)),
                    DropdownMenuItem(value: FoodCategory.produce, child: Text(l10n.produce)),
                    DropdownMenuItem(value: FoodCategory.other, child: Text(l10n.other)),
                  ],
                  onChanged: (val) { if (val != null) setState(() => _selectedCategory = val); },
                ),
                const SizedBox(height: 16),

                // Dietary Tags
                const Text('Dietary Tags (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableDietaryTags.map((tag) {
                    final isSelected = _selectedDietaryTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: isSelected,
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _selectedDietaryTags.add(tag);
                          } else {
                            _selectedDietaryTags.remove(tag);
                          }
                        });
                      },
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      checkmarkColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.primary : Colors.grey.shade700,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: isSelected ? AppColors.primary : Colors.grey.shade300),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Quantity & Hours Row
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        controller: _quantityController,
                        label: l10n.quantity,
                        hint: '10',
                        icon: Icons.production_quantity_limits,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return l10n.emptyFields;
                          if (int.tryParse(v) == null || int.parse(v) <= 0) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _availableHours,
                        decoration: _dropdownDecoration(l10n.pickupTime, Icons.access_time),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('1h')),
                          DropdownMenuItem(value: 2, child: Text('2h')),
                          DropdownMenuItem(value: 3, child: Text('3h')),
                          DropdownMenuItem(value: 5, child: Text('5h')),
                          DropdownMenuItem(value: 8, child: Text('8h')),
                          DropdownMenuItem(value: 12, child: Text('12h')),
                          DropdownMenuItem(value: 24, child: Text('24h')),
                        ],
                        onChanged: (val) { if (val != null) setState(() => _availableHours = val); },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Wilaya
                DropdownButtonFormField<String>(
                  value: _selectedWilaya,
                  decoration: _dropdownDecoration(l10n.wilaya, Icons.map_outlined),
                  items: _wilayas.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                  onChanged: (val) { if (val != null) setState(() => _selectedWilaya = val); },
                ),
                const SizedBox(height: 16),

                // Pickup Location
                _buildFormField(
                  controller: _pickupLocController,
                  label: l10n.pickupLocation,
                  hint: l10n.pickupLocHint,
                  icon: Icons.location_on,
                  validator: (v) => v == null || v.isEmpty ? l10n.emptyFields : null,
                ),
                const SizedBox(height: 24),

                // Pricing Type
                const Text('Pricing Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildPricingChip(l10n.free, DonationType.free, Icons.volunteer_activism)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildPricingChip(l10n.discounted, DonationType.discounted, Icons.local_offer)),
                  ],
                ),
                if (_selectedType == DonationType.discounted) ...[
                  const SizedBox(height: 16),
                  _buildFormField(
                    controller: _priceController,
                    label: l10n.price,
                    hint: '150',
                    icon: Icons.attach_money,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (_selectedType == DonationType.discounted) {
                        if (v == null || v.isEmpty) return l10n.emptyFields;
                        if (double.tryParse(v) == null || double.parse(v) <= 0) return 'Invalid price';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 40),

                // Submit Button
                ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 4,
                    shadowColor: AppColors.primary.withValues(alpha: 0.4),
                  ),
                  child: Text(l10n.submit.toUpperCase(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPricingChip(String label, DonationType type, IconData icon) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade300, width: 2),
          boxShadow: isSelected
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.grey.shade600, size: 28),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
        validator: validator,
      ),
    );
  }

  InputDecoration _dropdownDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    );
  }
}
