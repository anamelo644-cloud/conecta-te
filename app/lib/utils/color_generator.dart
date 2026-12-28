// lib/utils/color_generator.dart

import 'package:flutter/material.dart';

class ColorGenerator {
  // Mapeamento fixo para categorias/tipos comuns (cores bem distintas)
  static final Map<String, Color> _coresFixas = {
    // VOLUNTARIADOS
    'apoio_social': const Color(0xFF6CB245), // Verde principal (Conecta-te)
    'social': const Color(0xFF6CB245), // Verde principal (Conecta-te)
    'ambiente': const Color(0xFF00897B), // Verde-água/Teal (BEM diferente)
    'ambiental': const Color(0xFF00897B), // Verde-água/Teal
    'educacao': const Color(0xFFFFA726), // Laranja
    'educacional': const Color(0xFFFFA726), // Laranja
    'saude': const Color(0xFF42A5F5), // Azul
    'animais': const Color(0xFFAB47BC), // Roxo

    // PROJETOS (mesmo esquema)
    'cultural': const Color(0xFFEC407A), // Rosa/Magenta

    // EVENTOS
    'musica': const Color(0xFFE91E63), // Rosa forte
    'cultura': const Color(0xFF9C27B0), // Roxo
    'teatro': const Color(0xFF673AB7), // Roxo escuro
    'workshop': const Color(0xFF3F51B5), // Indigo
    'gastronomia': const Color(0xFFFF6F00), // Laranja escuro
    'desporto': const Color(0xFF00BCD4), // Ciano
    'turismo': const Color(0xFF009688), // Teal
    'festival': const Color(0xFFFF5722), // Laranja-vermelho
  };

  // Paleta de cores para categorias novas/personalizadas
  static final List<Color> _coresDinamicas = [
    const Color(0xFFEF5350), // Vermelho
    const Color(0xFF26A69A), // Teal claro
    const Color(0xFFFF7043), // Laranja profundo
    const Color(0xFF5C6BC0), // Indigo
    const Color(0xFF66BB6A), // Verde médio
    const Color(0xFF29B6F6), // Azul claro
    const Color(0xFFFFCA28), // Amarelo
    const Color(0xFF8D6E63), // Castanho
    const Color(0xFF78909C), // Cinza azulado
    const Color(0xFFBA68C8), // Roxo claro
    const Color(0xFFFFB74D), // Laranja claro
    const Color(0xFF4DD0E1), // Ciano claro
  ];

  // Cache de cores já atribuídas dinamicamente
  static final Map<String, Color> _cacheDinamico = {};

  /// Gera uma cor para uma categoria/tipo
  static Color gerarCor(String texto) {
    final textoNormalizado = texto.toLowerCase().trim();

    // 1. Verificar se tem cor fixa definida
    if (_coresFixas.containsKey(textoNormalizado)) {
      return _coresFixas[textoNormalizado]!;
    }

    // 2. Verificar se já foi gerada dinamicamente antes
    if (_cacheDinamico.containsKey(textoNormalizado)) {
      return _cacheDinamico[textoNormalizado]!;
    }

    // 3. Gerar nova cor baseada no hash do texto
    final hash = textoNormalizado.hashCode;
    final indice = hash.abs() % _coresDinamicas.length;

    final cor = _coresDinamicas[indice];
    _cacheDinamico[textoNormalizado] = cor;

    return cor;
  }

  /// Formata o texto da categoria para display
  static String formatarTexto(String texto) {
    // Mapeamento de textos específicos
    final Map<String, String> textosFixos = {
      'apoio_social': 'Apoio Social',
      'educacao': 'Educação',
      'saude': 'Saúde',
      'musica': 'Música',
      'ambiente': 'Ambiente', // ← NOVO
      'ambiental': 'Ambiente', // ← NOVO (mesmo nome!)
    };

    final textoNormalizado = texto.toLowerCase().trim();

    if (textosFixos.containsKey(textoNormalizado)) {
      return textosFixos[textoNormalizado]!;
    }

    // Converter snake_case/kebab-case para espaços
    final textoLimpo = texto.replaceAll('_', ' ').replaceAll('-', ' ').trim();

    // Capitalizar primeira letra de cada palavra
    return textoLimpo
        .split(' ')
        .map((palavra) => palavra.isEmpty
            ? ''
            : palavra[0].toUpperCase() + palavra.substring(1).toLowerCase())
        .join(' ');
  }

  /// Limpa o cache dinâmico (útil para testes)
  static void limparCache() {
    _cacheDinamico.clear();
  }
}
