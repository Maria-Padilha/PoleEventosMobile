import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../controllers/recap_controller.dart';

class RecapPage extends StatefulWidget {
  const RecapPage({super.key});

  @override
  State<RecapPage> createState() => _RecapPageState();
}

class _RecapPageState extends State<RecapPage> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<RecapController>().listarRecaps();
    });
  }

  @override
  void dispose() {
    context.read<RecapController>().clearTimers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecapController>();

    if (controller.showLibrary) {
      return _RecapLibrary(controller: controller);
    }

    return _RecapExperience(controller: controller);
  }
}

class _RecapLibrary extends StatelessWidget {
  const _RecapLibrary({
    required this.controller,
  });

  final RecapController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.4,
            colors: [
              Color(0x6643E6A5),
              Color(0xFF080808),
            ],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: controller.listarRecaps,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Voltar à página inicial'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  const Text(
                    'Pole Recaps',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Seus recaps disponíveis',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      height: 0.95,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Escolha um período para assistir novamente ou compartilhar com sua equipe.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.76),
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 28),

                  if (controller.loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 70),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    )
                  else if (controller.availableRecaps.isNotEmpty)
                    ...controller.availableRecaps.map(
                          (recap) => Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: _RecapCard(
                          recap: recap,
                          onTap: () => controller.openRecap(recap['id']),
                        ),
                      ),
                    )
                  else
                    const _EmptyRecap(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecapCard extends StatelessWidget {
  const _RecapCard({
    required this.recap,
    required this.onTap,
  });

  final dynamic recap;
  final VoidCallback onTap;

  Color parseColor(dynamic value, Color fallback) {
    if (value == null) return fallback;

    var raw = value.toString().replaceAll('#', '').trim();

    if (raw.length == 6) raw = 'FF$raw';

    final number = int.tryParse(raw, radix: 16);

    if (number == null) return fallback;

    return Color(number);
  }

  @override
  Widget build(BuildContext context) {
    final tema = recap?['tema'];

    final gradient = tema is Map<String, dynamic>
        ? LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        parseColor(tema['cor_primaria'], const Color(0xFF00F5A0)),
        parseColor(tema['cor_secundaria'], const Color(0xFF00D9F5)),
        parseColor(tema['cor_terciaria'], const Color(0xFF7B2FF7)),
      ],
    )
        : const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF00F5A0),
        Color(0xFF00D9F5),
        Color(0xFF7B2FF7),
      ],
    );

    return InkWell(
      borderRadius: BorderRadius.circular(34),
      onTap: onTap,
      child: Container(
        height: 340,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 45,
              offset: const Offset(0, 24),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Color(0xBB000000),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                recap?['period']?.toString() ??
                    recap?['periodo']?.toString() ??
                    'Período',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                recap?['title']?.toString() ?? 'Recap Pole Eventos',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  height: 0.92,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                recap?['description']?.toString() ??
                    'Eventos, fotos, faturamento e momentos especiais.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${recap?['events'] ?? recap?['total_eventos'] ?? 0} eventos',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      children: [
                        Text(
                          'Assistir',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.play_arrow, color: Colors.black, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyRecap extends StatelessWidget {
  const _EmptyRecap();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 22),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.26),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.auto_graph_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Seu próximo recap já está nascendo',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              height: 0.95,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Estamos reunindo seus eventos, fotos, faturamento e momentos especiais para transformar tudo em uma retrospectiva incrível.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.76),
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: const [
              Expanded(
                child: _MiniEmptyItem(
                  icon: Icons.calendar_month_outlined,
                  label: 'Eventos',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _MiniEmptyItem(
                  icon: Icons.payments_outlined,
                  label: 'Resultados',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _MiniEmptyItem(
                  icon: Icons.image_outlined,
                  label: 'Fotos',
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Continue usando o Pole Eventos — cada novo registro deixa seu recap mais completo.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.58),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniEmptyItem extends StatelessWidget {
  const _MiniEmptyItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecapExperience extends StatelessWidget {
  const _RecapExperience({
    required this.controller,
  });

  final RecapController controller;

  @override
  Widget build(BuildContext context) {
    final slide = controller.currentSlide;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapUp: (details) {
          final width = MediaQuery.of(context).size.width;

          if (details.localPosition.dx < width * 0.35) {
            controller.prevSlide();
          } else {
            controller.nextSlide();
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: controller.gradientFromTheme(),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    _ProgressArea(controller: controller),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                      child: Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.volume_off, size: 18),
                            label: const Text('Música'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                              backgroundColor: Colors.black.withValues(alpha: 0.22),
                            ),
                          ),
                          const Spacer(),
                          IconButton.filledTonal(
                            onPressed: controller.goToLibrary,
                            icon: const Icon(Icons.close, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black.withValues(alpha: 0.22),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 450),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: _SlideContent(
                          key: ValueKey(controller.step),
                          controller: controller,
                          slide: slide,
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                      child: Row(
                        children: [
                          IconButton.filledTonal(
                            onPressed: controller.prevSlide,
                            icon: const Icon(Icons.chevron_left, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black.withValues(alpha: 0.22),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.18),
                                  ),
                                ),
                                child: Text(
                                  '${controller.step + 1} / ${controller.slides.length} · ${slide['label']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: controller.nextSlide,
                            icon: const Icon(Icons.chevron_right, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black.withValues(alpha: 0.22),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressArea extends StatelessWidget {
  const _ProgressArea({
    required this.controller,
  });

  final RecapController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(
        children: List.generate(controller.slides.length, (index) {
          double value = 0;

          if (index < controller.step) {
            value = 1;
          } else if (index == controller.step) {
            value = (controller.progress / 100).clamp(0, 1);
          }

          return Expanded(
            child: Container(
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(99),
              ),
              child: FractionallySizedBox(
                widthFactor: value,
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({
    super.key,
    required this.controller,
    required this.slide,
  });

  final RecapController controller;
  final Map<String, dynamic> slide;

  @override
  Widget build(BuildContext context) {
    final type = slide['type'];

    if (type == 'intro') {
      return _IntroSlide(controller: controller);
    }

    if (type == 'bigMetric') {
      return _MetricSlide(slide: slide);
    }

    if (type == 'ranking') {
      return _RankingSlide(slide: slide);
    }

    if (type == 'timeline') {
      return _TimelineSlide(slide: slide);
    }

    if (type == 'gallery') {
      return _GallerySlide(controller: controller);
    }

    return _FinalSlide(controller: controller);
  }
}

class _IntroSlide extends StatelessWidget {
  const _IntroSlide({
    required this.controller,
  });

  final RecapController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 30),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Eyebrow('Pole Eventos apresenta'),
            Text(
              'Seu Recap\n${controller.recap['periodo'] ?? 'do período'}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 54,
                height: 0.88,
                fontWeight: FontWeight.w900,
                letterSpacing: -3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              controller.fraseIntro,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.86),
                fontSize: 17,
                height: 1.38,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: controller.nextSlide,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Começar recap'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricSlide extends StatelessWidget {
  const _MetricSlide({
    required this.slide,
  });

  final Map<String, dynamic> slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 30),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Eyebrow(slide['kicker']?.toString() ?? ''),
            Text(
              slide['value']?.toString() ?? '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 58,
                height: 0.88,
                fontWeight: FontWeight.w900,
                letterSpacing: -3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              slide['text']?.toString() ?? '',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.86),
                fontSize: 18,
                height: 1.38,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankingSlide extends StatelessWidget {
  const _RankingSlide({
    required this.slide,
  });

  final Map<String, dynamic> slide;

  @override
  Widget build(BuildContext context) {
    final items = slide['items'] is List ? slide['items'] as List : [];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Eyebrow(slide['kicker']?.toString() ?? ''),
          Text(
            slide['title']?.toString() ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              height: 0.95,
              fontWeight: FontWeight.w900,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            slide['description']?.toString() ?? '',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 15,
              height: 1.38,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          if (items.isEmpty)
            const _EmptySlideText('Sem dados para este ranking.')
          else
            ...items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              return _RankingCard(
                index: index,
                item: item,
              );
            }),
        ],
      ),
    );
  }
}

class _RankingCard extends StatelessWidget {
  const _RankingCard({
    required this.index,
    required this.item,
  });

  final int index;
  final dynamic item;

  @override
  Widget build(BuildContext context) {
    final name = item?['name']?.toString() ??
        item?['nome']?.toString() ??
        item?['localizacao']?.toString() ??
        item?['tipo']?.toString() ??
        'Item';

    final detail = item?['detail']?.toString() ??
        item?['descricao']?.toString() ??
        '';

    final value = item?['value']?.toString() ??
        item?['total']?.toString() ??
        '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.17),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          if (value.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineSlide extends StatelessWidget {
  const _TimelineSlide({
    required this.slide,
  });

  final Map<String, dynamic> slide;

  @override
  Widget build(BuildContext context) {
    final items = slide['items'] is List ? slide['items'] as List : [];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('Linha do tempo'),
          const Text(
            'Seus meses mais marcantes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 42,
              height: 0.95,
              fontWeight: FontWeight.w900,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 28),
          if (items.isEmpty)
            const _EmptySlideText('Sem meses registrados neste recap.')
          else
            ...items.map((item) {
              final month = item?['month']?.toString() ??
                  item?['mes']?.toString() ??
                  'Mês';

              final text = item?['text']?.toString() ??
                  item?['descricao']?.toString() ??
                  '';

              return Container(
                margin: const EdgeInsets.only(bottom: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.24),
                            blurRadius: 16,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            month,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            text,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _GallerySlide extends StatelessWidget {
  const _GallerySlide({
    required this.controller,
  });

  final RecapController controller;

  @override
  Widget build(BuildContext context) {
    final photo = controller.currentPhoto;
    final url = photo['url']?.toString() ?? '';

    if (url.isEmpty) {
      return _MetricSlide(
        slide: {
          'kicker': 'Momentos registrados',
          'value': '${controller.recap['fotos_total'] ?? 0} fotos',
          'text': 'As imagens dos eventos aparecerão aqui quando estiverem disponíveis.',
        },
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Container(
              color: Colors.black.withValues(alpha: 0.45),
              child: const Center(
                child: Icon(Icons.broken_image_outlined, color: Colors.white, size: 50),
              ),
            );
          },
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xCC000000),
                Color(0x22000000),
              ],
            ),
          ),
        ),
        Positioned(
          left: 22,
          right: 22,
          bottom: 95,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('Momentos registrados'),
              Text(
                photo['title']?.toString() ?? 'Momento registrado',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  height: 0.92,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                photo['subtitle']?.toString() ?? 'Foto salva no Pole Eventos',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FinalSlide extends StatelessWidget {
  const _FinalSlide({
    required this.controller,
  });

  final RecapController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('Fechamento'),
          const Text(
            'Você transformou eventos em experiências.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 46,
              height: 0.92,
              fontWeight: FontWeight.w900,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            controller.fraseFinal,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.86),
              fontSize: 17,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 28),
          _FinalGrid(controller: controller),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Exportar PNG será implementado depois no mobile.'),
                ),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('Salvar recordação'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinalGrid extends StatelessWidget {
  const _FinalGrid({
    required this.controller,
  });

  final RecapController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FinalBox(
          value: '${controller.recap['total_eventos'] ?? 0}',
          label: 'eventos',
        ),
        const SizedBox(height: 12),
        _FinalBox(
          value: controller.formatMoney(controller.recap['faturamento']),
          label: 'faturados',
        ),
        const SizedBox(height: 12),
        _FinalBox(
          value: '${controller.recap['fotos_total'] ?? 0}',
          label: 'fotos salvas',
        ),
      ],
    );
  }
}

class _FinalBox extends StatelessWidget {
  const _FinalBox({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.82),
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 2.1,
      ),
    );
  }
}

class _EmptySlideText extends StatelessWidget {
  const _EmptySlideText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}