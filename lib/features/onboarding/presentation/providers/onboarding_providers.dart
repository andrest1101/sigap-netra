import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../settings/presentation/providers/settings_providers.dart';

/// Status onboarding pertama kali.
///
/// `false` berarti pengguna baru dan layar sambutan tiga halaman belum
/// diselesaikan/dilewati. Nilai disimpan lokal supaya onboarding hanya muncul
/// sekali per instalasi, tanpa perlu akun atau koneksi.
final onboardingCompletedProvider =
    NotifierProvider<OnboardingCompletedController, bool>(
      OnboardingCompletedController.new,
    );

class OnboardingCompletedController extends Notifier<bool> {
  @override
  bool build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    return preferences.getBool(kOnboardingCompletedPrefsKey) ?? false;
  }

  /// Menandai onboarding selesai (lewat "Lewati" maupun "Mulai sekarang").
  ///
  /// Router memantau nilai ini, jadi pemanggil tidak perlu navigasi manual:
  /// setelah status berubah, pengguna yang belum masuk diarahkan ke layar
  /// masuk.
  Future<void> complete() async {
    if (state) return;
    state = true;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(kOnboardingCompletedPrefsKey, true);
  }

  /// Mengembalikan onboarding agar bisa dilihat lagi — dipakai test dan
  /// pratinjau desain.
  Future<void> reset() async {
    if (!state) return;
    state = false;
    await ref
        .read(sharedPreferencesProvider)
        .remove(kOnboardingCompletedPrefsKey);
  }
}

/// Email yang diingat dari layar masuk ("Ingat saya").
///
/// Firebase di Android selalu mempertahankan sesi, jadi checkbox ini **bukan**
/// pengatur sesi. Maknanya jujur: email diisi otomatis pada login berikutnya.
final rememberedLoginEmailProvider =
    NotifierProvider<RememberedLoginEmailController, String?>(
      RememberedLoginEmailController.new,
    );

class RememberedLoginEmailController extends Notifier<String?> {
  @override
  String? build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    final value = preferences.getString(kRememberedLoginEmailPrefsKey);
    return (value == null || value.isEmpty) ? null : value;
  }

  /// Menyimpan email, atau menghapusnya bila [email] null/kosong.
  Future<void> remember(String? email) async {
    final trimmed = email?.trim();
    final next = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    if (state == next) return;
    state = next;

    final SharedPreferences preferences = ref.read(sharedPreferencesProvider);
    if (next == null) {
      await preferences.remove(kRememberedLoginEmailPrefsKey);
    } else {
      await preferences.setString(kRememberedLoginEmailPrefsKey, next);
    }
  }
}
