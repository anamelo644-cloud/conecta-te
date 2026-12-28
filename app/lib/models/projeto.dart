// lib/models/projeto.dart
class Projeto {
  final int id;
  final String nome;
  final String? descricao;
  final String? descricaoCurta;
  final String? localizacao;
  final String? tipo;
  final String? dataInicio;
  final String? dataFim;
  final String? responsavel;
  final String? organizacao;
  final String? contactoEmail;
  final String? contactoTelefone;
  final String? website;
  final String? imagemUrl;
  final String estado;
  final String? publicoAlvo;
  final String? objetivos;
  final String? tarefas;
  final String? requisitos;
  final double? latitude;
  final double? longitude;

  final String publicadoPor;

  // Campos formatados
  final String? dataInicioFormatada;
  final String? dataFimFormatada;

  Projeto({
    required this.id,
    required this.nome,
    this.descricao,
    this.descricaoCurta,
    this.localizacao,
    this.tipo,
    this.dataInicio,
    this.dataFim,
    this.responsavel,
    this.organizacao,
    this.contactoEmail,
    this.contactoTelefone,
    this.website,
    this.imagemUrl,
    required this.estado,
    this.publicoAlvo,
    this.objetivos,
    this.tarefas,
    this.requisitos,
    this.latitude,
    this.longitude,
    this.dataInicioFormatada,
    this.dataFimFormatada,
    this.publicadoPor = 'Administração',
  });

  factory Projeto.fromJson(Map<String, dynamic> json) {
    return Projeto(
      id: json['id'] as int,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String?,
      descricaoCurta: json['descricao_curta'] as String?,
      localizacao: json['localizacao'] as String?,
      tipo: json['tipo'] as String?,
      dataInicio: json['data_inicio'] as String?,
      dataFim: json['data_fim'] as String?,
      responsavel: json['responsavel'] as String?,
      organizacao: json['organizacao'] as String?,
      contactoEmail: json['contacto_email'] as String?,
      contactoTelefone: json['contacto_telefone'] as String?,
      website: json['website'] as String?,
      imagemUrl: json['imagem_url'] as String?,
      estado: json['estado'] as String? ?? 'ativo',
      publicoAlvo: json['publico_alvo'] as String?,
      objetivos: json['objetivos'] as String?,
      tarefas: json['tarefas'] as String?,
      requisitos: json['requisitos'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      dataInicioFormatada: json['data_inicio_formatada'] as String?,
      dataFimFormatada: json['data_fim_formatada'] as String?,
      publicadoPor: json['publicado_por'] as String? ?? 'Administração',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'descricao_curta': descricaoCurta,
      'localizacao': localizacao,
      'tipo': tipo,
      'data_inicio': dataInicio,
      'data_fim': dataFim,
      'responsavel': responsavel,
      'organizacao': organizacao,
      'contacto_email': contactoEmail,
      'contacto_telefone': contactoTelefone,
      'website': website,
      'imagem_url': imagemUrl,
      'estado': estado,
      'publico_alvo': publicoAlvo,
      'objetivos': objetivos,
      'tarefas': tarefas,
      'requisitos': requisitos,
      'latitude': latitude,
      'longitude': longitude,
      'data_inicio_formatada': dataInicioFormatada,
      'data_fim_formatada': dataFimFormatada,
      'publicado_por': publicadoPor,
    };
  }
}
