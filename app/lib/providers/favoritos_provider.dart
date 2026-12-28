// lib/providers/favoritos_provider.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/voluntariado.dart';
import '../models/evento.dart';
import '../models/projeto.dart';
import '../models/donativo.dart';

class FavoritoItem {
  final String tipo; // 'voluntariado' | 'evento' | 'projeto' | 'donativo'
  final int id;
  final Map<String, dynamic> json;

  const FavoritoItem({
    required this.tipo,
    required this.id,
    required this.json,
  });

  String get key => '${tipo}_$id';

  String get nome => json['nome'] ?? '';
  String? get imagemUrl => json['imagem_url'] ?? json['imagemUrl'];

  String get subtitulo {
    switch (tipo) {
      case 'voluntariado':
        return [json['categoria'], json['localizacao']]
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .join(' · ');
      case 'evento':
        return [json['data_formatada'] ?? json['data'], json['localizacao']]
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .join(' · ');
      case 'projeto':
        return [json['organizacao'], json['localizacao']]
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .join(' · ');
      case 'donativo':
        return [json['organizacao'], json['localizacao']]
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .join(' · ');
      default:
        return '';
    }
  }

  IconData get icon {
    switch (tipo) {
      case 'voluntariado':
        return Icons.volunteer_activism;
      case 'evento':
        return Icons.event;
      case 'projeto':
        return Icons.assignment;
      case 'donativo':
        return Icons.card_giftcard;
      default:
        return Icons.bookmark;
    }
  }

  Color get color {
    switch (tipo) {
      case 'voluntariado':
        return const Color(0xFF6CB245);
      case 'evento':
        return Colors.blue;
      case 'projeto':
        return Colors.orange;
      case 'donativo':
        return Colors.red;
      default:
        return const Color(0xFF6CB245);
    }
  }

  String get tipoLabel {
    switch (tipo) {
      case 'voluntariado':
        return 'Voluntariado';
      case 'evento':
        return 'Evento';
      case 'projeto':
        return 'Projeto Social';
      case 'donativo':
        return 'Donativo';
      default:
        return tipo;
    }
  }

  Voluntariado? toVoluntariado() {
    if (tipo != 'voluntariado') return null;
    try {
      return Voluntariado.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Evento? toEvento() {
    if (tipo != 'evento') return null;
    try {
      return Evento.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Projeto? toProjeto() {
    if (tipo != 'projeto') return null;
    try {
      return Projeto.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Donativo? toDonativo() {
    if (tipo != 'donativo') return null;
    try {
      return Donativo.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toStorage() => {'tipo': tipo, 'id': id, 'data': json};

  factory FavoritoItem.fromStorage(Map<String, dynamic> map) {
    return FavoritoItem(
      tipo: map['tipo'] as String,
      id: map['id'] as int,
      json: Map<String, dynamic>.from(map['data'] as Map),
    );
  }
}

class FavoritosProvider with ChangeNotifier {
  static const _prefKey = 'favoritos_v1';
  static const _hintKey = 'bookmark_hint_shown';

  final Map<String, FavoritoItem> _items = {};
  bool _bookmarkHintShown = false;

  List<FavoritoItem> get items =>
      _items.values.toList().reversed.toList();

  bool get bookmarkHintShown => _bookmarkHintShown;

  bool isFavorito(String tipo, int id) => _items.containsKey('${tipo}_$id');

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _bookmarkHintShown = prefs.getBool(_hintKey) ?? false;
      final raw = prefs.getString(_prefKey);
      if (raw == null) return;
      final list = jsonDecode(raw) as List<dynamic>;
      _items.clear();
      for (final entry in list) {
        final item = FavoritoItem.fromStorage(Map<String, dynamic>.from(entry as Map));
        _items[item.key] = item;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> markBookmarkHintShown() async {
    if (_bookmarkHintShown) return;
    _bookmarkHintShown = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hintKey, true);
    } catch (_) {}
  }

  Future<void> toggle({
    required String tipo,
    required int id,
    required Map<String, dynamic> json,
  }) async {
    final key = '${tipo}_$id';
    if (_items.containsKey(key)) {
      _items.remove(key);
    } else {
      _items[key] = FavoritoItem(tipo: tipo, id: id, json: json);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _items.values.map((i) => i.toStorage()).toList();
      await prefs.setString(_prefKey, jsonEncode(list));
    } catch (_) {}
  }
}
