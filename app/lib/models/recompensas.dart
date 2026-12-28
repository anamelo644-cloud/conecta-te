// lib/models/recompensas.dart

class Recompensa {
  final int id;
  final String nome;
  final String descricao;
  final int pontosNecessarios;
  final String categoria; // 'Produtos', 'Vouchers', 'Experiências'
  final bool disponivel;
  final int totalResgates;
  final String popularidade;

  // Campos específicos do utilizador (quando fornecido id_utilizador)
  final bool? podeResgatar;
  final String? motivoIndisponivel;
  final int? progressoPercentagem;

  Recompensa({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.pontosNecessarios,
    this.categoria = 'Produtos',
    this.disponivel = true,
    required this.totalResgates,
    required this.popularidade,
    this.podeResgatar,
    this.motivoIndisponivel,
    this.progressoPercentagem,
  });

  factory Recompensa.fromJson(Map<String, dynamic> json) {
    return Recompensa(
      id: json['id'] as int,
      nome: json['nome'] as String? ?? json['descricao'] as String,
      descricao: json['descricao'] as String,
      pontosNecessarios: json['pontos_necessarios'] as int,
      categoria: json['categoria'] as String? ?? 'Produtos',
      disponivel: json['disponivel'] == true || json['disponivel'] == 1,
      totalResgates: json['total_resgates'] as int? ?? 0,
      popularidade: json['popularidade'] as String? ?? 'baixa',
      podeResgatar: json['pode_resgatar'] as bool?,
      motivoIndisponivel: json['motivo_indisponivel'] as String?,
      progressoPercentagem: json['progresso_percentagem'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'pontos_necessarios': pontosNecessarios,
      'categoria': categoria,
      'disponivel': disponivel,
      'total_resgates': totalResgates,
      'popularidade': popularidade,
      if (podeResgatar != null) 'pode_resgatar': podeResgatar,
      if (motivoIndisponivel != null) 'motivo_indisponivel': motivoIndisponivel,
      if (progressoPercentagem != null) 'progresso_percentagem': progressoPercentagem,
    };
  }

  /// Verifica se é produto físico (requer morada de envio)
  bool get isProdutoFisico => categoria == 'Produtos';
}