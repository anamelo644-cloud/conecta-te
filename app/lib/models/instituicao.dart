// lib/models/instituicao.dart

class Instituicao {
  final int id;
  final String nome;
  final String email;
  final String? telefone;
  final String? descricao;
  final String tipoInstituicao;
  final List<String> areasAtuacao;
  final String nomeResponsavel;
  final String? emailResponsavel;
  final String? telefoneResponsavel;
  final String? nif;
  final String? morada;
  final String? website;
  final String? logo;
  final bool ativo;
  final String? motivoRejeicao;
  final String criadoEm;

  Instituicao({
    required this.id,
    required this.nome,
    required this.email,
    this.telefone,
    this.descricao,
    required this.tipoInstituicao,
    required this.areasAtuacao,
    required this.nomeResponsavel,
    this.emailResponsavel,
    this.telefoneResponsavel,
    this.nif,
    this.morada,
    this.website,
    this.logo,
    required this.ativo,
    this.motivoRejeicao,
    required this.criadoEm,
  });

  factory Instituicao.fromJson(Map<String, dynamic> json) {
    // Parse areas_atuacao que pode vir como lista ou string JSON
    List<String> areas = [];
    if (json['areas_atuacao'] != null) {
      if (json['areas_atuacao'] is List) {
        areas = (json['areas_atuacao'] as List)
            .map((e) => e.toString())
            .toList();
      } else if (json['areas_atuacao'] is String) {
        // Pode ser uma string JSON ou lista separada por vírgulas
        try {
          final decoded = json['areas_atuacao'];
          if (decoded.startsWith('[')) {
            // É um JSON array
            areas = List<String>.from(
              (json['areas_atuacao'] as String)
                  .replaceAll('[', '')
                  .replaceAll(']', '')
                  .replaceAll('"', '')
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty),
            );
          } else {
            areas = decoded.split(',').map((e) => e.trim()).toList();
          }
        } catch (_) {
          areas = [json['areas_atuacao'].toString()];
        }
      }
    }

    return Instituicao(
      id: _parseInt(json['id']),
      nome: json['nome']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      telefone: json['telefone']?.toString(),
      descricao: json['descricao']?.toString(),
      tipoInstituicao: json['tipo_instituicao']?.toString() ?? 'outro',
      areasAtuacao: areas,
      nomeResponsavel: json['nome_responsavel']?.toString() ?? '',
      emailResponsavel: json['email_responsavel']?.toString(),
      telefoneResponsavel: json['telefone_responsavel']?.toString(),
      nif: json['nif']?.toString(),
      morada: json['morada']?.toString(),
      website: json['website']?.toString(),
      logo: json['logo']?.toString(),
      ativo: _parseBool(json['ativo']),
      motivoRejeicao: json['motivo_rejeicao']?.toString(),
      criadoEm: json['criado_em']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }
    return false;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'descricao': descricao,
      'tipo_instituicao': tipoInstituicao,
      'areas_atuacao': areasAtuacao,
      'nome_responsavel': nomeResponsavel,
      'email_responsavel': emailResponsavel,
      'telefone_responsavel': telefoneResponsavel,
      'nif': nif,
      'morada': morada,
      'website': website,
      'logo': logo,
      'ativo': ativo,
      'motivo_rejeicao': motivoRejeicao,
      'criado_em': criadoEm,
    };
  }

  Instituicao copyWith({
    int? id,
    String? nome,
    String? email,
    String? telefone,
    String? descricao,
    String? tipoInstituicao,
    List<String>? areasAtuacao,
    String? nomeResponsavel,
    String? emailResponsavel,
    String? telefoneResponsavel,
    String? nif,
    String? morada,
    String? website,
    String? logo,
    bool? ativo,
    String? motivoRejeicao,
    String? criadoEm,
  }) {
    return Instituicao(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      telefone: telefone ?? this.telefone,
      descricao: descricao ?? this.descricao,
      tipoInstituicao: tipoInstituicao ?? this.tipoInstituicao,
      areasAtuacao: areasAtuacao ?? this.areasAtuacao,
      nomeResponsavel: nomeResponsavel ?? this.nomeResponsavel,
      emailResponsavel: emailResponsavel ?? this.emailResponsavel,
      telefoneResponsavel: telefoneResponsavel ?? this.telefoneResponsavel,
      nif: nif ?? this.nif,
      morada: morada ?? this.morada,
      website: website ?? this.website,
      logo: logo ?? this.logo,
      ativo: ativo ?? this.ativo,
      motivoRejeicao: motivoRejeicao ?? this.motivoRejeicao,
      criadoEm: criadoEm ?? this.criadoEm,
    );
  }

  /// Retorna o nome formatado do tipo de instituição
  String get tipoInstituicaoFormatado {
    switch (tipoInstituicao.toLowerCase()) {
      case 'ong':
        return 'ONG';
      case 'associacao':
        return 'Associação';
      case 'ipss':
        return 'IPSS';
      case 'junta':
        return 'Junta de Freguesia';
      case 'fundacao':
        return 'Fundação';
      case 'informal':
        return 'Grupo Informal';
      case 'empresa':
        return 'Empresa';
      default:
        return 'Outro';
    }
  }
}
