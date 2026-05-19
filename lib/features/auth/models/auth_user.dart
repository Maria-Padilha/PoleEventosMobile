class AuthUser {
  AuthUser({
    required this.id,
    required this.nome,
    required this.email,
    this.tipoUsuario,
    this.master,
    this.empresaId,
    this.cpf_cnpj,
    this.nascimento,
    this.telefone,
    this.cep,
    this.endereco,
    this.cidade,
    this.estado,
  });

  final int? id;
  final String nome;
  final String email;
  final String? tipoUsuario;
  final bool? master;
  final int? empresaId;
  final String? cpf_cnpj;
  final DateTime? nascimento;
  final String? telefone;
  final String? cep;
  final String? endereco;
  final String? cidade;
  final String? estado;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      nome: json['nome']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      tipoUsuario: json['tipo_usuario']?.toString(),
      master: json['master'] == true || json['master'].toString() == '1',
      empresaId: int.tryParse('${json['empresa_id'] ?? json['empresa']?['id'] ?? ''}'),
      cpf_cnpj: json['cpf_cnpj']?.toString(),
      nascimento: json['nascimento'] != null ? DateTime.tryParse(json['nascimento'].toString()) : null,
      telefone: json['telefone']?.toString(),
      cep: json['cep']?.toString(),
      endereco: json['endereco']?.toString(),
      cidade: json['cidade']?.toString(),
      estado: json['estado']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'tipo_usuario': tipoUsuario,
      'master': master,
      'empresa_id': empresaId,
      'cpf_cnpj': cpf_cnpj,
      'nascimento': nascimento,
      'telefone': telefone,
      'cep': cep,
      'endereco': endereco,
      'cidade': cidade,
      'estado': estado,
    };
  }
}