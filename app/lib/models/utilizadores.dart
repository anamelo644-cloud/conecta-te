// lib/models/utilizadores.dart

class Utilizador {
  final int id;
  final String nome;
  final String email;
  final String tipo;
  final int pontos;
  final String? telefone;
  final String? morada;
  final String? dataNascimento;
  final String dataCriacao;
  final String? fotoPerfil;
  final String? genero;
  final Estatisticas? stats;

  Utilizador({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
    required this.pontos,
    this.telefone,
    this.morada,
    this.dataNascimento,
    required this.dataCriacao,
    this.fotoPerfil,
    this.genero,
    this.stats,
  });

  factory Utilizador.fromJson(Map<String, dynamic> json) {
    return Utilizador(
      id: _parseInt(json['id_utilizador'] ?? json['id']),
      nome: json['nome']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      tipo: json['tipo']?.toString() ?? 'hibrido',
      pontos: _parseInt(json['pontos']),
      telefone: json['telefone']?.toString(),
      morada: json['morada']?.toString(),
      dataNascimento: json['data_nascimento']?.toString(),
      dataCriacao:
          json['data_criacao']?.toString() ?? DateTime.now().toIso8601String(),
      fotoPerfil: json['foto_perfil']?.toString(),
      genero: json['genero']?.toString(),
      stats: json['stats'] != null
          ? Estatisticas.fromJson(json['stats'] as Map<String, dynamic>)
          : null,
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'tipo': tipo,
      'pontos': pontos,
      'telefone': telefone,
      'morada': morada,
      'data_nascimento': dataNascimento,
      'data_criacao': dataCriacao,
      'foto_perfil': fotoPerfil,
      'genero': genero,
      if (stats != null) 'stats': stats!.toJson(),
    };
  }

  Utilizador copyWith({
    int? id,
    String? nome,
    String? email,
    String? tipo,
    int? pontos,
    String? telefone,
    String? morada,
    String? dataNascimento,
    String? dataCriacao,
    String? fotoPerfil,
    String? genero,
    Estatisticas? stats,
  }) {
    return Utilizador(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      tipo: tipo ?? this.tipo,
      pontos: pontos ?? this.pontos,
      telefone: telefone ?? this.telefone,
      morada: morada ?? this.morada,
      dataNascimento: dataNascimento ?? this.dataNascimento,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      fotoPerfil: fotoPerfil ?? this.fotoPerfil,
      genero: genero ?? this.genero,
      stats: stats ?? this.stats,
    );
  }
}

class Estatisticas {
  final int eventosParticipados;
  final int recompensasResgatadas;
  final int certificadosObtidos;

  Estatisticas({
    required this.eventosParticipados,
    required this.recompensasResgatadas,
    required this.certificadosObtidos,
  });

  factory Estatisticas.fromJson(Map<String, dynamic> json) {
    return Estatisticas(
      eventosParticipados: _parseInt(json['eventos_participados']),
      recompensasResgatadas: _parseInt(json['recompensas_resgatadas']),
      certificadosObtidos: _parseInt(json['certificados_obtidos']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'eventos_participados': eventosParticipados,
      'recompensas_resgatadas': recompensasResgatadas,
      'certificados_obtidos': certificadosObtidos,
    };
  }
}
