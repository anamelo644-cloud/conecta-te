// lib/models/participacao.dart

class Participacao {
  final int id;
  final int idUtilizador;
  final String tipo; // 'voluntariado' ou 'projeto'
  final int idAtividade;
  final String nomeAtividade;
  final String dataParticipacao;
  final String? dataParticipacaoFormatada;
  final String descricaoAtividade;
  final String fotoComprovativo;
  final String? fotoUrl;
  final String estado; // 'pendente', 'aprovada', 'rejeitada'
  final int pontosAtribuir;
  final String dataSubmissao;
  final String? dataSubmissaoFormatada;
  final String? dataValidacao;
  final String? dataValidacaoFormatada;
  final int? idAdminValidador;
  final String? observacoesAdmin;

  Participacao({
    required this.id,
    required this.idUtilizador,
    required this.tipo,
    required this.idAtividade,
    required this.nomeAtividade,
    required this.dataParticipacao,
    this.dataParticipacaoFormatada,
    required this.descricaoAtividade,
    required this.fotoComprovativo,
    this.fotoUrl,
    required this.estado,
    required this.pontosAtribuir,
    required this.dataSubmissao,
    this.dataSubmissaoFormatada,
    this.dataValidacao,
    this.dataValidacaoFormatada,
    this.idAdminValidador,
    this.observacoesAdmin,
  });

  factory Participacao.fromJson(Map<String, dynamic> json) {
    return Participacao(
      id: json['id'] as int,
      idUtilizador: json['id_utilizador'] as int,
      tipo: json['tipo'] as String,
      idAtividade: json['id_atividade'] as int,
      nomeAtividade: json['nome_atividade'] as String,
      dataParticipacao: json['data_participacao'] as String,
      dataParticipacaoFormatada: json['data_participacao_formatada'] as String?,
      descricaoAtividade: json['descricao_atividade'] as String,
      fotoComprovativo: json['foto_comprovativo'] as String,
      fotoUrl: json['foto_url'] as String?,
      estado: json['estado'] as String,
      pontosAtribuir: json['pontos_atribuir'] as int,
      dataSubmissao: json['data_submissao'] as String,
      dataSubmissaoFormatada: json['data_submissao_formatada'] as String?,
      dataValidacao: json['data_validacao'] as String?,
      dataValidacaoFormatada: json['data_validacao_formatada'] as String?,
      idAdminValidador: json['id_admin_validador'] as int?,
      observacoesAdmin: json['observacoes_admin'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_utilizador': idUtilizador,
      'tipo': tipo,
      'id_atividade': idAtividade,
      'nome_atividade': nomeAtividade,
      'data_participacao': dataParticipacao,
      'data_participacao_formatada': dataParticipacaoFormatada,
      'descricao_atividade': descricaoAtividade,
      'foto_comprovativo': fotoComprovativo,
      'foto_url': fotoUrl,
      'estado': estado,
      'pontos_atribuir': pontosAtribuir,
      'data_submissao': dataSubmissao,
      'data_submissao_formatada': dataSubmissaoFormatada,
      'data_validacao': dataValidacao,
      'data_validacao_formatada': dataValidacaoFormatada,
      'id_admin_validador': idAdminValidador,
      'observacoes_admin': observacoesAdmin,
    };
  }
}

class ParticipacoesResponse {
  final List<Participacao> items;
  final Map<String, dynamic>? estatisticas;
  final Map<String, dynamic>? pagination;

  ParticipacoesResponse({
    required this.items,
    this.estatisticas,
    this.pagination,
  });

  factory ParticipacoesResponse.fromJson(Map<String, dynamic> json) {
    final participacoesList = (json['participacoes'] as List?)
            ?.map((p) => Participacao.fromJson(p as Map<String, dynamic>))
            .toList() ??
        [];

    return ParticipacoesResponse(
      items: participacoesList,
      estatisticas: json['estatisticas'] as Map<String, dynamic>?,
      pagination: json['pagination'] as Map<String, dynamic>?,
    );
  }
}