import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_tokens.dart';
import 'gradient_header.dart';

/// Scaffold app bar rapat untuk empat tab akar.
///
/// Nama class dipertahankan agar pemanggil tidak berubah, tetapi header ini
/// sengaja **bukan** large-title: judul 18/SemiBold duduk sebaris dengan aksi
/// di app bar paling atas, sehingga konten tidak terdorong ke bawah. Subjudul
/// kontekstual (nama perangkat, progres validasi, jumlah riwayat) berada tepat
/// di bawah app bar dan ikut tergulir.
///
/// Layar anak memakai [BackAppBar] dengan judul 18/SemiBold agar hierarki
/// navigasi tetap terbaca.
///
/// Sejak v4, mode [gradientHeader] merender header ungu bergelombang **tetap**
/// di atas konten (bukan `SliverAppBar`). Header tetap dipakai agar warna
/// status bar selalu kontras dengan gradient; body di bawahnya yang bergulir.
class LargeTitleScaffold extends StatelessWidget {
  const LargeTitleScaffold({
    required this.title,
    required this.body,
    super.key,
    this.subtitle,
    this.actions = const [],
    this.bottom,
    this.floatingActionButton,
    this.fillRemaining = false,
    this.gradientHeader = false,
    this.headerTitle,
    this.tagline,
  });

  final String title;
  final String? subtitle;
  final Widget body;

  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final Widget? floatingActionButton;

  /// Bila true, body mengisi sisa viewport dengan tinggi terbatas.
  ///
  /// Wajib dipakai layar yang butuh `Expanded` di dalam body (mis. antrean
  /// Validasi): `Expanded` di dalam area bergulir tidak punya batas tinggi
  /// sehingga melempar layout exception dan layar gagal render total.
  final bool fillRemaining;

  /// v4: header ungu bergelombang mengikuti mockup. Dipakai empat tab akar;
  /// layar anak tetap memakai app bar rapat bawaan.
  final bool gradientHeader;

  /// Widget judul pengganti (brand + mark) saat [gradientHeader] aktif.
  final Widget? headerTitle;

  /// Teks di bawah judul di dalam area gradient (tagline/subjudul).
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    if (gradientHeader) return _buildGradient(context);

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverAppBar(
            title: headerTitle != null
                ? headerTitle!
                : Text(
                    title,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
            centerTitle: false,
            pinned: true,
            foregroundColor: null,
            actions: actions,
            bottom: bottom,
          ),
          if (subtitle != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  DesignTokens.spacePage,
                  0,
                  DesignTokens.spacePage,
                  DesignTokens.spaceSm,
                ),
                child: Text(
                  subtitle!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          if (fillRemaining)
            SliverFillRemaining(hasScrollBody: true, child: body)
          else
            SliverToBoxAdapter(child: body),
        ],
      ),
    );
  }

  /// Header gradient v4 yang tetap di atas konten.
  ///
  /// Tinggi mengikuti isi (safe area + baris brand + tagline), bukan angka
  /// mati, sehingga teks 1,3x tidak terpotong. Gelombang digambar oleh
  /// [GradientHeader] di belakang baris brand.
  Widget _buildGradient(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final caption = tagline ?? subtitle;
    final header = Stack(
      children: [
        const Positioned.fill(child: GradientHeader()),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.spacePage,
              DesignTokens.spaceSm,
              DesignTokens.spacePage,
              DesignTokens.spaceLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child:
                            headerTitle ??
                            Text(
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
                    ...actions,
                  ],
                ),
                if (caption != null) ...[
                  const SizedBox(height: DesignTokens.spaceSm),
                  Padding(
                    padding: const EdgeInsets.only(left: DesignTokens.spaceXxl),
                    child: Text(
                      caption,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.96),
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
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
            Expanded(
              child: fillRemaining
                  ? body
                  : SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: body,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
