// lib/models/api_response.dart

/// Classe genérica para respostas da API
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final String? timestamp;
  final Map<String, dynamic>? details;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.timestamp,
    this.details,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      timestamp: json['timestamp'] as String?,
      details: json['details'] as Map<String, dynamic>?,
    );
  }

  // Factory para sucesso
  factory ApiResponse.success({
    required String message,
    T? data,
  }) {
    return ApiResponse<T>(
      success: true,
      message: message,
      data: data,
      timestamp: DateTime.now().toIso8601String(),
    );
  }

  // Factory para erro
  factory ApiResponse.error({
    required String message,
    Map<String, dynamic>? details,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      details: details,
      timestamp: DateTime.now().toIso8601String(),
    );
  }
}

/// Resposta com paginação
class PaginatedResponse<T> {
  final List<T> items;
  final Pagination pagination;
  final Map<String, dynamic>? estatisticas;

  PaginatedResponse({
    required this.items,
    required this.pagination,
    this.estatisticas,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    String itemsKey,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final itemsList = json[itemsKey] as List<dynamic>;
    
    return PaginatedResponse<T>(
      items: itemsList.map((item) => fromJsonT(item as Map<String, dynamic>)).toList(),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
      estatisticas: json['estatisticas'] as Map<String, dynamic>?,
    );
  }
}

class Pagination {
  final int currentPage;
  final int perPage;
  final int totalItems;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  Pagination({
    required this.currentPage,
    required this.perPage,
    required this.totalItems,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] as int,
      perPage: json['per_page'] as int,
      totalItems: json['total_items'] as int,
      totalPages: json['total_pages'] as int,
      hasNextPage: json['has_next_page'] as bool? ?? false,
      hasPreviousPage: json['has_previous_page'] as bool? ?? false,
    );
  }
}