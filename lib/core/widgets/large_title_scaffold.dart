import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';
import 'animated_notice.dart';
import 'gradient_header.dart';
import 'header_action_bar.dart';
import 'state_entrance.dart';

/// Scaffold app bar rapat untuk empat tab akar.
///
/// Nama class dipertahankan agar pemanggil tidak berubah, tetapi header ini
/// sengaja **bukan** large-title: judul 18/SemiBold duduk sebaris dengan aksi
/// di app bar paling atas, sehingga konten tidak terdorong ke bawah. Subjudul
/// kontekstual (tagline tab, progres validasi, jumlah riwayat) berada tepat di
/// bawah judul **di dalam header tetap**, bukan bagian dari area yang bergulir.
///
/// Layar anak memakai [BackAppBar] dengan judul 18/SemiBold agar hierarki
/// navigasi tetap terbaca.
///
/// Semua tab akar memakai header ungu bergelombang **tetap** di atas konten
/// (bukan `SliverAppBar`). Header tetap dipakai agar warna status bar selalu
/// kontras dengan gradient; body di bawahnya yang bergulir. Cabang app bar
/// datar lama dihapus karena tidak pernah dipakai aplikasi — satu jalur render
/// berarti test widget menguji tampilan yang benar-benar dilihat pengguna.
///
/// Semua [actions] dirender lewat [HeaderActionBar]: ikon putih + target sentuh
/// 48 dp, karena ikon tema di atas violet hanya punya kontras ≈1,2:1.
class LargeTitleScaffold extends StatelessWidget {
  const LargeTitleScaffold({
    required this.title,
    required this.body,
    super.key,
    this.subtitle,
    this.actions = const [],
    this.floatingActionButton,
    this.fillRemaining = false,
    this.tagline,
    this.headerProgress,
    this.notice,
  });

  final String title;
  final String? subtitle;
  final Widget body;

  /// Pemberitahuan tetap tepat di bawah header, di atas area bergulir.
  ///
  /// Dipakai untuk `OfflineBanner`: data cache harus terlihat tanpa perlu
  /// menggulir, dan banner tidak boleh ikut hilang saat konten digulir.
  final Widget? notice;

  final List<Widget> actions;
  final Widget? floatingActionButton;

  /// Bila true, body mengisi sisa viewport dengan tinggi terbatas.
  ///
  /// Wajib dipakai layar yang butuh `Expanded` di dalam body (mis. antrean
  /// Validasi): `Expanded` di dalam area bergulir tidak punya batas tinggi
  /// sehingga melempar layout exception dan layar gagal render total.
  final bool fillRemaining;

  /// Teks di bawah judul di dalam area gradient (tagline/subjudul).
  final String? tagline;

  /// Progres 0..1 yang digambar sebagai garis tipis di tepi bawah header
  /// gradient (bagian dari chrome, bukan dekorasi kartu konten).
  ///
  /// Dipakai tab Validasi untuk progres antrean. `null` = garis tidak tampil.
  final double? headerProgress;

  /// Tinggi garis progres di tepi bawah header gradient (dp). Nilai ini juga
  /// dipakai sebagai inset gelombang dekoratif agar keduanya tidak menumpuk.
  static const double _progressHeight = 3;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final caption = tagline ?? subtitle;
    final header = Stack(
      children: [
        Positioned.fill(
          // Garis progres memakai 3 dp di tepi bawah; gelombang dekoratif
          // diberi inset yang sama agar keduanya tidak saling menumpuk.
          child: GradientHeader(
            bottomInset: headerProgress == null ? 0 : _progressHeight,
          ),
        ),
        SafeArea(
          bottom: false,
          child: Center(
            // Isi header mengikuti kolom konten (max 640) supaya judul dan
            // avatar sejajar dengan body di tablet/landscape, bukan menempel
            // ke tepi layar.
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: DesignTokens.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  DesignTokens.spacePage,
                  DesignTokens.spaceXs,
                  DesignTokens.spacePage,
                  DesignTokens.spaceMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              title,
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (actions.isNotEmpty)
                          HeaderActionBar(actions: actions),
                      ],
                    ),
                    if (caption != null) ...[
                      const SizedBox(height: DesignTokens.spaceXs),
                      // Subjudul rata kiri dengan judul (bukan indent 32)
                      // supaya hierarki judul → keterangan terbaca sebagai
                      // satu blok.
                      Text(
                        caption,
                        key: const ValueKey('header-caption'),
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.96),
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (headerProgress != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _AnimatedProgressBar(value: headerProgress!),
          ),
      ],
    );

    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            AnimatedNotice(child: notice),
            Expanded(
              child: fillRemaining
                  ? StateEntrance(child: body)
                  : SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: StateEntrance(child: body),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Garis progres header yang bergerak saat nilai berubah.
///
/// Pada build pertama `begin == end`, jadi tidak ada animasi masuk yang
/// mengubah golden test. Perubahan nilai berikutnya dianimasikan dari nilai
/// yang sedang tampil menuju nilai baru.
class _AnimatedProgressBar extends StatelessWidget {
  const _AnimatedProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: value, end: value),
        duration: MotionPolicy.duration(context, DesignTokens.animationMedium),
        curve: MotionPolicy.curve(context),
        builder: (context, animated, _) => LinearProgressIndicator(
          value: animated.clamp(0.0, 1.0),
          minHeight: LargeTitleScaffold._progressHeight,
          backgroundColor: Colors.white.withValues(alpha: 0.24),
          color: Colors.white,
        ),
      ),
    );
  }
}
