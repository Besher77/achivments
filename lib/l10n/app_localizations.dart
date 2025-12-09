import 'package:flutter/material.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ar.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }
  
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  static final List<LocalizationsDelegate> localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
  
  static const List<Locale> supportedLocales = [
    Locale('en', ''),
    Locale('ar', ''),
  ];
  
  Map<String, String> get translations {
    switch (locale.languageCode) {
      case 'ar':
        return AppLocalizationsAr.translations;
      default:
        return AppLocalizationsEn.translations;
    }
  }
  
  String translate(String key) {
    return translations[key] ?? key;
  }
  
  // App strings
  String get appName => translate('app_name');
  String get welcome => translate('welcome');
  String get signUp => translate('sign_up');
  String get login => translate('login');
  String get logout => translate('logout');
  String get email => translate('email');
  String get password => translate('password');
  String get confirmPassword => translate('confirm_password');
  String get doesNotMatch => translate('does_not_match');
  String get fullName => translate('full_name');
  String get identityNumber => translate('identity_number');
  String get birthday => translate('birthday');
  String get save => translate('save');
  String get cancel => translate('cancel');
  String get edit => translate('edit');
  String get delete => translate('delete');
  String get add => translate('add');
  String get submit => translate('submit');
  String get home => translate('home');
  String get profile => translate('profile');
  String get settings => translate('settings');
  String get achievements => translate('achievements');
  String get totalAchievements => translate('total_achievements');
  String get myAchievements => translate('my_achievements');
  String get addAchievement => translate('add_achievement');
  String get editAchievement => translate('edit_achievement');
  String get achievementDetails => translate('achievement_details');
  String get title => translate('title');
  String get description => translate('description');
  String get type => translate('type');
  String get stage => translate('stage');
  String get date => translate('date');
  String get attachments => translate('attachments');
  String get tags => translate('tags');
  String get certificate => translate('certificate');
  String get award => translate('award');
  String get project => translate('project');
  String get activity => translate('activity');
  String get other => translate('other');
  String get primary => translate('primary');
  String get intermediate => translate('intermediate');
  String get highSchool => translate('high_school');
  String get language => translate('language');
  String get theme => translate('theme');
  String get light => translate('light');
  String get dark => translate('dark');
  String get arabic => translate('arabic');
  String get english => translate('english');
  String get required => translate('required');
  String get optional => translate('optional');
  String get confirmDelete => translate('confirm_delete');
  String get deleteConfirmationMessage => translate('delete_confirmation_message');
  String get yes => translate('yes');
  String get no => translate('no');
  String get selectImage => translate('select_image');
  String get selectVideo => translate('select_video');
  String get noAchievements => translate('no_achievements');
  String get noAchievementsMessage => translate('no_achievements_message');
  String get loading => translate('loading');
  String get error => translate('error');
  String get success => translate('success');
  String get identityNumberExists => translate('identity_number_exists');
  String get invalidCredentials => translate('invalid_credentials');
  String get somethingWentWrong => translate('something_went_wrong');
  String get selectDate => translate('select_date');
  String get videos => translate('videos');
  String get areYouSure => translate('are_you_sure');
  String get uploading => translate('uploading');
  String get saving => translate('saving');
  String get uploadProgress => translate('upload_progress');
  String get uploadingFiles => translate('uploading_files');
  String get savingAchievement => translate('saving_achievement');
  // Admin strings
  String get adminSignUp => translate('admin_sign_up');
  String get adminDashboard => translate('admin_dashboard');
  String get allUsers => translate('all_users');
  String get userDetails => translate('user_details');
  String get userAchievements => translate('user_achievements');
  String get createUser => translate('create_user');
  String get editUser => translate('edit_user');
  String get deleteUser => translate('delete_user');
  String get deleteUserConfirmation => translate('delete_user_confirmation');
  String get admin => translate('admin');
  String get user => translate('user');
  String get role => translate('role');
  String get noUsers => translate('no_users');
  String get noUsersMessage => translate('no_users_message');
  String get userCreated => translate('user_created');
  String get userUpdated => translate('user_updated');
  String get userDeleted => translate('user_deleted');
  String get viewAchievements => translate('view_achievements');
  String get createAchievementForUser => translate('create_achievement_for_user');
  String get editAchievementForUser => translate('edit_achievement_for_user');
  String get deleteAchievementForUser => translate('delete_achievement_for_user');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
