import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/motion_policy.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/animated_notice.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/gradient_pill_button.dart';
import '../../../../core/widgets/lens_ring.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/pressable_surface.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/segmented_track.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/presentation/providers/devices_providers.dart';
import '../../../devices/presentation/widgets/device_connectivity_display.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/wifi_credentials.dart';
import '../../domain/usecases/build_wifi_qr_payload.dart';

/// Batas hitung mundur langkah menunggu (detik).
const int _provisioningCountdownSeconds = 120;

/// Layar QR Wi-Fi — alur fokus tiga langkah.
///
/// Jaringan (Hotspot/Wi-Fi rumah + SSID/password) → Tampilkan QR → Menunggu
/// alat. QR selalu hitam di atas putih agar terbaca kamera alat.
///
/// Langkah 3 punya tiga keadaan yang jujur:
/// - **menunggu** — cincin fokus + hitung mundur 2 menit;
/// - **terhubung** — `lastSeen` perangkat bergerak maju melewati patokan saat
///   langkah ini dibuka (bukti detak baru, bukan klaim kosong);
/// - **belum tersambung** — hitung mundur habis tanpa detak baru, dengan
///   tombol "Coba lagi" yang mengambil patokan ulang.
///
/// [PERLU KONFIRMASI] Apakah firmware memperbarui `wifiSsid` secara andal saat
/// reprovision: begitu dikonfirmasi, kecocokan SSID bisa dijadikan syarat
/// tambahan selain detak baru (lihat `progress.md`).
///
/// Payload QR memakai format ZXing umum
/// (`WIFI:T:WPA;S:<ssid>;P:<sandi>;;`, lihat `buildWifiQrPayload`), yang
/// **belum diverifikasi** terhadap aplikasi lama/firmware (PRD §14).
/// Firmware MaixCAM saat ini belum memindai QR — catatan jujur ditampilkan
/// di bawah kode.
class WifiProvisioningScreen extends ConsumerStatefulWidget {
  const WifiProvisioningScreen({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<WifiProvisioningScreen> createState() =>
      _WifiProvisioningScreenState();
}

class _WifiProvisioningScreenState
    extends ConsumerState<WifiProvisioningScreen> {
  final TextEditingController _ssidController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _step = 0;
  bool _useHotspot = true;
  bool _rememberSsid = false;
  bool _obscurePassword = true;
  int _countdown = _provisioningCountdownSeconds;
  Timer? _timer;

  /// `lastSeen` saat langkah menunggu dibuka; detak yang lebih baru dari ini
  /// adalah bukti alat benar-benar hidup setelah pemindaian.
  DateTime? _baselineLastSeen;
  bool _connected = false;
  bool _timedOut = false;

  /// SSID disimpan per mode supaya hotspot dan Wi-Fi rumah tidak saling
  /// menimpa. Kata sandi tidak pernah disimpan.
  String _ssidPreferenceKey(bool hotspot) =>
      'provisioning.remembered_ssid.${hotspot ? 'hotspot' : 'home'}';

  @override
  void initState() {
    super.initState();
    final saved = ref
        .read(sharedPreferencesProvider)
        .getString(_ssidPreferenceKey(_useHotspot));
    if (saved != null && saved.isNotEmpty) {
      _ssidController.text = saved;
      _rememberSsid = true;
    }
  }

  @override
  void dispose() {
    _ssidController.dispose();
    _passwordController.dispose();
    _scrollController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  /// Setiap perpindahan langkah mulai dari atas. Tanpa ini, pengguna yang
  /// menggulir form Jaringan akan mendarat di tengah panel QR.
  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(0);
    });
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = _provisioningCountdownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _countdown = _countdown > 0 ? _countdown - 1 : 0;
        if (_countdown == 0 && !_connected) _timedOut = true;
      });
      if (_countdown == 0) timer.cancel();
    });
  }

  DateTime? _currentLastSeen() {
    return ref.read(deviceProvider(widget.deviceId)).value?.lastSeen;
  }

  void _enterWaiting() {
    _baselineLastSeen = _currentLastSeen();
    _connected = false;
    _timedOut = false;
    setState(() => _step = 2);
    _scrollToTop();
    _startCountdown();
  }

  void _retryWaiting() {
    _baselineLastSeen = _currentLastSeen();
    setState(() {
      _connected = false;
      _timedOut = false;
    });
    _scrollToTop();
    _startCountdown();
  }

  void _leaveWaiting(int step) {
    _timer?.cancel();
    setState(() {
      _step = step;
      _connected = false;
      _timedOut = false;
    });
    _scrollToTop();
  }

  /// Pindah mode memuat SSID yang pernah diingat untuk mode itu, bukan
  /// membiarkan kredensial hotspot tercampur dengan Wi-Fi rumah.
  void _changeMode(bool hotspot) {
    if (hotspot == _useHotspot) return;
    final saved = ref
        .read(sharedPreferencesProvider)
        .getString(_ssidPreferenceKey(hotspot));
    setState(() {
      _useHotspot = hotspot;
      _ssidController.text = saved ?? '';
      _rememberSsid = saved != null && saved.isNotEmpty;
    });
  }

  Future<void> _nextFromNetwork() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final preferences = ref.read(sharedPreferencesProvider);
    final key = _ssidPreferenceKey(_useHotspot);
    if (_rememberSsid) {
      await preferences.setString(key, _ssidController.text.trim());
    } else {
      await preferences.remove(key);
    }
    if (!mounted) return;

    setState(() => _step = 1);
    _scrollToTop();
  }

  /// Payload QR dari isi form saat ini. Hanya hidup di memori selama layar
  /// terbuka; tidak pernah disimpan.
  String get _qrPayload => buildWifiQrPayload(
    WifiCredentials(
      ssid: _ssidController.text.trim(),
      password: _passwordController.text,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dataFromCache = ref.watch(deviceFromCacheProvider(widget.deviceId));

    // Detak pertama setelah pemindaian: `lastSeen` maju melewati patokan →
    // alat benar-benar hidup di jaringan baru. Dibaca lewat stream dokumen
    // perangkat, bukan polling.
    ref.listen(deviceProvider(widget.deviceId), (previous, next) {
      final device = next.value;
      if (device == null || _step != 2 || _connected) return;
      final baseline = _baselineLastSeen;
      if (baseline == null) {
        // Data pertama baru tiba setelah layar dibuka: jadikan patokan.
        _baselineLastSeen = device.lastSeen;
        return;
      }
      final lastSeen = device.lastSeen;
      if (lastSeen != null && lastSeen.isAfter(baseline)) {
        _timer?.cancel();
        setState(() {
          _connected = true;
          _timedOut = false;
        });
      }
    });

    final stepContent = switch (_step) {
      0 => _NetworkForm(
        key: const ValueKey('provisioning-network'),
        formKey: _formKey,
        ssidController: _ssidController,
        passwordController: _passwordController,
        useHotspot: _useHotspot,
        onModeChanged: _changeMode,
        rememberSsid: _rememberSsid,
        onRememberChanged: (value) => setState(() => _rememberSsid = value),
        obscurePassword: _obscurePassword,
        onObscureToggled: () =>
            setState(() => _obscurePassword = !_obscurePassword),
      ),
      1 => _QrShell(
        key: const ValueKey('provisioning-qr'),
        ssid: _ssidController.text.trim(),
        payload: _qrPayload,
      ),
      _ => _WaitingStep(
        key: const ValueKey('provisioning-waiting'),
        countdown: _countdown,
        connected: _connected,
        timedOut: _timedOut,
      ),
    };

    return Scaffold(
      appBar: BackAppBar(
        title: Text(l10n.provisioningTitle),
        fallbackRoute: AppRoutes.devices,
      ),
      body: ContentWidth(
        child: StateEntrance(
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedNotice(
                  child: dataFromCache ? const OfflineBanner() : null,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceMd,
                      DesignTokens.spacePage,
                      DesignTokens.spaceLg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DeviceContext(deviceId: widget.deviceId),
                        const SizedBox(height: DesignTokens.spaceMd),
                        _ProvisioningProgress(
                          currentStep: _step,
                          onStepSelected: (index) {
                            if (index < _step) _leaveWaiting(index);
                          },
                        ),
                        const SizedBox(height: DesignTokens.spaceLg),
                        AnimatedSwitcher(
                          duration: MotionPolicy.duration(
                            context,
                            DesignTokens.animationMedium,
                          ),
                          switchInCurve: MotionPolicy.curve(context),
                          switchOutCurve: MotionPolicy.curve(context),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.015),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: stepContent,
                        ),
                      ],
                    ),
                  ),
                ),
                _ProvisioningActions(
                  step: _step,
                  connected: _connected,
                  timedOut: _timedOut,
                  onNextFromNetwork: () => _nextFromNetwork(),
                  onBackToNetwork: () => _leaveWaiting(0),
                  onShowQr: _enterWaiting,
                  onBackToQr: () => _leaveWaiting(1),
                  onRetry: _retryWaiting,
                  onFinish: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Konteks perangkat yang sedang dipasangi Wi-Fi.
///
/// Nama + status nyata dari `deviceProvider`; kartu tidak tampil sebelum data
/// perangkat tersedia agar tidak ada placeholder rekaan.
class _DeviceContext extends ConsumerWidget {
  const _DeviceContext({required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final device = ref.watch(deviceProvider(deviceId)).value;
    if (device == null) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pill = device.connectivity.toPillData(l10n);

    return SectionCard(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceMd,
        vertical: DesignTokens.spaceSm,
      ),
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: ShapeDecoration(
                color: colorScheme.primaryContainer,
                shape: const CircleBorder(),
              ),
              child: Icon(
                Icons.visibility_rounded,
                size: 20,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: DesignTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.provisioningTargetDevice,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    device.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: DesignTokens.spaceSm),
            StatusChip(label: pill.label, tone: pill.tone, isDense: true),
          ],
        ),
      ],
    );
  }
}

/// Header langkah kustom: tiga penanda, garis progres, satu langkah aktif.
///
/// Menggantikan `Stepper` Material yang tinggi dan menyisakan ruang kosong.
/// Hanya isi langkah aktif yang dibangun, jadi layar tidak memuat tiga panel
/// sekaligus. Langkah yang sudah selesai tetap bisa diketuk untuk kembali;
/// langkah aktif/depan tidak bisa dilompati.
class _ProvisioningProgress extends StatelessWidget {
  const _ProvisioningProgress({
    required this.currentStep,
    required this.onStepSelected,
  });

  final int currentStep;
  final ValueChanged<int> onStepSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.provisioningStepNetwork,
      l10n.provisioningStepQr,
      l10n.provisioningStepWaiting,
    ];

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spaceSm,
        DesignTokens.spaceMd,
        DesignTokens.spaceSm,
        DesignTokens.spaceSm,
      ),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            // Pusat tiap penanda berada di 1/6, 1/2, dan 5/6 lebar konten.
            final firstCenter = width / 6;
            final activeWidth = width * (currentStep / 3);

            return Stack(
              children: [
                Positioned(
                  top: 15,
                  left: firstCenter,
                  width: width * 2 / 3,
                  child: Container(
                    height: 2,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                AnimatedPositioned(
                  duration: MotionPolicy.duration(
                    context,
                    DesignTokens.animationMedium,
                  ),
                  curve: MotionPolicy.curve(context),
                  top: 15,
                  left: firstCenter,
                  // Lebar 0 di langkah pertama tetap sah: garis tumbuh/menyusut
                  // halus saat pengguna maju atau kembali, bukan melompat.
                  width: activeWidth,
                  child: Container(
                    height: 2,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var index = 0; index < labels.length; index++)
                      Expanded(
                        child: _ProvisioningStepMarker(
                          key: ValueKey('provisioning-step-$index'),
                          index: index,
                          label: labels[index],
                          currentStep: currentStep,
                          onTap: index < currentStep
                              ? () => onStepSelected(index)
                              : null,
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProvisioningStepMarker extends StatelessWidget {
  const _ProvisioningStepMarker({
    required this.index,
    required this.label,
    required this.currentStep,
    required this.onTap,
    super.key,
  });

  final int index;
  final String label;
  final int currentStep;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isComplete = index < currentStep;
    final isActive = index == currentStep;
    final markerColor = isActive
        ? colorScheme.primary
        : isComplete
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerHighest;
    final markerForeground = isActive
        ? colorScheme.onPrimary
        : isComplete
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      selected: isActive,
      label:
          '${l10n.provisioningStepProgress(index + 1, 3)}. $label'
          '${isComplete ? ', ${l10n.commonDone}' : ''}',
      child: PressableSurface(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
        pressedScale: 0.97,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceXs),
          child: Column(
            children: [
              AnimatedContainer(
                duration: MotionPolicy.duration(
                  context,
                  DesignTokens.animationFast,
                ),
                curve: MotionPolicy.curve(context),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: markerColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                // Centang menyusul angka dengan fade + skala kecil; warna
                // penanda sudah dianimasikan `AnimatedContainer` di atas.
                child: AnimatedSwitcher(
                  duration: MotionPolicy.duration(
                    context,
                    DesignTokens.animationFast,
                  ),
                  switchInCurve: MotionPolicy.curve(context),
                  switchOutCurve: MotionPolicy.curve(context),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.82,
                        end: 1,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: isComplete
                      ? Icon(
                          Icons.check_rounded,
                          key: const ValueKey('step-done'),
                          size: 18,
                          color: markerForeground,
                        )
                      : Text(
                          '${index + 1}',
                          key: ValueKey('step-$index'),
                          style: textTheme.labelLarge?.copyWith(
                            color: markerForeground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: DesignTokens.spaceSm),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: isActive
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetworkForm extends StatelessWidget {
  const _NetworkForm({
    required this.formKey,
    required this.ssidController,
    required this.passwordController,
    required this.useHotspot,
    required this.onModeChanged,
    required this.rememberSsid,
    required this.onRememberChanged,
    required this.obscurePassword,
    required this.onObscureToggled,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController ssidController;
  final TextEditingController passwordController;
  final bool useHotspot;
  final ValueChanged<bool> onModeChanged;
  final bool rememberSsid;
  final ValueChanged<bool> onRememberChanged;
  final bool obscurePassword;
  final VoidCallback onObscureToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: formKey,
      child: SectionCard(
        padding: const EdgeInsets.all(DesignTokens.spaceLg),
        children: [
          _SectionHeading(
            icon: Icons.wifi_tethering_rounded,
            title: l10n.provisioningSectionNetwork,
          ),
          const SizedBox(height: DesignTokens.spaceMd),
          SegmentedTrack<bool>(
            options: [
              SegmentedTrackOption(
                value: true,
                label: l10n.provisioningHotspot,
                icon: Icons.smartphone_outlined,
              ),
              SegmentedTrackOption(
                value: false,
                label: l10n.provisioningHomeWifi,
                icon: Icons.home_outlined,
              ),
            ],
            selected: useHotspot,
            onChanged: onModeChanged,
          ),
          const SizedBox(height: DesignTokens.spaceSm),
          AnimatedSwitcher(
            duration: MotionPolicy.duration(
              context,
              DesignTokens.animationFast,
            ),
            child: Text(
              useHotspot
                  ? l10n.provisioningHotspotHint
                  : l10n.provisioningHomeWifiHint,
              key: ValueKey(useHotspot),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: DesignTokens.spaceLg),
          _WifiTextField(
            controller: ssidController,
            label: l10n.provisioningSsidLabel,
            icon: Icons.wifi_rounded,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.provisioningInvalidSsid;
              }
              return null;
            },
          ),
          const SizedBox(height: DesignTokens.spaceMd),
          _WifiTextField(
            controller: passwordController,
            label: l10n.provisioningPasswordLabel,
            icon: Icons.lock_outline_rounded,
            obscure: obscurePassword,
            helperText: l10n.provisioningPasswordHelper,
            textInputAction: TextInputAction.done,
            suffix: IconButton(
              onPressed: onObscureToggled,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              tooltip: l10n.provisioningShowPassword,
            ),
            validator: (value) {
              if (value == null || value.length < kMinWifiPasswordLength) {
                return l10n.provisioningPasswordTooShort;
              }
              return null;
            },
          ),
          const SizedBox(height: DesignTokens.spaceSm),
          _RememberTile(
            value: rememberSsid,
            onChanged: onRememberChanged,
            title: l10n.provisioningRememberSsid,
            subtitle: l10n.provisioningPasswordNotStored,
          ),
        ],
      ),
    );
  }
}

class _WifiTextField extends StatelessWidget {
  const _WifiTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.helperText,
    this.validator,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(DesignTokens.radiusInput);

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
      controller: controller,
      obscureText: obscure,
      autocorrect: !obscure,
      enableSuggestions: !obscure,
      validator: validator,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        helperText: helperText,
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        border: border(colorScheme.outlineVariant),
        enabledBorder: border(colorScheme.outlineVariant),
        focusedBorder: border(colorScheme.primary, 1.6),
        errorBorder: border(colorScheme.error),
        focusedErrorBorder: border(colorScheme.error, 1.6),
      ),
    );
  }
}

class _RememberTile extends StatelessWidget {
  const _RememberTile({
    required this.value,
    required this.onChanged,
    required this.title,
    required this.subtitle,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(DesignTokens.radiusInput);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: radius,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DesignTokens.spaceXs),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: ShapeDecoration(
                  color: colorScheme.primaryContainer,
                  shape: const CircleBorder(),
                ),
                child: Icon(
                  Icons.bookmark_outline_rounded,
                  size: 19,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: DesignTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

/// Panel QR: hitam di atas putih SELALU (bukan warna skema) agar terbaca
/// kamera. Payload memakai format aplikasi lama; firmware belum memindai QR,
/// jadi catatan status jujur ditampilkan di bawah kode.
class _QrShell extends StatelessWidget {
  const _QrShell({required this.ssid, required this.payload, super.key});

  final String ssid;
  final String payload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(
          icon: Icons.qr_code_2_rounded,
          title: l10n.provisioningQrTitle,
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        // Kode QR "muncul" dengan skala tipis di atas transisi langkah yang
        // sudah fade + geser. Hanya transformasi, jadi ukuran akhir layout
        // (dan area pindai) tidak berubah.
        _RevealScale(
          child: SectionCard(
            elevated: true,
            backgroundColor: Colors.white,
            padding: const EdgeInsets.all(DesignTokens.spaceLg),
            children: [
              Center(
                child: Semantics(
                  label: l10n.provisioningStepQr,
                  image: true,
                  child: QrImageView(
                    data: payload,
                    version: QrVersions.auto,
                    size: 220,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Colors.black,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.spaceMd,
                    vertical: DesignTokens.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_rounded,
                        size: 14,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          ssid,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.spaceSm),
              Text(
                l10n.provisioningQrFallback,
                style: textTheme.bodySmall?.copyWith(color: Colors.black87),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        Container(
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, size: 18, color: colorScheme.primary),
              const SizedBox(width: DesignTokens.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.provisioningPrivacyTitle,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l10n.provisioningPasswordNotStored,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Langkah menunggu alat: menunggu (progres hitung mundur), terhubung, atau
/// belum tersambung — tiga keadaan dengan aksi yang jelas di bilah bawah.
class _WaitingStep extends StatelessWidget {
  const _WaitingStep({
    required this.countdown,
    required this.connected,
    required this.timedOut,
    super.key,
  });

  final int countdown;
  final bool connected;
  final bool timedOut;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (connected) {
      content = const _ConnectedState();
    } else if (timedOut) {
      content = const _TimedOutState();
    } else {
      content = _CountingState(countdown: countdown);
    }
    return SectionCard(
      elevated: true,
      padding: const EdgeInsets.all(DesignTokens.spaceXl),
      children: [
        AnimatedSwitcher(
          duration: MotionPolicy.duration(
            context,
            DesignTokens.animationMedium,
          ),
          switchInCurve: MotionPolicy.curve(context),
          switchOutCurve: MotionPolicy.curve(context),
          child: content,
        ),
      ],
    );
  }
}

class _ConnectedState extends StatelessWidget {
  const _ConnectedState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final ok = StatusColors.of(context).ok.solid;

    return Column(
      key: const ValueKey('provisioning-connected'),
      children: [
        _ConnectedRing(color: ok, semanticsLabel: l10n.provisioningSuccess),
        const SizedBox(height: DesignTokens.spaceMd),
        Text(
          l10n.provisioningSuccess,
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: DesignTokens.spaceSm),
        Text(
          l10n.provisioningSuccessHint,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Cincin sukses yang terisi dari 0 ke penuh saat koneksi terbukti.
///
/// Momen "perangkat benar-benar hidup" adalah puncak layar ini, jadi busur
/// hijau tumbuh sekali (bukan berdenyut) dan centang menyusul dengan skala
/// kecil. Reduce Motion langsung menampilkan cincin penuh.
class _ConnectedRing extends StatelessWidget {
  const _ConnectedRing({required this.color, required this.semanticsLabel});

  final Color color;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: MotionPolicy.duration(context, DesignTokens.animationSlow),
      curve: MotionPolicy.curve(context),
      builder: (context, progress, _) => LensRing(
        diameter: 120,
        value: progress,
        progressColor: color,
        semanticsLabel: semanticsLabel,
        center: Opacity(
          opacity: progress,
          child: Transform.scale(
            scale: 0.82 + (0.18 * progress),
            child: Icon(Icons.check_rounded, size: 44, color: color),
          ),
        ),
      ),
    );
  }
}

class _TimedOutState extends StatelessWidget {
  const _TimedOutState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      key: const ValueKey('provisioning-timeout'),
      children: [
        LensRing(
          diameter: 120,
          semanticsLabel: l10n.provisioningTimeoutTitle,
          unavailableIcon: Icons.wifi_off_rounded,
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        Text(
          l10n.provisioningTimeoutTitle,
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: DesignTokens.spaceSm),
        Text(
          l10n.provisioningTimeoutBody,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CountingState extends StatelessWidget {
  const _CountingState({required this.countdown});

  final int countdown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      key: const ValueKey('provisioning-counting'),
      children: [
        LensRing(
          diameter: 120,
          value: countdown / _provisioningCountdownSeconds,
          semanticsLabel: l10n.provisioningCountdown(countdown),
          // Detik baru memudar masuk; angka tetap satu-satunya teks di
          // tengah cincin sehingga fokus tetap jelas.
          center: AnimatedSwitcher(
            duration: MotionPolicy.duration(
              context,
              DesignTokens.animationFast,
            ),
            switchInCurve: MotionPolicy.curve(context),
            switchOutCurve: MotionPolicy.curve(context),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Text(
              '$countdown',
              key: ValueKey('countdown-$countdown'),
              style: textTheme.headlineSmall?.copyWith(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        Text(
          l10n.provisioningWaiting,
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: DesignTokens.spaceXs),
        Text(
          l10n.provisioningCountdown(countdown),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: DesignTokens.spaceLg),
        const _WaitingChecklist(),
      ],
    );
  }
}

/// Daftar periksa nyata selama menunggu: hal-hal yang bisa diperiksa pengguna,
/// bukan animasi dekoratif.
class _WaitingChecklist extends StatelessWidget {
  const _WaitingChecklist();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final items = [
      l10n.provisioningWaitingChecklistOne,
      l10n.provisioningWaitingChecklistTwo,
      l10n.provisioningWaitingChecklistThree,
    ];

    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.provisioningWaitingChecklistTitle,
            style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: DesignTokens.spaceXs),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(top: DesignTokens.spaceXs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 15,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: DesignTokens.spaceXs),
                  Expanded(
                    child: Text(
                      item,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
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

/// Bilah aksi lengket: CTA utama selalu terlihat tanpa harus menggulir.
class _ProvisioningActions extends StatelessWidget {
  const _ProvisioningActions({
    required this.step,
    required this.connected,
    required this.timedOut,
    required this.onNextFromNetwork,
    required this.onBackToNetwork,
    required this.onShowQr,
    required this.onBackToQr,
    required this.onRetry,
    required this.onFinish,
  });

  final int step;
  final bool connected;
  final bool timedOut;
  final VoidCallback onNextFromNetwork;
  final VoidCallback onBackToNetwork;
  final VoidCallback onShowQr;
  final VoidCallback onBackToQr;
  final VoidCallback onRetry;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    Widget secondary(String label, VoidCallback onPressed) => OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
      ),
      child: Text(label),
    );

    final Widget actions = switch (step) {
      0 => GradientPillButton(
        label: l10n.commonNext,
        icon: Icons.arrow_forward_rounded,
        onPressed: onNextFromNetwork,
      ),
      1 => Row(
        children: [
          Expanded(child: secondary(l10n.commonBack, onBackToNetwork)),
          const SizedBox(width: DesignTokens.spaceMd),
          Expanded(
            flex: 2,
            child: GradientPillButton(
              label: l10n.commonNext,
              icon: Icons.qr_code_scanner_rounded,
              onPressed: onShowQr,
            ),
          ),
        ],
      ),
      _ when connected => GradientPillButton(
        label: l10n.commonDone,
        icon: Icons.check_rounded,
        onPressed: onFinish,
      ),
      _ when timedOut => Row(
        children: [
          Expanded(child: secondary(l10n.commonBack, onBackToQr)),
          const SizedBox(width: DesignTokens.spaceMd),
          Expanded(
            flex: 2,
            child: GradientPillButton(
              label: l10n.commonRetry,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ),
        ],
      ),
      _ => secondary(l10n.commonBack, onBackToQr),
    };

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spacePage,
        DesignTokens.spaceSm,
        DesignTokens.spacePage,
        DesignTokens.spaceSm,
      ),
      child: actions,
    );
  }
}

/// Judul seksi berikon di dalam kartu.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: ShapeDecoration(
            color: colorScheme.primaryContainer,
            shape: const CircleBorder(),
          ),
          child: Icon(icon, size: 17, color: colorScheme.onPrimaryContainer),
        ),
        const SizedBox(width: DesignTokens.spaceSm),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Skala masuk tipis untuk panel yang muncul bersama pergantian langkah.
///
/// Tidak memakai fade sendiri karena `AnimatedSwitcher` langkah sudah
/// memudarkan seluruh panel; menambah fade kedua hanya membuat kode QR terlihat
/// lebih lambat terbaca.
class _RevealScale extends StatelessWidget {
  const _RevealScale({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MotionPolicy.reduceAnimations(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.96, end: 1),
      duration: MotionPolicy.duration(context, DesignTokens.animationMedium),
      curve: MotionPolicy.curve(context),
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}
