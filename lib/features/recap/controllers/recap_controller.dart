import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';

class RecapController extends ChangeNotifier {
  bool loading = false;
  String errorMessage = '';

  List<dynamic> availableRecaps = [];
  dynamic selectedRecap;

  bool showLibrary = true;

  int step = 0;
  double progress = 0;
  int currentPhotoIndex = 0;

  Timer? progressTimer;
  Timer? photoTimer;

  Map<String, dynamic> get recap {
    final dados = selectedRecap?['dados'];

    if (dados is Map<String, dynamic>) {
      return dados;
    }

    return {
      'periodo': '',
      'total_eventos': 0,
      'faturamento': 0,
      'ticket_medio': 0,
      'fotos_total': 0,
      'resumo': '',
      'top_localizacoes': [],
      'top_tipos': [],
      'meses': [],
      'fotos_destaque': [],
      'insights': [],
    };
  }

  Map<String, dynamic> get tema {
    final value = selectedRecap?['tema'];

    if (value is Map<String, dynamic>) {
      return value;
    }

    return {};
  }

  List<Map<String, dynamic>> get slides {
    return [
      {'type': 'intro', 'label': 'Introdução'},
      {
        'type': 'bigMetric',
        'label': 'Eventos realizados',
        'kicker': 'Você realizou',
        'value': '${recap['total_eventos'] ?? 0} eventos',
        'text': 'Entre ${recap['periodo'] ?? 'o período selecionado'}, sua operação não parou.',
      },
      {
        'type': 'bigMetric',
        'label': 'Faturamento',
        'kicker': 'Faturamento gerado',
        'value': formatMoney(recap['faturamento']),
        'text': 'Com ticket médio aproximado de ${formatMoney(recap['ticket_medio'])}.',
      },
      {
        'type': 'ranking',
        'label': 'Top localizações',
        'kicker': 'Top 5',
        'title': 'Localizações que mais apareceram',
        'description': 'Os lugares que mais movimentaram sua agenda no período.',
        'items': recap['top_localizacoes'] is List ? recap['top_localizacoes'] : [],
      },
      {
        'type': 'ranking',
        'label': 'Top tipos',
        'kicker': 'Top 5',
        'title': 'Tipos de evento mais realizados',
        'description': 'Um retrato claro dos segmentos que mais trouxeram demanda.',
        'items': recap['top_tipos'] is List ? recap['top_tipos'] : [],
      },
      {
        'type': 'timeline',
        'label': 'Linha do tempo',
        'items': recap['meses'] is List ? recap['meses'] : [],
      },
      {'type': 'gallery', 'label': 'Fotos destaque'},
      {'type': 'final', 'label': 'Final'},
    ];
  }

  Map<String, dynamic> get currentSlide {
    if (step < 0 || step >= slides.length) {
      return slides.first;
    }

    return slides[step];
  }

  Map<String, dynamic> get currentPhoto {
    final fotos = recap['fotos_destaque'] is List
        ? recap['fotos_destaque'] as List
        : [];

    if (fotos.isEmpty) {
      return {
        'title': 'Momento registrado',
        'subtitle': 'Foto salva no Pole Eventos',
        'url': '',
      };
    }

    final photo = fotos[currentPhotoIndex % fotos.length];

    if (photo is Map<String, dynamic>) {
      return photo;
    }

    return {
      'title': 'Momento registrado',
      'subtitle': 'Foto salva no Pole Eventos',
      'url': photo.toString(),
    };
  }

  String get fraseIntro {
    final frasesIntro = tema['frases_intro'];

    if (frasesIntro is List && frasesIntro.isNotEmpty) {
      return frasesIntro.first.toString();
    }

    final insights = recap['insights'];

    if (insights is List && insights.isNotEmpty) {
      return insights.first.toString();
    }

    return 'Um resumo visual dos eventos, clientes, locais e resultados que movimentaram sua operação.';
  }

  String get fraseFinal {
    final frasesFinal = tema['frases_final'];

    if (frasesFinal is List && frasesFinal.isNotEmpty) {
      return frasesFinal.first.toString();
    }

    final insights = recap['insights'];

    if (insights is List && insights.length > 1) {
      return insights[1].toString();
    }

    return 'Você criou experiências incríveis — e o Pole te ajudou a organizar tudo com mais controle e menos estresse.';
  }

  Future<void> listarRecaps() async {
    loading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/recaps', auth: true);

      if (!response.success) {
        errorMessage = response.message;
        availableRecaps = [];
        return;
      }

      final data = response.data;

      if (data is List) {
        availableRecaps = data;
      } else if (data is Map<String, dynamic>) {
        availableRecaps = data['data'] is List ? data['data'] as List : [];
      }
    } catch (error) {
      errorMessage = 'Erro ao listar recaps.';
      availableRecaps = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> openRecap(dynamic id) async {
    loading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/recaps/$id', auth: true);

      if (!response.success) {
        errorMessage = response.message;
        return;
      }

      selectedRecap = response.data;
      step = 0;
      progress = 0;
      currentPhotoIndex = 0;
      showLibrary = false;

      startProgress();
      startPhotoCarousel();
    } catch (error) {
      errorMessage = 'Erro ao abrir recap.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> goToLibrary() async {
    try {
      final id = selectedRecap?['id'];

      if (id != null) {
        await ApiService.post(
          '/recaps/$id/visualizado',
          auth: true,
          body: {},
        );
      }
    } catch (_) {}

    clearTimers();
    showLibrary = true;
    progress = 0;
    step = 0;
    selectedRecap = null;

    await listarRecaps();
  }

  void startProgress() {
    progressTimer?.cancel();
    progress = 0;

    progressTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      progress += getProgressIncrement();

      if (progress >= 100) {
        nextSlide();
      }

      notifyListeners();
    });
  }

  void startPhotoCarousel() {
    photoTimer?.cancel();

    photoTimer = Timer.periodic(const Duration(milliseconds: 3600), (_) {
      if (currentSlide['type'] == 'gallery') {
        final fotos = recap['fotos_destaque'] is List
            ? recap['fotos_destaque'] as List
            : [];

        if (fotos.isNotEmpty) {
          currentPhotoIndex = (currentPhotoIndex + 1) % fotos.length;
          notifyListeners();
        }
      }
    });
  }

  double getProgressIncrement() {
    if (currentSlide['type'] == 'gallery') return 0.42;
    if (currentSlide['type'] == 'final') return 0.48;
    return 0.72;
  }

  void nextSlide() {
    if (step < slides.length - 1) {
      step++;
      startProgress();
      notifyListeners();
      return;
    }

    goToLibrary();
  }

  void prevSlide() {
    if (step > 0) {
      step--;
      startProgress();
      notifyListeners();
    }
  }

  void clearTimers() {
    progressTimer?.cancel();
    photoTimer?.cancel();
  }

  LinearGradient gradientFromTheme() {
    final primaria = parseColor(tema['cor_primaria'], const Color(0xFF00F5A0));
    final secundaria = parseColor(tema['cor_secundaria'], const Color(0xFF00D9F5));
    final terciaria = parseColor(tema['cor_terciaria'], const Color(0xFF7B2FF7));
    final fundo = parseColor(tema['cor_fundo'], const Color(0xFF080808));

    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        primaria,
        secundaria,
        terciaria,
        fundo,
      ],
    );
  }

  Color parseColor(dynamic value, Color fallback) {
    if (value == null) return fallback;

    var raw = value.toString().replaceAll('#', '').trim();

    if (raw.length == 6) {
      raw = 'FF$raw';
    }

    final number = int.tryParse(raw, radix: 16);

    if (number == null) return fallback;

    return Color(number);
  }

  String formatMoney(dynamic value) {
    final number = double.tryParse('${value ?? 0}'.replaceAll(',', '.')) ?? 0;

    return 'R\$ ${number.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  void dispose() {
    clearTimers();
    super.dispose();
  }
}