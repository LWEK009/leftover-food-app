import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  late Map<String, String> _localizedStrings;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    try {
      String jsonString = await rootBundle.loadString(
        'lib/l10n/app_${locale.languageCode}.arb',
      );
      Map<String, dynamic> jsonMap = json.decode(jsonString);

      _localizedStrings = jsonMap.map((key, value) {
        return MapEntry(key, value.toString());
      });

      return true;
    } catch (e) {
      debugPrint('Error loading translations: $e');
      return false;
    }
  }

  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }

  // Getters for all translations
  String get appName => translate('appName');
  String get welcome => translate('welcome');
  String get getStarted => translate('getStarted');
  String get login => translate('login');
  String get register => translate('register');
  String get phone => translate('phone');
  String get password => translate('password');
  String get name => translate('name');
  String get email => translate('email');
  String get registerOfCommerce => translate('registerOfCommerce');
  String get businessName => translate('businessName');
  String get businessType => translate('businessType');
  String get selectRole => translate('selectRole');
  String get bakery => translate('bakery');
  String get restaurant => translate('restaurant');
  String get family => translate('family');
  String get ngo => translate('ngo');
  String get receiver => translate('receiver');
  String get home => translate('home');
  String get donations => translate('donations');
  String get myDonations => translate('myDonations');
  String get profile => translate('profile');
  String get createDonation => translate('createDonation');
  String get title => translate('title');
  String get description => translate('description');
  String get category => translate('category');
  String get quantity => translate('quantity');
  String get price => translate('price');
  String get free => translate('free');
  String get discounted => translate('discounted');
  String get availableFrom => translate('availableFrom');
  String get availableUntil => translate('availableUntil');
  String get pickupLocation => translate('pickupLocation');
  String get wilaya => translate('wilaya');
  String get bread => translate('bread');
  String get meals => translate('meals');
  String get packaged => translate('packaged');
  String get produce => translate('produce');
  String get other => translate('other');
  String get available => translate('available');
  String get reserved => translate('reserved');
  String get completed => translate('completed');
  String get cancelled => translate('cancelled');
  String get reserve => translate('reserve');
  String get cancel => translate('cancel');
  String get save => translate('save');
  String get submit => translate('submit');
  String get close => translate('close');

  // New translations getters
  String get buyerTab => translate('buyerTab');
  String get b2bTab => translate('b2bTab');
  String get noAccount => translate('noAccount');
  String get alreadyHaveAccount => translate('alreadyHaveAccount');
  String get logout => translate('logout');
  String get invalidCredentials => translate('invalidCredentials');
  String get emptyFields => translate('emptyFields');
  String get phoneExists => translate('phoneExists');
  String get registerSuccess => translate('registerSuccess');
  String get splashSubtitle => translate('splashSubtitle');
  String get selectLanguage => translate('selectLanguage');
  String get myReservations => translate('myReservations');
  String get noReservations => translate('noReservations');
  String get noReservationsSub => translate('noReservationsSub');
  String get reserveSuccess => translate('reserveSuccess');
  String get confirmReservation => translate('confirmReservation');
  String get pickupTime => translate('pickupTime');
  String get totalPrice => translate('totalPrice');
  String get received => translate('received');
  String get cancelReservation => translate('cancelReservation');
  String get cancelConfirm => translate('cancelConfirm');
  String get yesCancel => translate('yesCancel');
  String get no => translate('no');
  String get confirmReceived => translate('confirmReceived');
  String get addDonation => translate('addDonation');
  String get donationTitleHint => translate('donationTitleHint');
  String get donationDescHint => translate('donationDescHint');
  String get quantityHint => translate('quantityHint');
  String get priceHint => translate('priceHint');
  String get pickupLocHint => translate('pickupLocHint');
  String get donationCreated => translate('donationCreated');
  String get onlyB2BCanDeploy => translate('onlyB2BCanDeploy');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ar', 'fr', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
