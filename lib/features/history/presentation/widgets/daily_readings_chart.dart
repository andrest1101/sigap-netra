import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/motion_policy.dart';
import '../../../../core/utils/number_format_id.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/history_insights.dart';

/// Grafik batang bertumpuk panel Statistik: pembacaan **uang** vs **teks**
/// per hari (jendela 7 hari) atau per minggu (jendela 4 minggu).
///
/// Digambar sendiri, bukan `fl_chart`: `fl_chart` pernah dipasang di pubspec
/// (^1.1.0) tetapi tidak dapat dikompilasi dengan Flutter 3.32 (butuh
/// `vector_math` ≥ 2.2 sementara SDK memaku 2.1.4) dan sudah **dihapus** dari
/// dependensi. Grafik ini hanya butuh satu bentuk batang bertumpuk — jauh
/// lebih ringan daripada menarik satu paket grafik penuh. Tinggi batang,
/// warna, dan label mengikuti token desain v3 apa adanya.
///
/// Warna memakai peran brand — `primary` untuk uang, `tertiary` untuk teks —
/// bukan warna status: komposisi jenis bacaan bukan status keberhasilan.
/// Angka per batang datang dari agregasi `count()` server, bukan unduhan
/// dokumen (`docs/firestore_schema.md` §7.3 poin 3 dan 5).
///
/// Aksesibilitas: seluruh grafik dibungkus satu label ringkas ("… pembacaan
/// dalam … hari terakhir") dan isi grafik dikeluarkan dari pohon semantik —
/// batang tidak dapat dibaca satu per satu oleh pembaca layar, jadi angkanya
/// diringkas, bukan dibacakan bertumpuk.
class DailyReadingsChart extends StatefulWidget {
  const DailyReadingsChart({required this.insights, super.key});

  final HistoryInsights insights;

  /// Tinggi area batang (tanpa ruang angka di atas batang).
  static const double _plotHeight = 156;

  /// Ruang angka total di atas setiap batang.
  static const double _valueLabelHeight = 16;

  /// Lebar kolom label sumbu Y.
  static const double _axisWidth = 32;

  static final DateFormat _weekday = DateFormat('E', 'id');
  static final DateFormat _dayMonth = DateFormat('d MMM', 'id');

  /// Tangga sumbu Y: puncak + jarak garis, keduanya bilangan bulat.
  ///
  /// Dipakai agar label kiri selalu angka utuh (bukan 12,5 hasil pembagian
  /// otomatis) dan garis bantu tidak terlalu rapat untuk nilai besar.
  static const List<({int max, int interval})> _axisLadder = [
    (max: 5, interval: 5),
    (max: 10, interval: 5),
    (max: 20, interval: 10),
    (max: 50, interval: 10),
    (max: 100, interval: 25),
    (max: 200, interval: 50),
    (max: 500, interval: 100),
    (max: 1000, interval: 250),
  ];

  static ({int max, int interval}) _axisFor(int peak) {
    for (final step in _axisLadder) {
      if (peak <= step.max) return step;
    }
    return (max: peak, interval: (peak / 4).ceil().clamp(1, peak));
  }

  @override
  State<DailyReadingsChart> createState() => _DailyReadingsChartState();
}

class _DailyReadingsChartState extends State<DailyReadingsChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignTokens.animationSlow,
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPolicy.reduceAnimations(context)) _controller.value = 1;
  }

  @override
  void didUpdateWidget(DailyReadingsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.insights.window != widget.insights.window &&
        !MotionPolicy.reduceAnimations(context)) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => _buildChart(context, _controller.value),
    );
  }

  /// Progres satu batang: mulai saat [start] tercapai, lalu tumbuh 0,6 dari
  /// total durasi. Nilai akhir tetap 1 supaya tinggi batang akurat.
  double _barProgress(
    double progress, {
    required double start,
    required Curve curve,
  }) {
    if (progress <= 0) return 0;
    final end = (start + 0.6).clamp(0.0, 1.0);
    return Interval(
      start,
      end,
      curve: curve,
    ).transform(progress.clamp(0.0, 1.0));
  }

  Widget _buildChart(BuildContext context, double progress) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final insights = widget.insights;
    final buckets = insights.buckets;
    final peak = buckets.fold(
      0,
      (max, bucket) => bucket.total > max ? bucket.total : max,
    );
    // Panel kosong sudah ditangani pemanggil lewat empty state; grafik tanpa
    // data cukup tidak digambar.
    if (peak == 0) return const SizedBox.shrink();

    final axis = DailyReadingsChart._axisFor(peak);
    final isDaily = insights.window.isDaily;
    final barWidth = isDaily ? 22.0 : 40.0;
    // Batang tumbuh berurutan kiri→kanan; semua selesai di akhir durasi yang
    // sama. Jeda dibagi rata supaya 7 batang (harian) dan 4 batang (mingguan)
    // sama-sama terasa menyusul, bukan berombak terlalu lama.
    final curve = MotionPolicy.curve(context);
    final staggerStep = buckets.length <= 1 ? 0.0 : 0.4 / (buckets.length - 1);
    final ticks = [
      for (var value = axis.interval; value <= axis.max; value += axis.interval)
        value,
    ];

    return Semantics(
      container: true,
      label: l10n.historyStatsChartSemantics(
        insights.total,
        insights.window.days,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height:
                  DailyReadingsChart._plotHeight +
                  DailyReadingsChart._valueLabelHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(
                    width: DailyReadingsChart._axisWidth,
                    height:
                        DailyReadingsChart._plotHeight +
                        DailyReadingsChart._valueLabelHeight,
                    child: Stack(
                      children: [
                        for (final tick in ticks)
                          Positioned(
                            right: DesignTokens.spaceSm,
                            // Label duduk di tengah garis bantunya. Label tick
                            // teratas dimulai dari tepi atas karena
                            // pemusatan penuh akan terpotong oleh SizedBox
                            // (terlihat sebagai "~" di atas grafik).
                            top: tick == axis.max ? 0 : null,
                            bottom: tick == axis.max
                                ? null
                                : DailyReadingsChart._valueLabelHeight +
                                      tick /
                                          axis.max *
                                          DailyReadingsChart._plotHeight -
                                      7,
                            child: Text(
                              NumberFormatId.integer(tick),
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        for (final tick in ticks)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom:
                                DailyReadingsChart._valueLabelHeight +
                                tick /
                                    axis.max *
                                    DailyReadingsChart._plotHeight,
                            child: Container(
                              height: 1,
                              color: colorScheme.outlineVariant.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var index = 0; index < buckets.length; index++)
                              Expanded(
                                child: _Bar(
                                  bucket: buckets[index],
                                  axisMax: axis.max,
                                  width: barWidth,
                                  progress: _barProgress(
                                    progress,
                                    start: index * staggerStep,
                                    curve: curve,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignTokens.spaceSm),
            Row(
              children: [
                const SizedBox(width: DailyReadingsChart._axisWidth),
                for (final bucket in buckets)
                  Expanded(
                    child: Text(
                      isDaily
                          ? DailyReadingsChart._weekday.format(
                              bucket.range.start,
                            )
                          : DailyReadingsChart._dayMonth.format(
                              bucket.range.start,
                            ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu batang bertumpuk: uang di bawah, teks di atasnya, ujung membulat.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.bucket,
    required this.axisMax,
    required this.width,
    required this.progress,
  });

  final InsightBucket bucket;
  final int axisMax;
  final double width;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final money = bucket.money;
    final text = bucket.text;
    final total = bucket.total;
    // Batang sekecil apa pun tetap terlihat (min 4 px) supaya hari dengan satu
    // pembacaan tidak tampak seperti hari kosong.
    final rawHeight =
        total / axisMax * DailyReadingsChart._plotHeight * progress;
    final height = total == 0 || progress == 0
        ? 0.0
        : rawHeight.clamp(4.0, DailyReadingsChart._plotHeight);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          height: DailyReadingsChart._valueLabelHeight,
          child: total == 0
              ? null
              : Center(
                  // Angka menyusul bersama batangnya, bukan muncul mendahului
                  // (label tidak "menggantung" di atas area kosong).
                  child: Opacity(
                    opacity: progress.clamp(0.0, 1.0),
                    child: Text(
                      NumberFormatId.integer(total),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
        ),
        SizedBox(
          width: width,
          height: height,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            child: Column(
              // `stretch`: `ColoredBox` tanpa anak menyusut jadi nol pada
              // sumbu lintang yang longgar — batang akan tak terlihat.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (text > 0)
                  Expanded(
                    flex: text,
                    child: ColoredBox(color: colorScheme.tertiary),
                  ),
                if (money > 0)
                  Expanded(
                    flex: money,
                    child: ColoredBox(color: colorScheme.primary),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
