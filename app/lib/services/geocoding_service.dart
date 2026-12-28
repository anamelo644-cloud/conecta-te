// lib/services/geocoding_service.dart
// Serviço de geocodificação usando zonas pré-definidas + Nominatim (OpenStreetMap)

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingService {
  // Singleton
  static final GeocodingService _instance = GeocodingService._();
  factory GeocodingService() => _instance;
  GeocodingService._();

  // Cache de resultados para não repetir chamadas
  final Map<String, LatLng?> _cache = {};

  // Coordenadas pré-definidas para zonas da área metropolitana do Porto
  // Evita chamadas ao Nominatim para nomes simples de cidades/zonas
  static const Map<String, LatLng> _knownZones = {
    'porto': LatLng(41.1579, -8.6291),
    'matosinhos': LatLng(41.1844, -8.6890),
    'maia': LatLng(41.2356, -8.6200),
    'gondomar': LatLng(41.1449, -8.5326),
    'valongo': LatLng(41.1883, -8.4983),
    'vila nova de gaia': LatLng(41.1239, -8.6118),
    'gaia': LatLng(41.1239, -8.6118),
    'espinho': LatLng(41.0076, -8.6413),
    'vila do conde': LatLng(41.3519, -8.7432),
    'póvoa de varzim': LatLng(41.3803, -8.7609),
    'povoa de varzim': LatLng(41.3803, -8.7609),
    'santo tirso': LatLng(41.3432, -8.4748),
    'trofa': LatLng(41.3389, -8.5600),
    'paredes': LatLng(41.2053, -8.3311),
    'penafiel': LatLng(41.2089, -8.2841),
    'paços de ferreira': LatLng(41.2769, -8.3882),
    'lousada': LatLng(41.2750, -8.2833),
    'felgueiras': LatLng(41.3650, -8.1975),
    'amarante': LatLng(41.2711, -8.0830),
    'rio tinto': LatLng(41.1789, -8.5594),
    'ermesinde': LatLng(41.2147, -8.5517),
    'alfena': LatLng(41.2394, -8.5267),
    'senhora da hora': LatLng(41.1867, -8.6567),
    'leça da palmeira': LatLng(41.1956, -8.6972),
    'leça do balio': LatLng(41.2067, -8.6167),
    'perafita': LatLng(41.2117, -8.7117),
    'lavra': LatLng(41.2350, -8.7267),
    'canidelo': LatLng(41.1267, -8.6550),
    'vila nova de famalicão': LatLng(41.4089, -8.5194),
    'guimarães': LatLng(41.4425, -8.2919),
    'braga': LatLng(41.5518, -8.4229),
    'aveiro': LatLng(40.6405, -8.6538),
    'lisboa': LatLng(38.7223, -9.1393),
  };

  /// Converte um endereço em coordenadas.
  /// Primeiro tenta zonas pré-definidas, depois Nominatim.
  Future<LatLng?> geocode(String address) async {
    if (address.trim().isEmpty) return null;

    final key = address.trim().toLowerCase();

    // Verificar cache
    if (_cache.containsKey(key)) {
      return _cache[key];
    }

    // 1. Tentar zonas pré-definidas (instantâneo, sem API)
    final knownResult = _tryKnownZones(key);
    if (knownResult != null) {
      print(' [GEO]  Zona conhecida: "$address" -> ${knownResult.latitude}, ${knownResult.longitude}');
      _cache[key] = knownResult;
      return knownResult;
    }

    // 2. Chamar Nominatim para moradas completas
    try {
      // Construir query inteligente
      final searchQuery = _buildSearchQuery(address);

      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(searchQuery)}'
        '&format=json'
        '&limit=1'
        '&countrycodes=pt',
      );

      print('📍 [GEO] Nominatim: "$searchQuery"');

      final response = await http.get(uri, headers: {
        'User-Agent': 'ConectaTeApp/1.0',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List<dynamic> results = jsonDecode(response.body);
        if (results.isNotEmpty) {
          final lat = double.tryParse(results[0]['lat'].toString());
          final lon = double.tryParse(results[0]['lon'].toString());
          if (lat != null && lon != null) {
            final coords = LatLng(lat, lon);
            print('📍 [GEO] ✅ Nominatim: "$address" -> $lat, $lon');
            _cache[key] = coords;
            return coords;
          }
        }
        print(' [GEO]  Nominatim sem resultados: "$searchQuery"');
      } else {
        print(' [GEO]  Nominatim status: ${response.statusCode}');
      }

      // Não encontrou com morada completa - tentar extrair zona
      final zoneResult = _tryExtractZone(address);
      if (zoneResult != null) {
        print(' [GEO]  Zona extraída: "$address" -> ${zoneResult.latitude}, ${zoneResult.longitude}');
        _cache[key] = zoneResult;
        return zoneResult;
      }

      // Não encontrou nada - cachear null
      _cache[key] = null;
      return null;
    } catch (e) {
      print(' [GEO] Erro: "$address": $e');
      // Tentar zona como fallback
      final zoneResult = _tryExtractZone(address);
      if (zoneResult != null) {
        _cache[key] = zoneResult;
        return zoneResult;
      }
      return null;
    }
  }

  /// Tenta encontrar coordenadas usando zonas pré-definidas
  LatLng? _tryKnownZones(String lowerAddress) {
    // Match exato
    if (_knownZones.containsKey(lowerAddress)) {
      return _knownZones[lowerAddress];
    }
    // Verificar se alguma zona conhecida corresponde exatamente
    for (final entry in _knownZones.entries) {
      if (lowerAddress == entry.key) return entry.value;
    }
    return null;
  }

  /// Tenta extrair a zona/cidade de uma morada composta
  /// Ex: "Matosinhos, Rua da República 123" -> coordenadas de Matosinhos
  LatLng? _tryExtractZone(String address) {
    final lower = address.trim().toLowerCase();
    // Tentar cada zona conhecida para ver se está contida na morada
    for (final entry in _knownZones.entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Constrói a query de pesquisa inteligente para Nominatim
  String _buildSearchQuery(String address) {
    final lower = address.toLowerCase();
    // Se já contém "portugal", usar como está
    if (lower.contains('portugal')) return address;
    // Se contém uma zona conhecida do Porto, adicionar só "Portugal"
    for (final zone in _knownZones.keys) {
      if (lower.contains(zone)) return '$address, Portugal';
    }
    // Caso genérico: adicionar "Porto, Portugal"
    return '$address, Porto, Portugal';
  }

  /// Geocodifica vários endereços em batch (com delay para rate limit)
  Future<Map<String, LatLng?>> geocodeBatch(List<String> addresses) async {
    final Map<String, LatLng?> results = {};
    for (final address in addresses) {
      if (address.trim().isEmpty) continue;
      results[address] = await geocode(address);
      // Delay apenas se foi para o Nominatim (não para zonas pré-definidas)
      if (!_knownZones.containsKey(address.trim().toLowerCase())) {
        await Future.delayed(const Duration(milliseconds: 1100));
      }
    }
    return results;
  }

  /// Verifica se uma morada corresponde a uma zona pré-definida (sem precisar de Nominatim)
  static bool isKnownZone(String address) {
    final lower = address.trim().toLowerCase();
    if (_knownZones.containsKey(lower)) return true;
    for (final zone in _knownZones.keys) {
      if (lower.contains(zone)) return true;
    }
    return false;
  }

  void clearCache() {
    _cache.clear();
  }
}
