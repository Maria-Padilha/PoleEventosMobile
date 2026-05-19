class DashboardData {
  DashboardData({
    required this.cards,
    required this.graficos,
    required this.informativos,
    required this.pessoasRelacionamentos,
    required this.estoquePorCategoria,
    required this.atividadesRecentes,
    required this.alertas,
    required this.mesesComEventos,
  });

  final Map<String, dynamic> cards;
  final Map<String, dynamic> graficos;
  final Map<String, dynamic> informativos;
  final List<dynamic> pessoasRelacionamentos;
  final List<dynamic> estoquePorCategoria;
  final List<dynamic> atividadesRecentes;
  final List<dynamic> alertas;
  final List<String> mesesComEventos;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      cards: json['cards'] is Map<String, dynamic>
          ? json['cards'] as Map<String, dynamic>
          : {},
      graficos: json['graficos'] is Map<String, dynamic>
          ? json['graficos'] as Map<String, dynamic>
          : {},
      informativos: json['informativos'] is Map<String, dynamic>
          ? json['informativos'] as Map<String, dynamic>
          : {},
      pessoasRelacionamentos: json['pessoas_relacionamentos'] is List
          ? json['pessoas_relacionamentos'] as List
          : [],
      estoquePorCategoria: json['estoque_por_categoria'] is List
          ? json['estoque_por_categoria'] as List
          : [],
      atividadesRecentes: json['atividades_recentes'] is List
          ? json['atividades_recentes'] as List
          : [],
      alertas: json['alertas'] is List ? json['alertas'] as List : [],
      mesesComEventos: _getMesesComEventos(json),
    );
  }

  static List<String> _getMesesComEventos(Map<String, dynamic> json) {
    final meta = json['meta'];
    final filtro = json['filtro'];

    final meses = meta?['meses_com_eventos'] ??
        filtro?['meses_com_eventos'] ??
        [];

    if (meses is List) {
      return meses.map((item) => item.toString()).toList();
    }

    return [];
  }
}