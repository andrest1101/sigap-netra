import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('id')];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'SIGAP-NETRA'**
  String get appTitle;

  /// No description provided for @commonRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi'**
  String get commonConfirm;

  /// No description provided for @commonBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get commonNext;

  /// No description provided for @commonFilter.
  ///
  /// In id, this message translates to:
  /// **'Saring'**
  String get commonFilter;

  /// No description provided for @commonRefresh.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get commonRefresh;

  /// No description provided for @commonYes.
  ///
  /// In id, this message translates to:
  /// **'Ya'**
  String get commonYes;

  /// No description provided for @commonUnknown.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get commonUnknown;

  /// No description provided for @commonSeeAll.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua'**
  String get commonSeeAll;

  /// No description provided for @commonSeeDetail.
  ///
  /// In id, this message translates to:
  /// **'Lihat detail'**
  String get commonSeeDetail;

  /// No description provided for @commonLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lagi'**
  String get commonLoadMore;

  /// No description provided for @commonDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get commonDone;

  /// No description provided for @stateLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat data...'**
  String get stateLoading;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data'**
  String get stateEmptyTitle;

  /// No description provided for @stateEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Data akan muncul di sini setelah perangkat mengirim pembacaan.'**
  String get stateEmptyBody;

  /// No description provided for @stateErrorTitle.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorBody.
  ///
  /// In id, this message translates to:
  /// **'Data tidak dapat dimuat. Periksa koneksi Anda lalu coba lagi.'**
  String get stateErrorBody;

  /// No description provided for @stateErrorPermissionDenied.
  ///
  /// In id, this message translates to:
  /// **'Anda tidak memiliki akses ke data ini.'**
  String get stateErrorPermissionDenied;

  /// No description provided for @stateErrorUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Layanan tidak dapat dihubungi saat ini.'**
  String get stateErrorUnavailable;

  /// No description provided for @stateErrorNotFound.
  ///
  /// In id, this message translates to:
  /// **'Data yang Anda cari tidak ditemukan.'**
  String get stateErrorNotFound;

  /// No description provided for @stateErrorResourceExhausted.
  ///
  /// In id, this message translates to:
  /// **'Kuota layanan habis. Coba lagi nanti.'**
  String get stateErrorResourceExhausted;

  /// No description provided for @stateErrorUnknown.
  ///
  /// In id, this message translates to:
  /// **'Kesalahan tidak diketahui. Coba lagi.'**
  String get stateErrorUnknown;

  /// No description provided for @offlineBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Mode luring'**
  String get offlineBannerTitle;

  /// No description provided for @offlineBannerBody.
  ///
  /// In id, this message translates to:
  /// **'Data mungkin sudah tidak terbaru.'**
  String get offlineBannerBody;

  /// No description provided for @offlineBannerCached.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan data dari cache perangkat.'**
  String get offlineBannerCached;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navValidation.
  ///
  /// In id, this message translates to:
  /// **'Validasi'**
  String get navValidation;

  /// No description provided for @navHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get navHistory;

  /// No description provided for @navDevices.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get navDevices;

  /// No description provided for @loginOrDivider.
  ///
  /// In id, this message translates to:
  /// **'atau'**
  String get loginOrDivider;

  /// No description provided for @loginEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email Anda'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHintLogin.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kata sandi'**
  String get loginPasswordHintLogin;

  /// No description provided for @loginRememberMe.
  ///
  /// In id, this message translates to:
  /// **'Ingat saya'**
  String get loginRememberMe;

  /// No description provided for @loginForgotPassword.
  ///
  /// In id, this message translates to:
  /// **'Lupa kata sandi?'**
  String get loginForgotPassword;

  /// No description provided for @loginEmailNotRegistered.
  ///
  /// In id, this message translates to:
  /// **'Email ini belum terdaftar.'**
  String get loginEmailNotRegistered;

  /// No description provided for @loginSignInWithEmail.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan email'**
  String get loginSignInWithEmail;

  /// No description provided for @loginSignInWithGoogle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google'**
  String get loginSignInWithGoogle;

  /// No description provided for @loginSignOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get loginSignOut;

  /// No description provided for @loginPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 6 karakter.'**
  String get loginPasswordHint;

  /// No description provided for @loginInvalidEmail.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid.'**
  String get loginInvalidEmail;

  /// No description provided for @loginWrongPassword.
  ///
  /// In id, this message translates to:
  /// **'Email atau kata sandi salah.'**
  String get loginWrongPassword;

  /// No description provided for @loginTooManyAttempts.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak percobaan. Coba lagi nanti.'**
  String get loginTooManyAttempts;

  /// No description provided for @loginAccountDisabled.
  ///
  /// In id, this message translates to:
  /// **'Akun ini dinonaktifkan.'**
  String get loginAccountDisabled;

  /// No description provided for @loginEmailInUse.
  ///
  /// In id, this message translates to:
  /// **'Email ini sudah terdaftar.'**
  String get loginEmailInUse;

  /// No description provided for @loginWeakPassword.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi terlalu lemah.'**
  String get loginWeakPassword;

  /// No description provided for @loginRequiredField.
  ///
  /// In id, this message translates to:
  /// **'Wajib diisi.'**
  String get loginRequiredField;

  /// No description provided for @loginWelcomeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk memantau perangkat SIGAP-NETRA.'**
  String get loginWelcomeSubtitle;

  /// No description provided for @loginHeroPointMoney.
  ///
  /// In id, this message translates to:
  /// **'Bacaan uang & teks'**
  String get loginHeroPointMoney;

  /// No description provided for @loginHeroPointValidate.
  ///
  /// In id, this message translates to:
  /// **'Validasi oleh pendamping'**
  String get loginHeroPointValidate;

  /// No description provided for @loginHeroPointPrivate.
  ///
  /// In id, this message translates to:
  /// **'Tanpa video, audio, GPS'**
  String get loginHeroPointPrivate;

  /// No description provided for @loginNoAccount.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun?'**
  String get loginNoAccount;

  /// No description provided for @loginSignUpLink.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get loginSignUpLink;

  /// No description provided for @loginContinueAsGuest.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan sebagai tamu'**
  String get loginContinueAsGuest;

  /// No description provided for @loginPasswordMismatch.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi tidak cocok.'**
  String get loginPasswordMismatch;

  /// No description provided for @loginPasswordTooShort.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 6 karakter.'**
  String get loginPasswordTooShort;

  /// No description provided for @loginSignUpTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat akun'**
  String get loginSignUpTitle;

  /// No description provided for @loginSignUpSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar untuk memantau perangkat SIGAP-NETRA.'**
  String get loginSignUpSubtitle;

  /// No description provided for @loginNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama (opsional)'**
  String get loginNameLabel;

  /// No description provided for @loginNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama panggilan Anda'**
  String get loginNameHint;

  /// No description provided for @loginConfirmPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi'**
  String get loginConfirmPasswordLabel;

  /// No description provided for @loginCreateAccount.
  ///
  /// In id, this message translates to:
  /// **'Buat akun'**
  String get loginCreateAccount;

  /// No description provided for @loginPrivacyNote.
  ///
  /// In id, this message translates to:
  /// **'Hanya email untuk login perangkat. Tanpa video, audio, atau lokasi.'**
  String get loginPrivacyNote;

  /// No description provided for @signUpEyebrow.
  ///
  /// In id, this message translates to:
  /// **'AKUN PENDAMPING'**
  String get signUpEyebrow;

  /// No description provided for @signUpTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat akun pendamping'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola perangkat dan validasi bacaan SIGAP-NETRA dari mana saja, tanpa mengubah cara kerja perangkat.'**
  String get signUpSubtitle;

  /// No description provided for @signUpBenefitMonitor.
  ///
  /// In id, this message translates to:
  /// **'Pantau perangkat'**
  String get signUpBenefitMonitor;

  /// No description provided for @signUpBenefitValidate.
  ///
  /// In id, this message translates to:
  /// **'Validasi bacaan'**
  String get signUpBenefitValidate;

  /// No description provided for @signUpBenefitHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat aman'**
  String get signUpBenefitHistory;

  /// No description provided for @signUpSectionAccount.
  ///
  /// In id, this message translates to:
  /// **'DETAIL AKUN'**
  String get signUpSectionAccount;

  /// No description provided for @signUpPasswordHelper.
  ///
  /// In id, this message translates to:
  /// **'Minimal 6 karakter.'**
  String get signUpPasswordHelper;

  /// No description provided for @signUpSubmit.
  ///
  /// In id, this message translates to:
  /// **'Buat akun'**
  String get signUpSubmit;

  /// No description provided for @signUpHaveAccount.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun?'**
  String get signUpHaveAccount;

  /// No description provided for @signUpSignInLink.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get signUpSignInLink;

  /// No description provided for @signUpPrivacyTitle.
  ///
  /// In id, this message translates to:
  /// **'Privasi tetap terjaga'**
  String get signUpPrivacyTitle;

  /// No description provided for @signUpPrivacyBody.
  ///
  /// In id, this message translates to:
  /// **'Akun hanya dipakai untuk masuk. Kami tidak mengunggah video, audio, atau lokasi.'**
  String get signUpPrivacyBody;

  /// No description provided for @loginGuestFailed.
  ///
  /// In id, this message translates to:
  /// **'Masuk tamu gagal. Coba lagi nanti.'**
  String get loginGuestFailed;

  /// No description provided for @loginSignUpFailed.
  ///
  /// In id, this message translates to:
  /// **'Pendaftaran gagal. Coba lagi nanti.'**
  String get loginSignUpFailed;

  /// No description provided for @loginShowPassword.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan kata sandi'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan kata sandi'**
  String get loginHidePassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Lupa Kata Sandi?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email Anda, dan kami akan mengirimkan tautan untuk mereset kata sandi.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordSend.
  ///
  /// In id, this message translates to:
  /// **'Kirim tautan reset'**
  String get forgotPasswordSend;

  /// No description provided for @forgotPasswordBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke login'**
  String get forgotPasswordBack;

  /// No description provided for @forgotPasswordInfo.
  ///
  /// In id, this message translates to:
  /// **'Pastikan email yang Anda masukkan sudah terdaftar di SIGAP-NETRA.'**
  String get forgotPasswordInfo;

  /// No description provided for @forgotPasswordSentTitle.
  ///
  /// In id, this message translates to:
  /// **'Tautan reset dikirim'**
  String get forgotPasswordSentTitle;

  /// No description provided for @forgotPasswordSentBody.
  ///
  /// In id, this message translates to:
  /// **'Kami mengirim tautan reset ke {email}. Periksa kotak masuk atau folder spam Anda.'**
  String forgotPasswordSentBody(Object email);

  /// No description provided for @forgotPasswordResend.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang tautan'**
  String get forgotPasswordResend;

  /// No description provided for @forgotPasswordResendDone.
  ///
  /// In id, this message translates to:
  /// **'Tautan reset dikirim ulang.'**
  String get forgotPasswordResendDone;

  /// No description provided for @onboardingSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai sekarang'**
  String get onboardingStart;

  /// No description provided for @onboardingPageIndicator.
  ///
  /// In id, this message translates to:
  /// **'Halaman {current} dari {total}'**
  String onboardingPageIndicator(Object current, Object total);

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In id, this message translates to:
  /// **'Kontrol Perangkat, Kapan Saja, di Mana Saja'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In id, this message translates to:
  /// **'Pantau dan kendalikan kacamata SIGAP-NETRA melalui aplikasi dengan mudah.'**
  String get onboardingSlide1Body;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In id, this message translates to:
  /// **'Pantau Status secara Real-Time'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In id, this message translates to:
  /// **'Lihat status perangkat, level baterai, dan aktivitas terbaru secara langsung.'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In id, this message translates to:
  /// **'Validasi & Kelola Lebih Lengkap'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In id, this message translates to:
  /// **'Cek hasil pembacaan, kelola pengaturan, dan lihat riwayat aktivitas perangkat.'**
  String get onboardingSlide3Body;

  /// No description provided for @homeTitle.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get homeTitle;

  /// No description provided for @homeHeaderTagline.
  ///
  /// In id, this message translates to:
  /// **'Pantau, validasi, dan kelola perangkat'**
  String get homeHeaderTagline;

  /// No description provided for @homeGreetingEyebrow.
  ///
  /// In id, this message translates to:
  /// **'SIGAP-NETRA'**
  String get homeGreetingEyebrow;

  /// No description provided for @homeGreetingTitle.
  ///
  /// In id, this message translates to:
  /// **'Selamat Datang!'**
  String get homeGreetingTitle;

  /// No description provided for @homeGreetingBody.
  ///
  /// In id, this message translates to:
  /// **'Pantau perangkat SIGAP-NETRA secara real-time dari mana saja.'**
  String get homeGreetingBody;

  /// No description provided for @homeDeviceConnected.
  ///
  /// In id, this message translates to:
  /// **'Perangkat Terhubung'**
  String get homeDeviceConnected;

  /// No description provided for @homeDeviceDisconnected.
  ///
  /// In id, this message translates to:
  /// **'Perangkat Terputus'**
  String get homeDeviceDisconnected;

  /// No description provided for @homeDeviceUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status perangkat belum diketahui'**
  String get homeDeviceUnknown;

  /// No description provided for @homeLastActiveBanner.
  ///
  /// In id, this message translates to:
  /// **'Terakhir aktif {time}'**
  String homeLastActiveBanner(Object time);

  /// No description provided for @homeActivityMoneyTitle.
  ///
  /// In id, this message translates to:
  /// **'Uang Terdeteksi'**
  String get homeActivityMoneyTitle;

  /// No description provided for @homeActivityTextTitle.
  ///
  /// In id, this message translates to:
  /// **'Teks Terbaca'**
  String get homeActivityTextTitle;

  /// No description provided for @homeSyncNow.
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan sekarang'**
  String get homeSyncNow;

  /// No description provided for @homeSyncShort.
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan'**
  String get homeSyncShort;

  /// No description provided for @homeRecentActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas terbaru'**
  String get homeRecentActivity;

  /// No description provided for @homeNoDevicesTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perangkat'**
  String get homeNoDevicesTitle;

  /// No description provided for @homeNoDevicesBody.
  ///
  /// In id, this message translates to:
  /// **'Daftarkan perangkat pertama Anda melalui menu Perangkat.'**
  String get homeNoDevicesBody;

  /// No description provided for @homeAccuracyLabel.
  ///
  /// In id, this message translates to:
  /// **'Akurasi'**
  String get homeAccuracyLabel;

  /// No description provided for @homeKpiTotal.
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get homeKpiTotal;

  /// No description provided for @homeKpiSample.
  ///
  /// In id, this message translates to:
  /// **'dari sampel terbaru'**
  String get homeKpiSample;

  /// No description provided for @homeKpiAccuracy.
  ///
  /// In id, this message translates to:
  /// **'Kecocokan'**
  String get homeKpiAccuracy;

  /// No description provided for @homePendingLabel.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get homePendingLabel;

  /// No description provided for @homeAccuracyFromCount.
  ///
  /// In id, this message translates to:
  /// **'dari {count} validasi'**
  String homeAccuracyFromCount(int count);

  /// No description provided for @homeNoValidation.
  ///
  /// In id, this message translates to:
  /// **'Belum ada validasi'**
  String get homeNoValidation;

  /// No description provided for @homeTodayBreakdown.
  ///
  /// In id, this message translates to:
  /// **'{money} uang · {text} teks'**
  String homeTodayBreakdown(int money, int text);

  /// No description provided for @homeEmptyActivityTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas'**
  String get homeEmptyActivityTitle;

  /// No description provided for @homeEmptyActivityBody.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan terbaru dari perangkat akan muncul di sini.'**
  String get homeEmptyActivityBody;

  /// No description provided for @statusOnline.
  ///
  /// In id, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In id, this message translates to:
  /// **'Terputus'**
  String get statusOffline;

  /// No description provided for @statusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get statusPending;

  /// No description provided for @statusMatch.
  ///
  /// In id, this message translates to:
  /// **'Cocok'**
  String get statusMatch;

  /// No description provided for @statusMismatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak cocok'**
  String get statusMismatch;

  /// No description provided for @statusUnvalidated.
  ///
  /// In id, this message translates to:
  /// **'Belum'**
  String get statusUnvalidated;

  /// No description provided for @statusWarning.
  ///
  /// In id, this message translates to:
  /// **'Perlu perhatian'**
  String get statusWarning;

  /// No description provided for @statusError.
  ///
  /// In id, this message translates to:
  /// **'Gangguan'**
  String get statusError;

  /// No description provided for @validationTitle.
  ///
  /// In id, this message translates to:
  /// **'Validasi'**
  String get validationTitle;

  /// No description provided for @validationHeaderSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pastikan hasil deteksi sesuai'**
  String get validationHeaderSubtitle;

  /// No description provided for @validationReadingTitle.
  ///
  /// In id, this message translates to:
  /// **'Hasil Pembacaan'**
  String get validationReadingTitle;

  /// No description provided for @validationConfidenceLabel.
  ///
  /// In id, this message translates to:
  /// **'Keyakinan'**
  String get validationConfidenceLabel;

  /// No description provided for @validationDistanceLabel.
  ///
  /// In id, this message translates to:
  /// **'Jarak'**
  String get validationDistanceLabel;

  /// No description provided for @validationReadAtLabel.
  ///
  /// In id, this message translates to:
  /// **'Dibaca'**
  String get validationReadAtLabel;

  /// No description provided for @validationInfoNote.
  ///
  /// In id, this message translates to:
  /// **'Validasi tersimpan di riwayat untuk analisis lanjut.'**
  String get validationInfoNote;

  /// No description provided for @validationMarkMatch.
  ///
  /// In id, this message translates to:
  /// **'Cocok'**
  String get validationMarkMatch;

  /// No description provided for @validationMarkMismatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak cocok'**
  String get validationMarkMismatch;

  /// No description provided for @validationUndo.
  ///
  /// In id, this message translates to:
  /// **'Batalkan validasi'**
  String get validationUndo;

  /// No description provided for @validationUndoDone.
  ///
  /// In id, this message translates to:
  /// **'Validasi dibatalkan.'**
  String get validationUndoDone;

  /// No description provided for @validationResetAll.
  ///
  /// In id, this message translates to:
  /// **'Reset semua validasi'**
  String get validationResetAll;

  /// No description provided for @validationResetAllConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Reset semua validasi?'**
  String get validationResetAllConfirmTitle;

  /// No description provided for @validationResetAllConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Semua penanda Cocok dan Tidak cocok akan dihapus. Tindakan ini tidak dapat dibatalkan.'**
  String get validationResetAllConfirmBody;

  /// No description provided for @validationConfidenceNoValue.
  ///
  /// In id, this message translates to:
  /// **'Keyakinan tidak tersedia'**
  String get validationConfidenceNoValue;

  /// No description provided for @historyTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get historyTitle;

  /// No description provided for @historyHeaderSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua hasil pembacaan'**
  String get historyHeaderSubtitle;

  /// No description provided for @historyTypeMoney.
  ///
  /// In id, this message translates to:
  /// **'Uang'**
  String get historyTypeMoney;

  /// No description provided for @historyTypeText.
  ///
  /// In id, this message translates to:
  /// **'Teks'**
  String get historyTypeText;

  /// No description provided for @historyToday.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get historyToday;

  /// No description provided for @historyLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lagi'**
  String get historyLoadMore;

  /// No description provided for @historyEndOfList.
  ///
  /// In id, this message translates to:
  /// **'Inilah seluruh riwayat.'**
  String get historyEndOfList;

  /// No description provided for @historyDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus pembacaan ini?'**
  String get historyDeleteTitle;

  /// No description provided for @historyDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan dan thumbnail terkait akan dihapus permanen.'**
  String get historyDeleteBody;

  /// No description provided for @historyDeletedNamed.
  ///
  /// In id, this message translates to:
  /// **'{label} dihapus dari riwayat.'**
  String historyDeletedNamed(String label);

  /// No description provided for @historyResetDone.
  ///
  /// In id, this message translates to:
  /// **'Status validasi direset.'**
  String get historyResetDone;

  /// No description provided for @historyActionFailed.
  ///
  /// In id, this message translates to:
  /// **'Tindakan gagal. Periksa koneksi lalu coba lagi.'**
  String get historyActionFailed;

  /// No description provided for @historyDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail pembacaan'**
  String get historyDetailTitle;

  /// No description provided for @historyRecognitionResult.
  ///
  /// In id, this message translates to:
  /// **'Hasil pengenalan'**
  String get historyRecognitionResult;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pembacaan'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Riwayat akan muncul setelah perangkat mengirim pembacaan pertama.'**
  String get historyEmptyBody;

  /// No description provided for @historyNoDeviceTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perangkat terhubung'**
  String get historyNoDeviceTitle;

  /// No description provided for @historyNoDeviceBody.
  ///
  /// In id, this message translates to:
  /// **'Riwayat membaca dari kacamata SIGAP-NETRA. Hubungkan perangkat dulu untuk melihat pembacaan.'**
  String get historyNoDeviceBody;

  /// No description provided for @historyNoDeviceAction.
  ///
  /// In id, this message translates to:
  /// **'Buka Perangkat'**
  String get historyNoDeviceAction;

  /// No description provided for @historyFilterShowAll.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan semua'**
  String get historyFilterShowAll;

  /// No description provided for @devicesTitle.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get devicesTitle;

  /// No description provided for @devicesHeaderSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau koneksi dan kontrol perangkat'**
  String get devicesHeaderSubtitle;

  /// No description provided for @devicesEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perangkat'**
  String get devicesEmptyTitle;

  /// No description provided for @devicesEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan perangkat untuk mulai memantau.'**
  String get devicesEmptyBody;

  /// No description provided for @devicesMultipleNote.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan perangkat utama dari {count} perangkat.'**
  String devicesMultipleNote(int count);

  /// No description provided for @deviceDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail perangkat'**
  String get deviceDetailTitle;

  /// No description provided for @deviceInfoTitle.
  ///
  /// In id, this message translates to:
  /// **'Informasi perangkat'**
  String get deviceInfoTitle;

  /// No description provided for @deviceActionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get deviceActionsTitle;

  /// No description provided for @deviceLogActionTitle.
  ///
  /// In id, this message translates to:
  /// **'Log koneksi'**
  String get deviceLogActionTitle;

  /// No description provided for @deviceQrActionBody.
  ///
  /// In id, this message translates to:
  /// **'Hubungkan kacamata ke jaringan lewat QR.'**
  String get deviceQrActionBody;

  /// No description provided for @deviceControlActionBody.
  ///
  /// In id, this message translates to:
  /// **'Kirim perintah dan atur volume dari jauh.'**
  String get deviceControlActionBody;

  /// No description provided for @deviceLogActionBody.
  ///
  /// In id, this message translates to:
  /// **'Buka kejadian koneksi dan riwayat perintah.'**
  String get deviceLogActionBody;

  /// No description provided for @deviceFirmwareLabel.
  ///
  /// In id, this message translates to:
  /// **'Versi firmware'**
  String get deviceFirmwareLabel;

  /// No description provided for @deviceModelLabel.
  ///
  /// In id, this message translates to:
  /// **'Model'**
  String get deviceModelLabel;

  /// No description provided for @deviceWifiLabel.
  ///
  /// In id, this message translates to:
  /// **'Wi-Fi'**
  String get deviceWifiLabel;

  /// No description provided for @deviceBootCountLabel.
  ///
  /// In id, this message translates to:
  /// **'Jumlah boot'**
  String get deviceBootCountLabel;

  /// No description provided for @deviceRemoteControl.
  ///
  /// In id, this message translates to:
  /// **'Kontrol jarak jauh'**
  String get deviceRemoteControl;

  /// No description provided for @deviceAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah perangkat'**
  String get deviceAdd;

  /// No description provided for @deviceThumbnailOn.
  ///
  /// In id, this message translates to:
  /// **'Thumbnail diunggah'**
  String get deviceThumbnailOn;

  /// No description provided for @deviceThumbnailOff.
  ///
  /// In id, this message translates to:
  /// **'Thumbnail tidak diunggah'**
  String get deviceThumbnailOff;

  /// No description provided for @provisioningTitle.
  ///
  /// In id, this message translates to:
  /// **'Pasang Wi-Fi'**
  String get provisioningTitle;

  /// No description provided for @provisioningTargetDevice.
  ///
  /// In id, this message translates to:
  /// **'Perangkat tujuan'**
  String get provisioningTargetDevice;

  /// No description provided for @provisioningSectionNetwork.
  ///
  /// In id, this message translates to:
  /// **'Jaringan tujuan'**
  String get provisioningSectionNetwork;

  /// No description provided for @provisioningIntro.
  ///
  /// In id, this message translates to:
  /// **'Pindai QR ini dengan kamera kacamata untuk menghubungkan perangkat ke Wi-Fi.'**
  String get provisioningIntro;

  /// No description provided for @provisioningSsidLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Wi-Fi (SSID)'**
  String get provisioningSsidLabel;

  /// No description provided for @provisioningPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi Wi-Fi'**
  String get provisioningPasswordLabel;

  /// No description provided for @provisioningPasswordHelper.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter.'**
  String get provisioningPasswordHelper;

  /// No description provided for @provisioningShowPassword.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan kata sandi'**
  String get provisioningShowPassword;

  /// No description provided for @provisioningWaiting.
  ///
  /// In id, this message translates to:
  /// **'Menunggu perangkat terhubung...'**
  String get provisioningWaiting;

  /// No description provided for @provisioningSuccess.
  ///
  /// In id, this message translates to:
  /// **'Perangkat berhasil terhubung.'**
  String get provisioningSuccess;

  /// No description provided for @provisioningInvalidSsid.
  ///
  /// In id, this message translates to:
  /// **'Nama Wi-Fi tidak valid.'**
  String get provisioningInvalidSsid;

  /// No description provided for @provisioningPasswordTooShort.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi Wi-Fi minimal 8 karakter.'**
  String get provisioningPasswordTooShort;

  /// No description provided for @provisioningPasswordNotStored.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi tidak disimpan di aplikasi.'**
  String get provisioningPasswordNotStored;

  /// No description provided for @provisioningPrivacyTitle.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi tetap aman'**
  String get provisioningPrivacyTitle;

  /// No description provided for @provisioningQrTitle.
  ///
  /// In id, this message translates to:
  /// **'Pindai dengan kamera kacamata'**
  String get provisioningQrTitle;

  /// No description provided for @provisioningQrFallback.
  ///
  /// In id, this message translates to:
  /// **'QR memakai format Wi-Fi standar. Bila alat tidak membacanya, masukkan Wi-Fi lewat layar sentuh alat.'**
  String get provisioningQrFallback;

  /// No description provided for @provisioningWaitingChecklistTitle.
  ///
  /// In id, this message translates to:
  /// **'Sambil menunggu, pastikan:'**
  String get provisioningWaitingChecklistTitle;

  /// No description provided for @provisioningWaitingChecklistOne.
  ///
  /// In id, this message translates to:
  /// **'Kacamata menyala dan kamera tidak tertutup.'**
  String get provisioningWaitingChecklistOne;

  /// No description provided for @provisioningWaitingChecklistTwo.
  ///
  /// In id, this message translates to:
  /// **'QR terlihat jelas oleh kamera alat.'**
  String get provisioningWaitingChecklistTwo;

  /// No description provided for @provisioningWaitingChecklistThree.
  ///
  /// In id, this message translates to:
  /// **'Nama jaringan dan kata sandi sudah benar.'**
  String get provisioningWaitingChecklistThree;

  /// No description provided for @provisioningSuccessHint.
  ///
  /// In id, this message translates to:
  /// **'Alat sudah mengirim detak dari jaringan ini. Layar ini bisa ditutup.'**
  String get provisioningSuccessHint;

  /// No description provided for @provisioningTimeoutTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum tersambung'**
  String get provisioningTimeoutTitle;

  /// No description provided for @provisioningTimeoutBody.
  ///
  /// In id, this message translates to:
  /// **'Alat belum mengirim detak dalam 2 menit. Periksa nama jaringan dan kata sandi, lalu coba lagi.'**
  String get provisioningTimeoutBody;

  /// No description provided for @commandsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kontrol jarak jauh'**
  String get commandsTitle;

  /// No description provided for @commandsQuickActions.
  ///
  /// In id, this message translates to:
  /// **'Aksi cepat'**
  String get commandsQuickActions;

  /// No description provided for @commandsHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat perintah'**
  String get commandsHistoryTitle;

  /// No description provided for @commandsNoDeviceTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perangkat dipilih'**
  String get commandsNoDeviceTitle;

  /// No description provided for @commandsNoDeviceBody.
  ///
  /// In id, this message translates to:
  /// **'Pilih perangkat di tab Perangkat sebelum mengirim perintah.'**
  String get commandsNoDeviceBody;

  /// No description provided for @commandsOpenDevices.
  ///
  /// In id, this message translates to:
  /// **'Buka Perangkat'**
  String get commandsOpenDevices;

  /// No description provided for @commandsSyncNowBody.
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan pembacaan terbaru.'**
  String get commandsSyncNowBody;

  /// No description provided for @commandsSpeakTextBody.
  ///
  /// In id, this message translates to:
  /// **'Bacakan teks lewat speaker.'**
  String get commandsSpeakTextBody;

  /// No description provided for @commandsSetVolumeBody.
  ///
  /// In id, this message translates to:
  /// **'Atur level suara perangkat.'**
  String get commandsSetVolumeBody;

  /// No description provided for @commandsRestartBody.
  ///
  /// In id, this message translates to:
  /// **'Mulai ulang setelah konfirmasi.'**
  String get commandsRestartBody;

  /// No description provided for @commandsReprovisionBody.
  ///
  /// In id, this message translates to:
  /// **'Ganti jaringan lewat QR.'**
  String get commandsReprovisionBody;

  /// No description provided for @commandsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perintah'**
  String get commandsEmptyTitle;

  /// No description provided for @commandsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Perintah yang Anda kirim dari aplikasi akan muncul di sini.'**
  String get commandsEmptyBody;

  /// No description provided for @commandsSyncNow.
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan sekarang'**
  String get commandsSyncNow;

  /// No description provided for @commandsSyncNowShort.
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan'**
  String get commandsSyncNowShort;

  /// No description provided for @commandsSpeakText.
  ///
  /// In id, this message translates to:
  /// **'Ucapkan teks'**
  String get commandsSpeakText;

  /// No description provided for @commandsSetVolume.
  ///
  /// In id, this message translates to:
  /// **'Atur volume'**
  String get commandsSetVolume;

  /// No description provided for @commandsRestart.
  ///
  /// In id, this message translates to:
  /// **'Mulai ulang'**
  String get commandsRestart;

  /// No description provided for @commandsReprovision.
  ///
  /// In id, this message translates to:
  /// **'Pasang ulang Wi-Fi'**
  String get commandsReprovision;

  /// No description provided for @commandsSpeakTextLabel.
  ///
  /// In id, this message translates to:
  /// **'Teks untuk diucapkan'**
  String get commandsSpeakTextLabel;

  /// No description provided for @commandsVolumeLabel.
  ///
  /// In id, this message translates to:
  /// **'Volume'**
  String get commandsVolumeLabel;

  /// No description provided for @commandsStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get commandsStatusPending;

  /// No description provided for @commandsStatusSent.
  ///
  /// In id, this message translates to:
  /// **'Terkirim'**
  String get commandsStatusSent;

  /// No description provided for @commandsStatusAcked.
  ///
  /// In id, this message translates to:
  /// **'Diterima'**
  String get commandsStatusAcked;

  /// No description provided for @commandsStatusDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get commandsStatusDone;

  /// No description provided for @commandsStatusFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal'**
  String get commandsStatusFailed;

  /// No description provided for @commandsConfirmRestartTitle.
  ///
  /// In id, this message translates to:
  /// **'Mulai ulang perangkat?'**
  String get commandsConfirmRestartTitle;

  /// No description provided for @commandsConfirmRestartBody.
  ///
  /// In id, this message translates to:
  /// **'Kacamata akan berhenti sejenak dan perlu dipakai kembali.'**
  String get commandsConfirmRestartBody;

  /// No description provided for @commandsSent.
  ///
  /// In id, this message translates to:
  /// **'Perintah dikirim.'**
  String get commandsSent;

  /// No description provided for @commandsSendFailed.
  ///
  /// In id, this message translates to:
  /// **'Perintah gagal dikirim. Coba lagi.'**
  String get commandsSendFailed;

  /// No description provided for @commandsWaitingForDevice.
  ///
  /// In id, this message translates to:
  /// **'Menunggu alat · {time}'**
  String commandsWaitingForDevice(String time);

  /// No description provided for @commandsVolumeValue.
  ///
  /// In id, this message translates to:
  /// **'Volume {level}'**
  String commandsVolumeValue(int level);

  /// No description provided for @commandsDeviceOnlineNote.
  ///
  /// In id, this message translates to:
  /// **'Alat terhubung. Perintah dikirim segera.'**
  String get commandsDeviceOnlineNote;

  /// No description provided for @commandsDeviceOfflineNote.
  ///
  /// In id, this message translates to:
  /// **'Alat tidak terhubung. Perintah diantre sampai alat tersambung kembali.'**
  String get commandsDeviceOfflineNote;

  /// No description provided for @commandsPendingNotice.
  ///
  /// In id, this message translates to:
  /// **'{count} perintah menunggu alat.'**
  String commandsPendingNotice(int count);

  /// No description provided for @commandsHistoryLoaded.
  ///
  /// In id, this message translates to:
  /// **'{count} perintah terbaru dimuat.'**
  String commandsHistoryLoaded(int count);

  /// No description provided for @commandsSummaryWaiting.
  ///
  /// In id, this message translates to:
  /// **'Menunggu · {count}'**
  String commandsSummaryWaiting(int count);

  /// No description provided for @commandsSummaryDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai · {count}'**
  String commandsSummaryDone(int count);

  /// No description provided for @commandsSummaryFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal · {count}'**
  String commandsSummaryFailed(int count);

  /// No description provided for @commandsEmptyAction.
  ///
  /// In id, this message translates to:
  /// **'Kirim perintah pertama'**
  String get commandsEmptyAction;

  /// No description provided for @commandsDetailSpeakText.
  ///
  /// In id, this message translates to:
  /// **'Teks: “{text}”'**
  String commandsDetailSpeakText(String text);

  /// No description provided for @eventsTitle.
  ///
  /// In id, this message translates to:
  /// **'Koneksi & kontrol'**
  String get eventsTitle;

  /// No description provided for @eventsTabLabel.
  ///
  /// In id, this message translates to:
  /// **'Koneksi'**
  String get eventsTabLabel;

  /// No description provided for @eventsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan'**
  String get eventsEmptyTitle;

  /// No description provided for @eventsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Catatan koneksi dan sistem perangkat akan muncul di sini.'**
  String get eventsEmptyBody;

  /// No description provided for @eventsNoDeviceBody.
  ///
  /// In id, this message translates to:
  /// **'Pilih perangkat di tab Perangkat untuk melihat log koneksi.'**
  String get eventsNoDeviceBody;

  /// No description provided for @eventsBackToRealtime.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke realtime'**
  String get eventsBackToRealtime;

  /// No description provided for @eventsBrowsingHistory.
  ///
  /// In id, this message translates to:
  /// **'Menjelajah riwayat · {severity}'**
  String eventsBrowsingHistory(String severity);

  /// No description provided for @eventsOpenControl.
  ///
  /// In id, this message translates to:
  /// **'Buka kontrol'**
  String get eventsOpenControl;

  /// No description provided for @eventsSeverityInfo.
  ///
  /// In id, this message translates to:
  /// **'Info'**
  String get eventsSeverityInfo;

  /// No description provided for @eventsSeverityWarning.
  ///
  /// In id, this message translates to:
  /// **'Peringatan'**
  String get eventsSeverityWarning;

  /// No description provided for @eventsSeverityError.
  ///
  /// In id, this message translates to:
  /// **'Gangguan'**
  String get eventsSeverityError;

  /// No description provided for @eventsCategoryNetwork.
  ///
  /// In id, this message translates to:
  /// **'Jaringan'**
  String get eventsCategoryNetwork;

  /// No description provided for @eventsCategoryCommand.
  ///
  /// In id, this message translates to:
  /// **'Perintah'**
  String get eventsCategoryCommand;

  /// No description provided for @eventsCategorySystem.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get eventsCategorySystem;

  /// No description provided for @eventsCategoryReading.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan'**
  String get eventsCategoryReading;

  /// No description provided for @eventsCategoryGeneral.
  ///
  /// In id, this message translates to:
  /// **'Kejadian'**
  String get eventsCategoryGeneral;

  /// No description provided for @eventsLatestNote.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan {count} kejadian terbaru. Pilih saringan untuk menjelajah lebih jauh.'**
  String eventsLatestNote(int count);

  /// No description provided for @eventsAllLoaded.
  ///
  /// In id, this message translates to:
  /// **'Semua kejadian pada saringan ini sudah dimuat.'**
  String get eventsAllLoaded;

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// No description provided for @settingsUploadThumbnails.
  ///
  /// In id, this message translates to:
  /// **'Kirim thumbnail pembacaan'**
  String get settingsUploadThumbnails;

  /// No description provided for @settingsUploadThumbnailsBody.
  ///
  /// In id, this message translates to:
  /// **'Thumbnail adalah satu-satunya gambar yang dapat dikirim. Ukurannya dibatasi 200 KB dan tidak menyertakan video atau audio.'**
  String get settingsUploadThumbnailsBody;

  /// No description provided for @settingsUploadThumbnailsConsentTitle.
  ///
  /// In id, this message translates to:
  /// **'Izinkan pengiriman thumbnail?'**
  String get settingsUploadThumbnailsConsentTitle;

  /// No description provided for @settingsUploadThumbnailsConsentBody.
  ///
  /// In id, this message translates to:
  /// **'Thumbnail berisi Potongan gambar pembacaan dan dapat memuat informasi pribadi. Video, audio, dan lokasi tidak pernah dikirim.'**
  String get settingsUploadThumbnailsConsentBody;

  /// No description provided for @settingsUploadsManageOnDevice.
  ///
  /// In id, this message translates to:
  /// **'Pengunggahan diatur di dokumen perangkat, bukan di aplikasi ini.'**
  String get settingsUploadsManageOnDevice;

  /// No description provided for @settingsDeveloperMode.
  ///
  /// In id, this message translates to:
  /// **'Mode pengembang'**
  String get settingsDeveloperMode;

  /// No description provided for @settingsDeveloperModeBody.
  ///
  /// In id, this message translates to:
  /// **'Gunakan data simulasi tanpa perangkat keras dan tanpa Firebase.'**
  String get settingsDeveloperModeBody;

  /// No description provided for @settingsAppliesAfterRestart.
  ///
  /// In id, this message translates to:
  /// **'Berlaku setelah aplikasi dimulai ulang.'**
  String get settingsAppliesAfterRestart;

  /// No description provided for @settingsVersion.
  ///
  /// In id, this message translates to:
  /// **'Versi'**
  String get settingsVersion;

  /// No description provided for @settingsSignedOutAsGuest.
  ///
  /// In id, this message translates to:
  /// **'Tamu (belum masuk)'**
  String get settingsSignedOutAsGuest;

  /// No description provided for @settingsSignOutConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari aplikasi?'**
  String get settingsSignOutConfirmTitle;

  /// No description provided for @settingsSignOutConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Anda perlu masuk lagi untuk melihat data perangkat.'**
  String get settingsSignOutConfirmBody;

  /// No description provided for @sharingConsentTitle.
  ///
  /// In id, this message translates to:
  /// **'Izinkan berbagi data ini?'**
  String get sharingConsentTitle;

  /// No description provided for @sharingConsentBody.
  ///
  /// In id, this message translates to:
  /// **'Teks hasil pengenalan dapat memuat informasi pribadi. Data yang dibagikan tidak menyimpan foto, video, atau lokasi.'**
  String get sharingConsentBody;

  /// No description provided for @sharingAction.
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get sharingAction;

  /// No description provided for @sharingShareText.
  ///
  /// In id, this message translates to:
  /// **'Hasil pengenalan SIGAP-NETRA'**
  String get sharingShareText;

  /// No description provided for @sharingEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada data untuk dibagikan.'**
  String get sharingEmpty;

  /// No description provided for @sharingSummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan SIGAP-NETRA'**
  String get sharingSummaryTitle;

  /// No description provided for @sharingSummaryTotal.
  ///
  /// In id, this message translates to:
  /// **'Total: {count} pembacaan'**
  String sharingSummaryTotal(int count);

  /// No description provided for @sharingSummaryBreakdown.
  ///
  /// In id, this message translates to:
  /// **'Uang: {money} · Teks: {text}'**
  String sharingSummaryBreakdown(int money, int text);

  /// No description provided for @sharingSummaryAccuracy.
  ///
  /// In id, this message translates to:
  /// **'Akurasi validasi: {value} dari {count} pembacaan'**
  String sharingSummaryAccuracy(String value, int count);

  /// No description provided for @homeBatteryLabel.
  ///
  /// In id, this message translates to:
  /// **'Baterai'**
  String get homeBatteryLabel;

  /// No description provided for @homeBatteryUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Baterai tidak tersedia'**
  String get homeBatteryUnavailable;

  /// No description provided for @homePendingReview.
  ///
  /// In id, this message translates to:
  /// **'Periksa'**
  String get homePendingReview;

  /// No description provided for @homeAccuracySemantic.
  ///
  /// In id, this message translates to:
  /// **'Kecocokan {value} persen'**
  String homeAccuracySemantic(String value);

  /// No description provided for @homeSyncedLabel.
  ///
  /// In id, this message translates to:
  /// **'Terakhir aktif'**
  String get homeSyncedLabel;

  /// No description provided for @homeStatusLabel.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get homeStatusLabel;

  /// No description provided for @homeTodayLabel.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get homeTodayLabel;

  /// No description provided for @homeReadingsToday.
  ///
  /// In id, this message translates to:
  /// **'{count} pembacaan'**
  String homeReadingsToday(int count);

  /// No description provided for @homeTrendTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas 7 hari'**
  String get homeTrendTitle;

  /// No description provided for @homeTrendUnit.
  ///
  /// In id, this message translates to:
  /// **'pembacaan'**
  String get homeTrendUnit;

  /// No description provided for @homeTrendCaption.
  ///
  /// In id, this message translates to:
  /// **'Dari {count} pembacaan terbaru'**
  String homeTrendCaption(int count);

  /// No description provided for @homeTrendEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pembacaan dalam 7 hari terakhir'**
  String get homeTrendEmpty;

  /// No description provided for @homeTrendSemantic.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas 7 hari: {count} pembacaan'**
  String homeTrendSemantic(int count);

  /// No description provided for @homeOfflineSetupTitle.
  ///
  /// In id, this message translates to:
  /// **'Perangkat belum tersambung'**
  String get homeOfflineSetupTitle;

  /// No description provided for @homeOfflineStepOne.
  ///
  /// In id, this message translates to:
  /// **'Nyalakan hotspot atau Wi-Fi'**
  String get homeOfflineStepOne;

  /// No description provided for @homeOfflineStepTwo.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan QR Wi-Fi'**
  String get homeOfflineStepTwo;

  /// No description provided for @homeOfflineStepThree.
  ///
  /// In id, this message translates to:
  /// **'Arahkan ke kamera SIGAP-NETRA'**
  String get homeOfflineStepThree;

  /// No description provided for @homeWifiQrAction.
  ///
  /// In id, this message translates to:
  /// **'QR Wi-Fi'**
  String get homeWifiQrAction;

  /// No description provided for @homeNoDeviceHeroTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perangkat terhubung'**
  String get homeNoDeviceHeroTitle;

  /// No description provided for @homeNoDeviceHeroBody.
  ///
  /// In id, this message translates to:
  /// **'Hubungkan kacamata untuk mulai memantau.'**
  String get homeNoDeviceHeroBody;

  /// No description provided for @validationProgressValue.
  ///
  /// In id, this message translates to:
  /// **'{current} dari {total}'**
  String validationProgressValue(int current, int total);

  /// No description provided for @validationFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Gabungan'**
  String get validationFilterAll;

  /// No description provided for @validationFilterMoney.
  ///
  /// In id, this message translates to:
  /// **'Uang'**
  String get validationFilterMoney;

  /// No description provided for @validationFilterText.
  ///
  /// In id, this message translates to:
  /// **'Menu/Teks'**
  String get validationFilterText;

  /// No description provided for @validationBrowseHint.
  ///
  /// In id, this message translates to:
  /// **'Gunakan tombol panah untuk melihat bacaan lain'**
  String get validationBrowseHint;

  /// No description provided for @validationPreviousReading.
  ///
  /// In id, this message translates to:
  /// **'Bacaan sebelumnya'**
  String get validationPreviousReading;

  /// No description provided for @validationNextReading.
  ///
  /// In id, this message translates to:
  /// **'Bacaan berikutnya'**
  String get validationNextReading;

  /// No description provided for @validationReadAs.
  ///
  /// In id, this message translates to:
  /// **'TERBACA SEBAGAI'**
  String get validationReadAs;

  /// No description provided for @validationNoImageTitle.
  ///
  /// In id, this message translates to:
  /// **'Gambar tidak diunggah'**
  String get validationNoImageTitle;

  /// No description provided for @validationNoImageBody.
  ///
  /// In id, this message translates to:
  /// **'Validasi tetap bisa dilanjutkan. Aktifkan unggah gambar di pengaturan privasi bila perlu.'**
  String get validationNoImageBody;

  /// No description provided for @photoViewerZoom.
  ///
  /// In id, this message translates to:
  /// **'Perbesar foto'**
  String get photoViewerZoom;

  /// No description provided for @photoViewerClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup foto'**
  String get photoViewerClose;

  /// No description provided for @photoViewerReset.
  ///
  /// In id, this message translates to:
  /// **'Kembalikan ukuran'**
  String get photoViewerReset;

  /// No description provided for @photoViewerHint.
  ///
  /// In id, this message translates to:
  /// **'Cubit atau ketuk dua kali untuk memperbesar'**
  String get photoViewerHint;

  /// No description provided for @validationAllDoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Semua pembacaan sudah diperiksa'**
  String get validationAllDoneTitle;

  /// No description provided for @validationAllDoneBody.
  ///
  /// In id, this message translates to:
  /// **'Lihat kembali hasil sebelumnya di Riwayat.'**
  String get validationAllDoneBody;

  /// No description provided for @validationGoHistory.
  ///
  /// In id, this message translates to:
  /// **'Buka Riwayat'**
  String get validationGoHistory;

  /// No description provided for @validationUndoAction.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get validationUndoAction;

  /// No description provided for @validationSaved.
  ///
  /// In id, this message translates to:
  /// **'Validasi tersimpan.'**
  String get validationSaved;

  /// No description provided for @validationSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Validasi gagal disimpan. Periksa koneksi lalu coba lagi.'**
  String get validationSaveFailed;

  /// No description provided for @validationUndoFailed.
  ///
  /// In id, this message translates to:
  /// **'Pembatalan validasi gagal. Coba lagi.'**
  String get validationUndoFailed;

  /// No description provided for @validationNoDeviceTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perangkat terhubung'**
  String get validationNoDeviceTitle;

  /// No description provided for @validationNoDeviceBody.
  ///
  /// In id, this message translates to:
  /// **'Validasi membaca antrean dari kacamata SIGAP-NETRA. Hubungkan perangkat dulu untuk mulai memvalidasi.'**
  String get validationNoDeviceBody;

  /// No description provided for @validationNoDeviceAction.
  ///
  /// In id, this message translates to:
  /// **'Buka Perangkat'**
  String get validationNoDeviceAction;

  /// No description provided for @validationFilterEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada antrean di filter ini'**
  String get validationFilterEmptyTitle;

  /// No description provided for @validationFilterEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Masih ada {count} pembacaan menunggu di kategori lain.'**
  String validationFilterEmptyBody(int count);

  /// No description provided for @validationFilterShowAll.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan semua'**
  String get validationFilterShowAll;

  /// No description provided for @historyListTab.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get historyListTab;

  /// No description provided for @historyStatsTab.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get historyStatsTab;

  /// No description provided for @historyStoredCount.
  ///
  /// In id, this message translates to:
  /// **'{count} pembacaan tersimpan'**
  String historyStoredCount(int count);

  /// No description provided for @historyStoredCountMore.
  ///
  /// In id, this message translates to:
  /// **'{count}+ pembacaan dimuat'**
  String historyStoredCountMore(int count);

  /// No description provided for @historyFilterEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada hasil untuk filter ini'**
  String get historyFilterEmptyTitle;

  /// No description provided for @historyFilterEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Coba ubah kategori atau status validasi untuk melihat pembacaan lain.'**
  String get historyFilterEmptyBody;

  /// No description provided for @historyCopied.
  ///
  /// In id, this message translates to:
  /// **'Teks disalin.'**
  String get historyCopied;

  /// No description provided for @historyCopyAction.
  ///
  /// In id, this message translates to:
  /// **'Salin teks'**
  String get historyCopyAction;

  /// No description provided for @historyValidatedByAt.
  ///
  /// In id, this message translates to:
  /// **'Divalidasi oleh {uid} · {time}'**
  String historyValidatedByAt(String uid, String time);

  /// No description provided for @historyFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get historyFilterAll;

  /// No description provided for @historyFilterMatch.
  ///
  /// In id, this message translates to:
  /// **'Cocok'**
  String get historyFilterMatch;

  /// No description provided for @historyFilterMismatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak cocok'**
  String get historyFilterMismatch;

  /// No description provided for @historyFilterPending.
  ///
  /// In id, this message translates to:
  /// **'Belum'**
  String get historyFilterPending;

  /// No description provided for @historyYesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin'**
  String get historyYesterday;

  /// No description provided for @historyReadNumber.
  ///
  /// In id, this message translates to:
  /// **'No. {number}'**
  String historyReadNumber(int number);

  /// No description provided for @historyRowLabel.
  ///
  /// In id, this message translates to:
  /// **'{type} — {label}'**
  String historyRowLabel(String type, String label);

  /// No description provided for @historyConfidenceValue.
  ///
  /// In id, this message translates to:
  /// **'Keyakinan {value}'**
  String historyConfidenceValue(String value);

  /// No description provided for @historyDistanceValue.
  ///
  /// In id, this message translates to:
  /// **'{value} cm'**
  String historyDistanceValue(int value);

  /// No description provided for @historyStatsRange7.
  ///
  /// In id, this message translates to:
  /// **'7 hari terakhir'**
  String get historyStatsRange7;

  /// No description provided for @historyStatsRange4Weeks.
  ///
  /// In id, this message translates to:
  /// **'4 minggu terakhir'**
  String get historyStatsRange4Weeks;

  /// No description provided for @historyStatsOverview.
  ///
  /// In id, this message translates to:
  /// **'RINGKASAN PERIODE'**
  String get historyStatsOverview;

  /// No description provided for @historyStatsAnalysisBadge.
  ///
  /// In id, this message translates to:
  /// **'RINCIAN'**
  String get historyStatsAnalysisBadge;

  /// No description provided for @historyStatsChartDaily.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan per hari'**
  String get historyStatsChartDaily;

  /// No description provided for @historyStatsChartWeekly.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan per minggu'**
  String get historyStatsChartWeekly;

  /// No description provided for @historyStatsChartSemantics.
  ///
  /// In id, this message translates to:
  /// **'Grafik pembacaan: {total} pembacaan dalam {days} hari terakhir'**
  String historyStatsChartSemantics(int total, int days);

  /// No description provided for @historyStatsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pembacaan pada rentang ini'**
  String get historyStatsEmptyTitle;

  /// No description provided for @historyStatsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Coba rentang waktu yang lebih panjang, atau pastikan perangkat sudah mengirim pembacaan.'**
  String get historyStatsEmptyBody;

  /// No description provided for @historyStatsEmptyAction.
  ///
  /// In id, this message translates to:
  /// **'Lihat 4 minggu terakhir'**
  String get historyStatsEmptyAction;

  /// No description provided for @historyStatsAccuracyTitle.
  ///
  /// In id, this message translates to:
  /// **'Akurasi bacaan'**
  String get historyStatsAccuracyTitle;

  /// No description provided for @historyStatsAccuracyCaption.
  ///
  /// In id, this message translates to:
  /// **'dari {count} validasi'**
  String historyStatsAccuracyCaption(int count);

  /// No description provided for @historyStatsNoValidation.
  ///
  /// In id, this message translates to:
  /// **'Belum ada validasi pada rentang ini'**
  String get historyStatsNoValidation;

  /// No description provided for @historyStatsTotalLabel.
  ///
  /// In id, this message translates to:
  /// **'Total pembacaan'**
  String get historyStatsTotalLabel;

  /// No description provided for @historyStatsPerDayLabel.
  ///
  /// In id, this message translates to:
  /// **'Per hari'**
  String get historyStatsPerDayLabel;

  /// No description provided for @historyStatsPendingLabel.
  ///
  /// In id, this message translates to:
  /// **'Menunggu validasi'**
  String get historyStatsPendingLabel;

  /// No description provided for @historyStatsTypesTitle.
  ///
  /// In id, this message translates to:
  /// **'Jenis pembacaan'**
  String get historyStatsTypesTitle;

  /// No description provided for @historyStatsTypeSemantics.
  ///
  /// In id, this message translates to:
  /// **'Uang {money}, teks {text}'**
  String historyStatsTypeSemantics(int money, int text);

  /// No description provided for @historyStatsValidationTitle.
  ///
  /// In id, this message translates to:
  /// **'Status validasi'**
  String get historyStatsValidationTitle;

  /// No description provided for @historyStatsValidationSemantics.
  ///
  /// In id, this message translates to:
  /// **'Cocok {matched}, tidak cocok {mismatched}, menunggu {pending}'**
  String historyStatsValidationSemantics(
    int matched,
    int mismatched,
    int pending,
  );

  /// No description provided for @historyStatsLegendValue.
  ///
  /// In id, this message translates to:
  /// **'{count} · {percent}%'**
  String historyStatsLegendValue(int count, int percent);

  /// No description provided for @historyDayStat.
  ///
  /// In id, this message translates to:
  /// **'{count} pembacaan'**
  String historyDayStat(int count);

  /// No description provided for @historyDayStatMore.
  ///
  /// In id, this message translates to:
  /// **'{count}+ pembacaan'**
  String historyDayStatMore(int count);

  /// No description provided for @historyDayTypes.
  ///
  /// In id, this message translates to:
  /// **'{money} uang · {text} teks'**
  String historyDayTypes(int money, int text);

  /// No description provided for @historyResetMenu.
  ///
  /// In id, this message translates to:
  /// **'Reset status validasi...'**
  String get historyResetMenu;

  /// No description provided for @historyExportCsv.
  ///
  /// In id, this message translates to:
  /// **'Ekspor CSV'**
  String get historyExportCsv;

  /// No description provided for @historyShareSummary.
  ///
  /// In id, this message translates to:
  /// **'Bagikan ringkasan'**
  String get historyShareSummary;

  /// No description provided for @historyExportConsentAccept.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get historyExportConsentAccept;

  /// No description provided for @historyExportConsentTitle.
  ///
  /// In id, this message translates to:
  /// **'Ekspor CSV memuat teks pribadi'**
  String get historyExportConsentTitle;

  /// No description provided for @historyExportConsentBody.
  ///
  /// In id, this message translates to:
  /// **'Berkas CSV memuat teks OCR apa adanya yang dapat berisi informasi pribadi. Berkas dibuat di perangkat Anda dan hanya Anda yang menentukan ke mana berkas dibagikan.'**
  String get historyExportConsentBody;

  /// No description provided for @historyExportPreparing.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan berkas CSV…'**
  String get historyExportPreparing;

  /// No description provided for @historyExportEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada pembacaan pada filter ini untuk diekspor.'**
  String get historyExportEmpty;

  /// No description provided for @historyExportTruncated.
  ///
  /// In id, this message translates to:
  /// **'Berkas memuat {count} pembacaan terbaru pada filter ini. Persempit filter untuk sisanya.'**
  String historyExportTruncated(int count);

  /// No description provided for @historyExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyiapkan berkas CSV. Periksa koneksi lalu coba lagi.'**
  String get historyExportFailed;

  /// No description provided for @deviceConnectTitle.
  ///
  /// In id, this message translates to:
  /// **'Hubungkan'**
  String get deviceConnectTitle;

  /// No description provided for @deviceConnectBody.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan QR Wi-Fi ke kamera kacamata untuk menghubungkan perangkat ke jaringan.'**
  String get deviceConnectBody;

  /// No description provided for @deviceShowQr.
  ///
  /// In id, this message translates to:
  /// **'QR Wi-Fi'**
  String get deviceShowQr;

  /// No description provided for @deviceControlTitle.
  ///
  /// In id, this message translates to:
  /// **'Kontrol'**
  String get deviceControlTitle;

  /// No description provided for @deviceControlOfflineNote.
  ///
  /// In id, this message translates to:
  /// **'Alat sedang tidak tersambung — perintah dijalankan otomatis begitu alat kembali.'**
  String get deviceControlOfflineNote;

  /// No description provided for @deviceEventsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kejadian terakhir'**
  String get deviceEventsTitle;

  /// No description provided for @deviceCommandsTitle.
  ///
  /// In id, this message translates to:
  /// **'Perintah terakhir'**
  String get deviceCommandsTitle;

  /// No description provided for @deviceCommandsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perintah yang dikirim dari aplikasi.'**
  String get deviceCommandsEmpty;

  /// No description provided for @deviceLastSeenLabel.
  ///
  /// In id, this message translates to:
  /// **'Terakhir aktif'**
  String get deviceLastSeenLabel;

  /// No description provided for @deviceFirmwareShort.
  ///
  /// In id, this message translates to:
  /// **'Firmware {version}'**
  String deviceFirmwareShort(String version);

  /// No description provided for @deviceModelShort.
  ///
  /// In id, this message translates to:
  /// **'Model {model}'**
  String deviceModelShort(String model);

  /// No description provided for @provisioningStepNetwork.
  ///
  /// In id, this message translates to:
  /// **'Jaringan'**
  String get provisioningStepNetwork;

  /// No description provided for @provisioningStepQr.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan QR'**
  String get provisioningStepQr;

  /// No description provided for @provisioningStepWaiting.
  ///
  /// In id, this message translates to:
  /// **'Menunggu alat'**
  String get provisioningStepWaiting;

  /// No description provided for @provisioningStepProgress.
  ///
  /// In id, this message translates to:
  /// **'Langkah {current} dari {total}'**
  String provisioningStepProgress(int current, int total);

  /// No description provided for @provisioningHotspot.
  ///
  /// In id, this message translates to:
  /// **'Hotspot ponsel'**
  String get provisioningHotspot;

  /// No description provided for @provisioningHomeWifi.
  ///
  /// In id, this message translates to:
  /// **'Wi-Fi rumah'**
  String get provisioningHomeWifi;

  /// No description provided for @provisioningHotspotHint.
  ///
  /// In id, this message translates to:
  /// **'Nyalakan hotspot ponsel, lalu masukkan nama dan kata sandi hotspotnya.'**
  String get provisioningHotspotHint;

  /// No description provided for @provisioningHomeWifiHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama dan kata sandi Wi-Fi rumah yang akan dipakai kacamata.'**
  String get provisioningHomeWifiHint;

  /// No description provided for @provisioningRememberSsid.
  ///
  /// In id, this message translates to:
  /// **'Ingat nama jaringan'**
  String get provisioningRememberSsid;

  /// No description provided for @provisioningCountdown.
  ///
  /// In id, this message translates to:
  /// **'Menunggu {seconds} dtk'**
  String provisioningCountdown(int seconds);

  /// No description provided for @notificationMoneyTitle.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan uang baru'**
  String get notificationMoneyTitle;

  /// No description provided for @notificationMoneyBody.
  ///
  /// In id, this message translates to:
  /// **'{amount} · {device}'**
  String notificationMoneyBody(String amount, String device);

  /// No description provided for @notificationMoneyUnknownBody.
  ///
  /// In id, this message translates to:
  /// **'Nominal belum terbaca · {device}'**
  String notificationMoneyUnknownBody(String device);

  /// No description provided for @notificationTextTitle.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan teks baru'**
  String get notificationTextTitle;

  /// No description provided for @notificationTextBody.
  ///
  /// In id, this message translates to:
  /// **'Teks terdeteksi oleh {device}. Buka aplikasi untuk melihat isinya.'**
  String notificationTextBody(String device);

  /// No description provided for @notificationChannelName.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan SIGAP-NETRA'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi saat perangkat mengirim pembacaan uang atau teks baru.'**
  String get notificationChannelDescription;

  /// No description provided for @settingsNotificationsTitle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsDetectionNotifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi pembacaan'**
  String get settingsDetectionNotifications;

  /// No description provided for @settingsDetectionNotificationsBody.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan notifikasi saat kacamata mengirim pembacaan uang atau teks baru. Isi teks OCR tidak ikut ditampilkan.'**
  String get settingsDetectionNotificationsBody;

  /// No description provided for @settingsDetectionNotificationsNote.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi berjalan selama aplikasi masih aktif di ponsel. Tidak memakai server push.'**
  String get settingsDetectionNotificationsNote;

  /// No description provided for @settingsDetectionNotificationsDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin notifikasi ditolak. Aktifkan izin notifikasi SIGAP-NETRA di pengaturan sistem, lalu coba lagi.'**
  String get settingsDetectionNotificationsDenied;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In id, this message translates to:
  /// **'Privasi dan data'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsAdvancedTitle.
  ///
  /// In id, this message translates to:
  /// **'Lanjutan'**
  String get settingsAdvancedTitle;

  /// No description provided for @settingsAccountTitle.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get settingsAccountTitle;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAboutTagline.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi pendamping kacamata cerdas'**
  String get settingsAboutTagline;

  /// No description provided for @settingsSourceTitle.
  ///
  /// In id, this message translates to:
  /// **'Sumber data'**
  String get settingsSourceTitle;

  /// No description provided for @settingsSourceLive.
  ///
  /// In id, this message translates to:
  /// **'Firebase — data tersinkron ke cloud.'**
  String get settingsSourceLive;

  /// No description provided for @settingsSourceSimulationDeveloperMode.
  ///
  /// In id, this message translates to:
  /// **'Simulasi — mode pengembang aktif.'**
  String get settingsSourceSimulationDeveloperMode;

  /// No description provided for @settingsSourceSimulationFirebaseUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Simulasi — Firebase belum tersedia pada build ini.'**
  String get settingsSourceSimulationFirebaseUnavailable;

  /// No description provided for @simulationBadgeLabel.
  ///
  /// In id, this message translates to:
  /// **'SIMULASI'**
  String get simulationBadgeLabel;

  /// No description provided for @simulationBadgeSemantics.
  ///
  /// In id, this message translates to:
  /// **'Mode simulasi: data demo, bukan perangkat nyata.'**
  String get simulationBadgeSemantics;

  /// No description provided for @simulationNoticeTitle.
  ///
  /// In id, this message translates to:
  /// **'Mode simulasi aktif'**
  String get simulationNoticeTitle;

  /// No description provided for @simulationNoticeBody.
  ///
  /// In id, this message translates to:
  /// **'Data di aplikasi ini adalah demo. Tidak ada koneksi ke perangkat atau cloud.'**
  String get simulationNoticeBody;

  /// No description provided for @simulationLoginHint.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan email apa pun; akun ini hanya tersimpan di perangkat.'**
  String get simulationLoginHint;

  /// No description provided for @simulationReasonDeveloperMode.
  ///
  /// In id, this message translates to:
  /// **'Mode pengembang dinyalakan di Pengaturan.'**
  String get simulationReasonDeveloperMode;

  /// No description provided for @simulationReasonFirebaseUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Firebase belum tersedia pada build ini.'**
  String get simulationReasonFirebaseUnavailable;

  /// No description provided for @settingsRetentionBody.
  ///
  /// In id, this message translates to:
  /// **'Pembacaan dan thumbnail dapat dihapus kapan saja dari Riwayat. Penghapusan otomatis 30 hari belum aktif.'**
  String get settingsRetentionBody;

  /// No description provided for @settingsOpenTitle.
  ///
  /// In id, this message translates to:
  /// **'Buka pengaturan'**
  String get settingsOpenTitle;

  /// No description provided for @splashLoading.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan SIGAP-NETRA...'**
  String get splashLoading;

  /// No description provided for @timeJustNow.
  ///
  /// In id, this message translates to:
  /// **'Baru saja'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In id, this message translates to:
  /// **'{count} menit lalu'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In id, this message translates to:
  /// **'{count} jam lalu'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In id, this message translates to:
  /// **'{count} hari lalu'**
  String timeDaysAgo(int count);

  /// No description provided for @timeNever.
  ///
  /// In id, this message translates to:
  /// **'Belum pernah'**
  String get timeNever;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
