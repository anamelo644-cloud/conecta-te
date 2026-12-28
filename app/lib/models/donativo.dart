// lib/models/donativo.dart

class Donativo {
  final int id;
  final String nome;
  final String descricao;
  final String descricaoCurta;
  final String organizacao;
  final String localizacao;
  final String tipo; // ex: "alimentos", "roupa", "brinquedos", "monetario"
  final String categoria;
  final String estado; // "ativo" ou "suspenso"
  final String? imagemUrl;
  final String itensPrecisos; // Lista de itens que precisam
  final String comoDoar; // Instruções de como fazer a doação
  final String horarioRecepcao; // Horário para receber donativos
  final String contactoEmail;
  final String? contactoTelefone;
  final DateTime? criadoEm;
  final double? latitude;
  final double? longitude;
  final String publicadoPor;

  Donativo({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.descricaoCurta,
    required this.organizacao,
    required this.localizacao,
    required this.tipo,
    required this.categoria,
    required this.estado,
    this.imagemUrl,
    required this.itensPrecisos,
    required this.comoDoar,
    required this.horarioRecepcao,
    required this.contactoEmail,
    this.contactoTelefone,
    this.criadoEm,
    this.latitude,
    this.longitude,
    this.publicadoPor = 'Administração',
  });

  factory Donativo.fromJson(Map<String, dynamic> json) {
    return Donativo(
      id: json['id'] ?? 0,
      nome: json['nome'] ?? '',
      descricao: json['descricao'] ?? '',
      descricaoCurta: json['descricao_curta'] ?? '',
      organizacao: json['organizacao'] ?? '',
      localizacao: json['localizacao'] ?? '',
      tipo: json['tipo'] ?? '',
      categoria: json['categoria'] ?? '',
      estado: json['estado'] ?? 'ativo',
      imagemUrl: json['imagem_url'],
      itensPrecisos: json['itens_precisos'] ?? '',
      comoDoar: json['como_doar'] ?? '',
      horarioRecepcao: json['horario_recepcao'] ?? '',
      contactoEmail: json['contacto_email'] ?? '',
      contactoTelefone: json['contacto_telefone'],
      criadoEm: json['criado_em'] != null
          ? DateTime.tryParse(json['criado_em'])
          : null,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      publicadoPor: json['publicado_por'] as String? ?? 'Administração',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'descricao_curta': descricaoCurta,
      'organizacao': organizacao,
      'localizacao': localizacao,
      'tipo': tipo,
      'categoria': categoria,
      'estado': estado,
      'imagem_url': imagemUrl,
      'itens_precisos': itensPrecisos,
      'como_doar': comoDoar,
      'horario_recepcao': horarioRecepcao,
      'contacto_email': contactoEmail,
      'contacto_telefone': contactoTelefone,
      'criado_em': criadoEm?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'publicado_por': publicadoPor,
    };
  }
}