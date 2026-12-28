// lib/models/evento.dart

class Evento {
  final int id;
  final String nome;
  final String? descricao;
  final String? localizacao;
  final String? tipo;
  final String? data;
  final String? dataFormatada;
  final int? diasAteEvento;
  final bool eventoPassed;
  final int? idCategoria;
  final String? categoriaNome;
  final int totalParticipantes;
  final String? hora;
  final String? imagemUrl;
  final String? responsavel;
  final String? organizacao;
  final String? contactoEmail;
  final String? contactoTelefone;
  final double? latitude;
  final double? longitude;
  final String publicadoPor;

  Evento({
    required this.id,
    required this.nome,
    this.descricao,
    this.localizacao,
    this.tipo,
    this.data,
    this.dataFormatada,
    this.diasAteEvento,
    required this.eventoPassed,
    this.idCategoria,
    this.categoriaNome,
    required this.totalParticipantes,
    this.hora,
    this.imagemUrl,
    this.responsavel,
    this.organizacao,
    this.contactoEmail,
    this.contactoTelefone,
    this.latitude,
    this.longitude,
    this.publicadoPor = 'Administração',
  });

  factory Evento.fromJson(Map<String, dynamic> json) {
    return Evento(
      id: json['id'] as int,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String?,
      localizacao: json['localizacao'] as String?,
      tipo: json['tipo'] as String?,
      data: json['data'] as String?,
      dataFormatada: json['data_formatada'] as String?,
      diasAteEvento: json['dias_ate_evento'] as int?,
      eventoPassed: json['evento_passou'] as bool? ?? false,
      idCategoria: json['id_categoria'] as int?,
      categoriaNome: json['categoria_nome'] as String?,
      totalParticipantes: json['total_participantes'] as int? ?? 0,
      hora: _formatHora(json['hora'] as String?),
      imagemUrl: json['imagem_url'] as String?,
      responsavel: json['responsavel'] as String?,
      organizacao: json['organizacao'] as String?,
      contactoEmail: json['contacto_email'] as String?,
      contactoTelefone: json['contacto_telefone'] as String?,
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
      'localizacao': localizacao,
      'tipo': tipo,
      'data': data,
      'data_formatada': dataFormatada,
      'dias_ate_evento': diasAteEvento,
      'evento_passou': eventoPassed,
      'id_categoria': idCategoria,
      'categoria_nome': categoriaNome,
      'total_participantes': totalParticipantes,
      'hora': hora,
      'imagem_url': imagemUrl,
      'responsavel': responsavel,
      'organizacao': organizacao,
      'contacto_email': contactoEmail,
      'contacto_telefone': contactoTelefone,
      'latitude': latitude,
      'longitude': longitude,
      'publicado_por': publicadoPor,
    };
  }

  Evento copyWith({
    int? id,
    String? nome,
    String? descricao,
    String? localizacao,
    String? tipo,
    String? data,
    String? dataFormatada,
    int? diasAteEvento,
    bool? eventoPassed,
    int? idCategoria,
    String? categoriaNome,
    int? totalParticipantes,
    String? hora,
    String? imagemUrl,
    String? responsavel,
    String? organizacao,
    String? contactoEmail,
    String? contactoTelefone,
    double? latitude,
    double? longitude,
    String? publicadoPor,
  }) {
    return Evento(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      localizacao: localizacao ?? this.localizacao,
      tipo: tipo ?? this.tipo,
      data: data ?? this.data,
      dataFormatada: dataFormatada ?? this.dataFormatada,
      diasAteEvento: diasAteEvento ?? this.diasAteEvento,
      eventoPassed: eventoPassed ?? this.eventoPassed,
      idCategoria: idCategoria ?? this.idCategoria,
      categoriaNome: categoriaNome ?? this.categoriaNome,
      totalParticipantes: totalParticipantes ?? this.totalParticipantes,
      hora: hora ?? this.hora,
      imagemUrl: imagemUrl ?? this.imagemUrl,
      responsavel: responsavel ?? this.responsavel,
      organizacao: organizacao ?? this.organizacao,
      contactoEmail: contactoEmail ?? this.contactoEmail,
      contactoTelefone: contactoTelefone ?? this.contactoTelefone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      publicadoPor: publicadoPor ?? this.publicadoPor,
    );
  }

  /// Remove seconds from time string (e.g., "11:30:00" -> "11:30")
  static String? _formatHora(String? hora) {
    if (hora == null) return null;
    final parts = hora.split(':');
    if (parts.length >= 2) {
      return '${parts[0]}:${parts[1]}';
    }
    return hora;
  }
}
