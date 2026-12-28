// lib/models/voluntariado.dart

class Voluntariado {
  final int id;
  final String nome;
  final String descricao;
  final String descricaoCurta;
  final String localizacao;
  final String tipo;
  final String categoria;
  final DateTime? dataInicio;
  final DateTime? dataFim;
  final String horario;
  final int vagasDisponiveis;
  final int vagasTotais;
  final String organizacao;
  final String responsavel;
  final String contactoEmail;
  final String contactoTelefone;
  final int pontosVoluntariado;
  final String estado;
  final int? idadeMinima;
  final String? imagemUrl;
  final double? latitude;
  final double? longitude;

  // CAMPOS NOVOS
  final String tarefas;
  final String requisitos;
  final String beneficios;

  final String publicadoPor;

  // Campos calculados
  final String? dataInicioFormatada;
  final String? statusInicio;
  final int? diasAteInicio;
  final bool voluntariadoTerminou;
  final bool disponivel;

  Voluntariado({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.descricaoCurta,
    required this.localizacao,
    required this.tipo,
    required this.categoria,
    this.dataInicio,
    this.dataFim,
    required this.horario,
    required this.vagasDisponiveis,
    required this.vagasTotais,
    required this.organizacao,
    required this.responsavel,
    required this.contactoEmail,
    required this.contactoTelefone,
    required this.pontosVoluntariado,
    required this.estado,
    this.idadeMinima,
    this.imagemUrl,
    this.latitude,
    this.longitude,
    required this.tarefas,
    required this.requisitos,
    required this.beneficios,
    this.dataInicioFormatada,
    this.statusInicio,
    this.diasAteInicio,
    required this.voluntariadoTerminou,
    required this.disponivel,
    this.publicadoPor = 'Administração',
  });

  factory Voluntariado.fromJson(Map<String, dynamic> json) {
    return Voluntariado(
      id: json['id'] as int,
      nome: json['nome'] as String? ?? '',
      descricao: json['descricao'] as String? ?? '',
      descricaoCurta: json['descricao_curta'] as String? ?? '',
      localizacao: json['localizacao'] as String? ?? '',
      tipo: json['tipo'] as String? ?? '',
      categoria: json['categoria'] as String? ?? '',
      dataInicio: json['data_inicio'] != null
          ? DateTime.tryParse(json['data_inicio'])
          : null,
      dataFim:
          json['data_fim'] != null ? DateTime.tryParse(json['data_fim']) : null,
      horario: json['horario'] as String? ?? '',
      vagasDisponiveis: json['vagas_disponiveis'] as int? ?? 0,
      vagasTotais: json['vagas_totais'] as int? ?? 0,
      organizacao: json['organizacao'] as String? ?? '',
      responsavel: json['responsavel'] as String? ?? '',
      contactoEmail: json['contacto_email'] as String? ?? '',
      contactoTelefone: json['contacto_telefone'] as String? ?? '',
      pontosVoluntariado: json['pontos_voluntariado'] as int? ?? 20,
      estado: json['estado'] as String? ?? 'ativo',
      idadeMinima: json['idade_minima'] as int?,
      imagemUrl: json['imagem_url'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      tarefas: json['tarefas'] as String? ?? '',
      requisitos: json['requisitos'] as String? ?? '',
      beneficios: json['beneficios'] as String? ?? '',
      dataInicioFormatada: json['data_inicio_formatada'] as String?,
      statusInicio: json['status_inicio'] as String?,
      diasAteInicio: json['dias_ate_inicio'] as int?,
      voluntariadoTerminou: json['voluntariado_terminou'] as bool? ?? false,
      disponivel: json['disponivel'] as bool? ?? true,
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
      'categoria': categoria,
      'data_inicio': dataInicio?.toIso8601String(),
      'data_fim': dataFim?.toIso8601String(),
      'horario': horario,
      'vagas_disponiveis': vagasDisponiveis,
      'vagas_totais': vagasTotais,
      'organizacao': organizacao,
      'responsavel': responsavel,
      'contacto_email': contactoEmail,
      'contacto_telefone': contactoTelefone,
      'pontos_voluntariado': pontosVoluntariado,
      'estado': estado,
      'idade_minima': idadeMinima,
      'imagem_url': imagemUrl,
      'latitude': latitude,
      'longitude': longitude,
      'tarefas': tarefas,
      'requisitos': requisitos,
      'beneficios': beneficios,
      'data_inicio_formatada': dataInicioFormatada,
      'status_inicio': statusInicio,
      'dias_ate_inicio': diasAteInicio,
      'voluntariado_terminou': voluntariadoTerminou,
      'disponivel': disponivel,
      'publicado_por': publicadoPor,
    };
  }
}
