// lib/providers/institution_provider.dart

import 'package:flutter/material.dart';
import '../models/instituicao.dart';
import '../models/conteudo_instituicao.dart';
import '../services/institution_service.dart';
import '../services/notification_service.dart';

class InstitutionProvider with ChangeNotifier {
  final InstitutionService _institutionService = InstitutionService();

  // Estado de autenticação
  Instituicao? _currentInstitution;
  Instituicao? get currentInstitution => _currentInstitution;
  bool get isAuthenticated => _currentInstitution != null;

  // Conteúdos da instituição
  List<ConteudoInstituicao> _conteudos = [];
  List<ConteudoInstituicao> get conteudos => _conteudos;

  // Estatísticas
  EstatisticasInstituicao? _estatisticas;
  EstatisticasInstituicao? get estatisticas => _estatisticas;

  // Estados de loading
  bool _isLoading = false;
  bool _isLoadingConteudos = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;

  bool get isLoading => _isLoading;
  bool get isLoadingConteudos => _isLoadingConteudos;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;

  // Mensagens
  String? _errorMessage;
  String? _successMessage;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Filtros
  String? _filtroTipo;
  String? _filtroStatus;
  String? get filtroTipo => _filtroTipo;
  String? get filtroStatus => _filtroStatus;

  // Inicializar (verificar sessão guardada)
  Future<bool> initialize() async {
    final hasSession = await _institutionService.checkSession();
    if (hasSession) {
      _currentInstitution = _institutionService.currentInstitution;
      notifyListeners();
      // Carregar conteúdos em background
      loadConteudos();
    }
    return hasSession;
  }

  // Login
  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _institutionService.login(email, password);

      if (response.success && response.data != null) {
        _currentInstitution = response.data;
        _successMessage = response.message;
        print('✅ Login instituição bem-sucedido!');
        notifyListeners();

        // Subscrever ao tópico FCM da instituição
        final id = _currentInstitution!.id;
        NotificationService().subscribeToInstitutionTopics(id);
        NotificationService().saveInstitutionTokenToServer(id);

        // Carregar conteúdos em background
        loadConteudos();

        return true;
      } else {
        _errorMessage = response.message;
        notifyListeners();
        return false;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Registo
  Future<bool> register({
    required String nome,
    required String email,
    required String password,
    required String telefone,
    required String descricao,
    required String tipoInstituicao,
    required List<String> areasAtuacao,
    required String nomeResponsavel,
    String? emailResponsavel,
    String? telefoneResponsavel,
    String? nif,
    String? morada,
    String? website,
    String? logo,
  }) async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _institutionService.register(
        nome: nome,
        email: email,
        password: password,
        telefone: telefone,
        descricao: descricao,
        tipoInstituicao: tipoInstituicao,
        areasAtuacao: areasAtuacao,
        nomeResponsavel: nomeResponsavel,
        emailResponsavel: emailResponsavel,
        telefoneResponsavel: telefoneResponsavel,
        nif: nif,
        morada: morada,
        website: website,
        logo: logo,
      );

      if (response.success) {
        _successMessage = response.message;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        notifyListeners();
        return false;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    if (_currentInstitution != null) {
      await NotificationService().unsubscribeFromInstitutionTopics(_currentInstitution!.id);
    }
    await _institutionService.logout();
    _currentInstitution = null;
    _conteudos = [];
    _estatisticas = null;
    _filtroTipo = null;
    _filtroStatus = null;
    notifyListeners();
  }

  // Definir filtros
  void setFiltros({String? tipo, String? status}) {
    _filtroTipo = tipo;
    _filtroStatus = status;
    notifyListeners();
    loadConteudos();
  }

  // Limpar filtros
  void limparFiltros() {
    _filtroTipo = null;
    _filtroStatus = null;
    notifyListeners();
    loadConteudos();
  }

  // Carregar conteúdos
  Future<void> loadConteudos() async {
    if (_currentInstitution == null) return;

    _isLoadingConteudos = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.getMyContent(
        tipoConteudo: _filtroTipo,
        status: _filtroStatus,
      );

      if (response.success && response.data != null) {
        _estatisticas = response.data!['estatisticas'] as EstatisticasInstituicao;
        _conteudos = response.data!['conteudos'] as List<ConteudoInstituicao>;
        print('✅ Conteúdos carregados: ${_conteudos.length}');
      } else {
        _errorMessage = response.message;
        _conteudos = [];
      }
    } catch (e) {
      print('❌ Erro ao carregar conteúdos: $e');
      _errorMessage = 'Erro ao carregar conteúdos';
      _conteudos = [];
    } finally {
      _isLoadingConteudos = false;
      notifyListeners();
    }
  }

  // Criar voluntariado
  Future<bool> createVoluntariado({
    required String nome,
    required String descricao,
    required String localizacao,
    required String tipo,
    required String categoria,
    required String dataInicio,
    required String horario,
    required String duracaoEstimada,
    required int vagasDisponiveis,
    required int vagasTotais,
    required String responsavel,
    required String organizacao,
    required String contactoEmail,
    required String contactoTelefone,
    String? descricaoCurta,
    String? dataFim,
    String? requisitos,
    String? beneficios,
    String? tarefas,
    String? imagemUrl,
    int? idadeMinima,
    String? experienciaNecessaria,
    String? website,
    int? pontosVoluntariado,
    String? publicoAlvo,
  }) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.createVoluntariado(
        nome: nome,
        descricao: descricao,
        localizacao: localizacao,
        tipo: tipo,
        categoria: categoria,
        dataInicio: dataInicio,
        horario: horario,
        duracaoEstimada: duracaoEstimada,
        vagasDisponiveis: vagasDisponiveis,
        vagasTotais: vagasTotais,
        responsavel: responsavel,
        organizacao: organizacao,
        contactoEmail: contactoEmail,
        contactoTelefone: contactoTelefone,
        descricaoCurta: descricaoCurta,
        dataFim: dataFim,
        requisitos: requisitos,
        beneficios: beneficios,
        tarefas: tarefas,
        imagemUrl: imagemUrl,
        idadeMinima: idadeMinima,
        experienciaNecessaria: experienciaNecessaria,
        website: website,
        pontosVoluntariado: pontosVoluntariado,
        publicoAlvo: publicoAlvo,
      );

      if (response.success) {
        _successMessage = response.message;
        await loadConteudos();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // Criar evento
  Future<bool> createEvento({
    required String nome,
    required String descricao,
    required String data,
    required String hora,
    required String localizacao,
    required String tipo,
    String? siteInscricao,
    bool eventoPago = false,
    double? preco,
    int? idCategoria,
    String? imagemUrl,
    String? responsavel,
    String? organizacao,
    String? contactoEmail,
    String? contactoTelefone,
  }) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.createEvento(
        nome: nome,
        descricao: descricao,
        data: data,
        hora: hora,
        localizacao: localizacao,
        tipo: tipo,
        siteInscricao: siteInscricao,
        eventoPago: eventoPago,
        preco: preco,
        idCategoria: idCategoria,
        imagemUrl: imagemUrl,
        responsavel: responsavel,
        organizacao: organizacao,
        contactoEmail: contactoEmail,
        contactoTelefone: contactoTelefone,
      );

      if (response.success) {
        _successMessage = response.message;
        await loadConteudos();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // Criar projeto
  Future<bool> createProjeto({
    required String nome,
    required String descricao,
    required String responsavel,
    required String organizacao,
    required String contactoEmail,
    required String contactoTelefone,
    String? descricaoCurta,
    String? localizacao,
    String? tipo,
    String? dataInicio,
    String? dataFim,
    String? website,
    String? imagemUrl,
    String? publicoAlvo,
    String? objetivos,
    String? tarefas,
    String? requisitos,
  }) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.createProjeto(
        nome: nome,
        descricao: descricao,
        responsavel: responsavel,
        organizacao: organizacao,
        contactoEmail: contactoEmail,
        contactoTelefone: contactoTelefone,
        descricaoCurta: descricaoCurta,
        localizacao: localizacao,
        tipo: tipo,
        dataInicio: dataInicio,
        dataFim: dataFim,
        website: website,
        imagemUrl: imagemUrl,
        publicoAlvo: publicoAlvo,
        objetivos: objetivos,
        tarefas: tarefas,
        requisitos: requisitos,
      );

      if (response.success) {
        _successMessage = response.message;
        await loadConteudos();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // Atualizar conteúdo
  Future<bool> updateConteudo({
    required String tipoConteudo,
    required int conteudoId,
    required Map<String, dynamic> dados,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.updateContent(
        tipoConteudo: tipoConteudo,
        conteudoId: conteudoId,
        dados: dados,
      );

      if (response.success) {
        _successMessage = response.message;
        await loadConteudos();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Eliminar conteúdo
  Future<bool> deleteConteudo({
    required String tipoConteudo,
    required int conteudoId,
    String? motivo,
  }) async {
    _isDeleting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.deleteContent(
        tipoConteudo: tipoConteudo,
        conteudoId: conteudoId,
        motivo: motivo,
      );

      if (response.success) {
        _successMessage = response.message;
        await loadConteudos();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  // Criar donativo
  Future<bool> createDonativo({
    required String nome,
    required String descricao,
    required String localizacao,
    String? tipo,
    String? categoria,
    String? itensPrecisos,
    String? comoDoar,
    String? horarioRecepcao,
    String? contactoEmail,
    String? contactoTelefone,
    String? imagemUrl,
    String? website,
  }) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.createDonativo(
        nome: nome,
        descricao: descricao,
        localizacao: localizacao,
        tipo: tipo,
        categoria: categoria,
        itensPrecisos: itensPrecisos,
        comoDoar: comoDoar,
        horarioRecepcao: horarioRecepcao,
        contactoEmail: contactoEmail,
        contactoTelefone: contactoTelefone,
        imagemUrl: imagemUrl,
        website: website,
      );

      if (response.success) {
        _successMessage = response.message;
        await loadConteudos();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // Donativos getter
  List<ConteudoInstituicao> get donativos =>
      _conteudos.where((c) => c.tipoConteudo == 'donativo').toList();

  // Atualizar perfil
  Future<bool> updateProfile(Map<String, dynamic> dados) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.updateProfile(dados: dados);

      if (response.success && response.data != null) {
        _currentInstitution = response.data;
        _successMessage = response.message;
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Alterar password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (response.success) {
        _successMessage = response.message;
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Eliminar conta da instituição
  Future<bool> deleteAccount() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _institutionService.deleteAccount();

      if (response.success) {
        _currentInstitution = null;
        _conteudos = [];
        _estatisticas = null;
        _successMessage = response.message;
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Limpar mensagem de erro
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Limpar mensagem de sucesso
  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  // Getters para conteúdos filtrados por tipo
  List<ConteudoInstituicao> get eventos =>
      _conteudos.where((c) => c.tipoConteudo == 'evento').toList();

  List<ConteudoInstituicao> get voluntariados =>
      _conteudos.where((c) => c.tipoConteudo == 'voluntariado').toList();

  List<ConteudoInstituicao> get projetos =>
      _conteudos.where((c) => c.tipoConteudo == 'projeto').toList();

  // Getters para conteúdos por status
  List<ConteudoInstituicao> get conteudosPendentes =>
      _conteudos.where((c) => c.isPendente).toList();

  List<ConteudoInstituicao> get conteudosAprovados =>
      _conteudos.where((c) => c.isAprovado).toList();

  List<ConteudoInstituicao> get conteudosRejeitados =>
      _conteudos.where((c) => c.isRejeitado).toList();
}
