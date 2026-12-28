// lib/models/conteudo_instituicao.dart

/// Modelo unificado para conteúdos de instituição (Evento, Voluntariado, Projeto)
class ConteudoInstituicao {
  final int id;
  final String nome;
  final String descricao;
  final String? descricaoCurta;
  final String? localizacao;
  final String? tipo;
  final String tipoConteudo; // 'evento', 'voluntariado', 'projeto'
  final String status; // 'pendente', 'aprovado', 'rejeitado'
  final String? mensagemAdmin;
  final String dataCriacao;
  final String? imagemUrl;

  // Campos específicos de Evento
  final String? data;
  final String? hora;
  final String? siteInscricao;
  final bool? eventoPago;
  final double? preco;

  // Campos específicos de Voluntariado
  final String? categoria;
  final String? dataInicio;
  final String? dataFim;
  final String? horario;
  final String? duracaoEstimada;
  final int? vagasDisponiveis;
  final int? vagasTotais;
  final String? responsavel;
  final String? organizacao;
  final String? contactoEmail;
  final String? contactoTelefone;
  final String? requisitos;
  final String? beneficios;
  final String? tarefas;
  final int? idadeMinima;
  final String? experienciaNecessaria;
  final String? website;
  final int? pontosVoluntariado;

  // Campos específicos de Projeto
  final String? publicoAlvo;
  final String? objetivos;

  // Campos específicos de Donativo
  final String? itensPrecisos;
  final String? comoDoar;
  final String? horarioRecepcao;

  ConteudoInstituicao({
    required this.id,
    required this.nome,
    required this.descricao,
    this.descricaoCurta,
    this.localizacao,
    this.tipo,
    required this.tipoConteudo,
    required this.status,
    this.mensagemAdmin,
    required this.dataCriacao,
    this.imagemUrl,
    // Evento
    this.data,
    this.hora,
    this.siteInscricao,
    this.eventoPago,
    this.preco,
    // Voluntariado
    this.categoria,
    this.dataInicio,
    this.dataFim,
    this.horario,
    this.duracaoEstimada,
    this.vagasDisponiveis,
    this.vagasTotais,
    this.responsavel,
    this.organizacao,
    this.contactoEmail,
    this.contactoTelefone,
    this.requisitos,
    this.beneficios,
    this.tarefas,
    this.idadeMinima,
    this.experienciaNecessaria,
    this.website,
    this.pontosVoluntariado,
    // Projeto
    this.publicoAlvo,
    this.objetivos,
    // Donativo
    this.itensPrecisos,
    this.comoDoar,
    this.horarioRecepcao,
  });

  factory ConteudoInstituicao.fromJson(Map<String, dynamic> json) {
    return ConteudoInstituicao(
      id: _parseInt(json['id']),
      nome: json['nome']?.toString() ?? '',
      descricao: json['descricao']?.toString() ?? '',
      descricaoCurta: json['descricao_curta']?.toString(),
      localizacao: json['localizacao']?.toString(),
      tipo: json['tipo']?.toString(),
      tipoConteudo: json['tipo_conteudo']?.toString() ?? 'evento',
      status: json['status']?.toString() ?? 'pendente',
      mensagemAdmin: json['mensagem_admin']?.toString(),
      dataCriacao: json['data_criacao']?.toString() ?? DateTime.now().toIso8601String(),
      imagemUrl: json['imagem_url']?.toString(),
      // Evento
      data: json['data']?.toString(),
      hora: json['hora']?.toString(),
      siteInscricao: json['site_inscricao']?.toString(),
      eventoPago: _parseBool(json['evento_pago']),
      preco: _parseDouble(json['preco']),
      // Voluntariado
      categoria: json['categoria']?.toString(),
      dataInicio: json['data_inicio']?.toString(),
      dataFim: json['data_fim']?.toString(),
      horario: json['horario']?.toString(),
      duracaoEstimada: json['duracao_estimada']?.toString(),
      vagasDisponiveis: _parseInt(json['vagas_disponiveis']),
      vagasTotais: _parseInt(json['vagas_totais']),
      responsavel: json['responsavel']?.toString(),
      organizacao: json['organizacao']?.toString(),
      contactoEmail: json['contacto_email']?.toString(),
      contactoTelefone: json['contacto_telefone']?.toString(),
      requisitos: json['requisitos']?.toString(),
      beneficios: json['beneficios']?.toString(),
      tarefas: json['tarefas']?.toString(),
      idadeMinima: _parseInt(json['idade_minima']),
      experienciaNecessaria: json['experiencia_necessaria']?.toString(),
      website: json['website']?.toString(),
      pontosVoluntariado: _parseInt(json['pontos_voluntariado']),
      // Projeto
      publicoAlvo: json['publico_alvo']?.toString(),
      objetivos: json['objetivos']?.toString(),
      // Donativo
      itensPrecisos: json['itens_precisos']?.toString(),
      comoDoar: json['como_doar']?.toString(),
      horarioRecepcao: json['horario_recepcao']?.toString(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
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
      'descricao': descricao,
      'descricao_curta': descricaoCurta,
      'localizacao': localizacao,
      'tipo': tipo,
      'tipo_conteudo': tipoConteudo,
      'status': status,
      'mensagem_admin': mensagemAdmin,
      'data_criacao': dataCriacao,
      'imagem_url': imagemUrl,
      // Evento
      'data': data,
      'hora': hora,
      'site_inscricao': siteInscricao,
      'evento_pago': eventoPago,
      'preco': preco,
      // Voluntariado
      'categoria': categoria,
      'data_inicio': dataInicio,
      'data_fim': dataFim,
      'horario': horario,
      'duracao_estimada': duracaoEstimada,
      'vagas_disponiveis': vagasDisponiveis,
      'vagas_totais': vagasTotais,
      'responsavel': responsavel,
      'organizacao': organizacao,
      'contacto_email': contactoEmail,
      'contacto_telefone': contactoTelefone,
      'requisitos': requisitos,
      'beneficios': beneficios,
      'tarefas': tarefas,
      'idade_minima': idadeMinima,
      'experiencia_necessaria': experienciaNecessaria,
      'website': website,
      'pontos_voluntariado': pontosVoluntariado,
      // Projeto
      'publico_alvo': publicoAlvo,
      'objetivos': objetivos,
      // Donativo
      'itens_precisos': itensPrecisos,
      'como_doar': comoDoar,
      'horario_recepcao': horarioRecepcao,
    };
  }

  /// Ícone baseado no tipo de conteúdo
  String get icone {
    switch (tipoConteudo.toLowerCase()) {
      case 'evento':
        return 'event';
      case 'voluntariado':
        return 'volunteer_activism';
      case 'projeto':
        return 'assignment';
      case 'donativo':
        return 'card_giftcard';
      default:
        return 'article';
    }
  }

  /// Label formatado do tipo
  String get tipoConteudoLabel {
    switch (tipoConteudo.toLowerCase()) {
      case 'evento':
        return 'Evento';
      case 'voluntariado':
        return 'Voluntariado';
      case 'projeto':
        return 'Projeto';
      case 'donativo':
        return 'Donativo';
      default:
        return 'Conteúdo';
    }
  }

  /// Label formatado do status
  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'pendente':
        return 'Pendente';
      case 'aprovado':
        return 'Aprovado';
      case 'rejeitado':
        return 'Rejeitado';
      default:
        return status;
    }
  }

  /// Verifica se está pendente
  bool get isPendente => status.toLowerCase() == 'pendente';

  /// Verifica se está aprovado
  bool get isAprovado => status.toLowerCase() == 'aprovado';

  /// Verifica se foi rejeitado
  bool get isRejeitado => status.toLowerCase() == 'rejeitado';
}

/// Estatísticas da instituição
class EstatisticasInstituicao {
  final int total;
  final int eventos;
  final int voluntariados;
  final int projetos;
  final int donativos;
  final int pendentes;
  final int aprovados;
  final int rejeitados;

  EstatisticasInstituicao({
    required this.total,
    required this.eventos,
    required this.voluntariados,
    required this.projetos,
    required this.donativos,
    required this.pendentes,
    required this.aprovados,
    required this.rejeitados,
  });

  factory EstatisticasInstituicao.fromJson(Map<String, dynamic> json) {
    final porStatus = json['por_status'] as Map<String, dynamic>? ?? {};

    return EstatisticasInstituicao(
      total: _parseInt(json['total']),
      eventos: _parseInt(json['eventos']),
      voluntariados: _parseInt(json['voluntariados']),
      projetos: _parseInt(json['projetos']),
      donativos: _parseInt(json['donativos']),
      pendentes: _parseInt(porStatus['pendente']),
      aprovados: _parseInt(porStatus['aprovado']),
      rejeitados: _parseInt(porStatus['rejeitado']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory EstatisticasInstituicao.empty() {
    return EstatisticasInstituicao(
      total: 0,
      eventos: 0,
      voluntariados: 0,
      projetos: 0,
      donativos: 0,
      pendentes: 0,
      aprovados: 0,
      rejeitados: 0,
    );
  }
}
