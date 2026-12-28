// lib/pages/institution/institution_settings_privacy_page.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../main.dart';
import '../../providers/institution_provider.dart';
import '../../providers/theme_provider.dart';
import '../login_page.dart';

class InstitutionSettingsPrivacyPage extends StatefulWidget {
  const InstitutionSettingsPrivacyPage({super.key});

  @override
  State<InstitutionSettingsPrivacyPage> createState() =>
      _InstitutionSettingsPrivacyPageState();
}

class _InstitutionSettingsPrivacyPageState
    extends State<InstitutionSettingsPrivacyPage> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _biometricEnabled = false;
  bool _biometricAvailable = false;
  bool _locationEnabled = true;
  bool _analyticsEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final canAuthenticate =
          canCheckBiometrics || await _localAuth.isDeviceSupported();
      setState(() => _biometricAvailable = canAuthenticate);
    } on PlatformException {
      setState(() => _biometricAvailable = false);
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _biometricEnabled = prefs.getBool('inst_biometric_enabled') ?? false;
      _locationEnabled = prefs.getBool('inst_location_enabled') ?? true;
      _analyticsEnabled = prefs.getBool('inst_analytics_enabled') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<bool> _authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason:
            'Confirme a sua identidade para ativar a autenticação biométrica',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro na autenticação: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      if (!_biometricAvailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Autenticação biométrica não disponível neste dispositivo'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      final authenticated = await _authenticateWithBiometrics();
      if (authenticated) {
        setState(() => _biometricEnabled = true);
        await _savePreference('inst_biometric_enabled', true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Autenticação biométrica ativada com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } else {
      setState(() => _biometricEnabled = false);
      await _savePreference('inst_biometric_enabled', false);
    }
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isLoading = false;
    bool showCurrentPassword = false;
    bool showNewPassword = false;
    bool showConfirmPassword = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Alterar Palavra-passe'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: currentPasswordController,
                  obscureText: !showCurrentPassword,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    labelText: 'Palavra-passe atual',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(showCurrentPassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () => setDialogState(
                          () => showCurrentPassword = !showCurrentPassword),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPasswordController,
                  obscureText: !showNewPassword,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    labelText: 'Nova palavra-passe',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(showNewPassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () => setDialogState(
                          () => showNewPassword = !showNewPassword),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: !showConfirmPassword,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    labelText: 'Confirmar nova palavra-passe',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(showConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () => setDialogState(
                          () => showConfirmPassword = !showConfirmPassword),
                    ),
                  ),
                ),
                if (isLoading) ...[
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Palette.green7),
              onPressed: isLoading
                  ? null
                  : () async {
                      if (currentPasswordController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Introduza a palavra-passe atual'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }
                      if (newPasswordController.text.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'A nova palavra-passe deve ter pelo menos 6 caracteres'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }
                      if (newPasswordController.text !=
                          confirmPasswordController.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('As palavras-passe não coincidem'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setDialogState(() => isLoading = true);

                      final provider = context.read<InstitutionProvider>();
                      final success = await provider.changePassword(
                        currentPassword: currentPasswordController.text,
                        newPassword: newPasswordController.text,
                      );

                      if (context.mounted) Navigator.pop(ctx);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Palavra-passe alterada com sucesso!'
                                  : provider.errorMessage ??
                                      'Erro ao alterar palavra-passe',
                            ),
                            backgroundColor:
                                success ? Colors.green : Colors.red,
                          ),
                        );
                      }
                    },
              child: const Text('Guardar',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar Conta'),
        content: const Text(
          'Tem a certeza que deseja eliminar a conta da instituição? '
          'Esta ação é irreversível e todos os dados serão permanentemente apagados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteAccount();
            },
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final provider = context.read<InstitutionProvider>();
    final success = await provider.deleteAccount();

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Conta eliminada. Os dados serão removidos em 30 dias.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              provider.errorMessage ?? 'Erro ao eliminar conta'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showExportDataDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Exportar Dados (RGPD)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Escolha o formato de exportação dos dados da instituição.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 14),
              ),
              const SizedBox(height: 20),
              _buildExportOption(
                icon: Icons.table_chart,
                title: 'CSV',
                subtitle: 'Para análise em Excel',
                onTap: () {
                  Navigator.pop(ctx);
                  _exportData('csv');
                },
              ),
              _buildExportOption(
                icon: Icons.picture_as_pdf,
                title: 'PDF',
                subtitle: 'Para relatórios e documentação',
                onTap: () {
                  Navigator.pop(ctx);
                  _exportData('pdf');
                },
              ),
              _buildExportOption(
                icon: Icons.code,
                title: 'JSON',
                subtitle: 'Para backup técnico',
                onTap: () {
                  Navigator.pop(ctx);
                  _exportData('json');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.brightness == Brightness.dark ? Palette.darkSurfaceVariant : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Palette.green1,
              child: Icon(icon, color: Palette.green7),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.6))),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: theme.colorScheme.onSurface.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }

  Future<void> _exportData(String format) async {
    final institution =
        context.read<InstitutionProvider>().currentInstitution;

    if (institution == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro: Instituição não encontrada'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final data = {
        'dados_instituicao': {
          'nome': institution.nome,
          'email': institution.email,
          'telefone': institution.telefone ?? 'Não definido',
          'tipo': institution.tipoInstituicaoFormatado,
          'morada': institution.morada ?? 'Não definida',
          'website': institution.website ?? 'Não definido',
          'nif': institution.nif ?? 'Não definido',
          'responsavel': institution.nomeResponsavel,
        },
        'exportado_em': DateTime.now().toIso8601String(),
        'versao_app': '1.0.0',
      };

      String filePath;
      switch (format) {
        case 'csv':
          filePath = await _exportToCSV(data);
          break;
        case 'pdf':
          filePath = await _exportToPDF(data, institution.nome);
          break;
        default:
          filePath = await _exportToJSON(data);
      }

      if (mounted) Navigator.pop(context);

      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Exportação de Dados - ${institution.nome}',
        text: 'Dados exportados da app Conecta-te',
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao exportar dados: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String> _exportToCSV(Map<String, dynamic> data) async {
    final buffer = StringBuffer();
    buffer.writeln('Campo,Valor');
    buffer.writeln('--- DADOS DA INSTITUIÇÃO ---,');
    final dados = data['dados_instituicao'] as Map<String, dynamic>;
    dados.forEach((key, value) {
      buffer.writeln('$key,"$value"');
    });
    buffer.writeln('exportado_em,"${data['exportado_em']}"');

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/dados_instituicao.csv');
    await file.writeAsString(buffer.toString());
    return file.path;
  }

  Future<String> _exportToPDF(
      Map<String, dynamic> data, String nomeInst) async {
    final pdf = pw.Document();
    final dados = data['dados_instituicao'] as Map<String, dynamic>;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Header(
              level: 0,
              child: pw.Text('Conecta-te - Exportação de Dados'),
            ),
            pw.SizedBox(height: 20),
            pw.Text('DADOS DA INSTITUIÇÃO',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            ...dados.entries.map(
              (e) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                        child: pw.Text(
                            e.key.replaceAll('_', ' ').toUpperCase())),
                    pw.Expanded(child: pw.Text(e.value.toString())),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text(
              'Documento gerado em: ${data['exportado_em']}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/dados_instituicao.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  Future<String> _exportToJSON(Map<String, dynamic> data) async {
    final jsonString =
        const JsonEncoder.withIndent('  ').convert(data);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/dados_instituicao.json');
    await file.writeAsString(jsonString);
    return file.path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações e Privacidade'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.security,
                            size: 40, color: Palette.green7),
                        const SizedBox(height: 12),
                        const Text(
                          'Segurança e Privacidade',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gerir as definições de segurança e dados',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Segurança
                  _buildSectionTitle('Segurança'),
                  _buildOptionTile(
                    icon: Icons.lock,
                    title: 'Alterar Palavra-passe',
                    subtitle: 'Atualizar a palavra-passe de acesso',
                    onTap: _showChangePasswordDialog,
                  ),
                  _buildSwitchTile(
                    icon: Icons.fingerprint,
                    title: 'Autenticação Biométrica',
                    subtitle: _biometricAvailable
                        ? 'Usar impressão digital ou Face ID'
                        : 'Não disponível neste dispositivo',
                    value: _biometricEnabled,
                    onChanged: _biometricAvailable
                        ? (value) => _toggleBiometric(value)
                        : (value) {},
                  ),

                  const SizedBox(height: 16),

                  // Privacidade
                  _buildSectionTitle('Privacidade'),
                  _buildSwitchTile(
                    icon: Icons.location_on,
                    title: 'Serviços de Localização',
                    subtitle: 'Permitir acesso à localização',
                    value: _locationEnabled,
                    onChanged: (value) {
                      setState(() => _locationEnabled = value);
                      _savePreference('inst_location_enabled', value);
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.analytics,
                    title: 'Análise de Uso',
                    subtitle:
                        'Ajudar a melhorar a app com dados anónimos',
                    value: _analyticsEnabled,
                    onChanged: (value) {
                      setState(() => _analyticsEnabled = value);
                      _savePreference('inst_analytics_enabled', value);
                    },
                  ),

                  const SizedBox(height: 16),

                  // Aparência
                  _buildSectionTitle('Aparência'),
                  _buildSwitchTile(
                    icon: Icons.dark_mode,
                    title: 'Tema Escuro',
                    subtitle: 'Ativar modo escuro na aplicação',
                    value: context.watch<ThemeProvider>().isDarkMode,
                    onChanged: (value) {
                      context.read<ThemeProvider>().toggleTheme();
                    },
                  ),

                  const SizedBox(height: 16),

                  // Dados Pessoais
                  _buildSectionTitle('Dados da Instituição'),
                  _buildOptionTile(
                    icon: Icons.download,
                    title: 'Exportar Dados',
                    subtitle: 'Descarregar uma cópia dos dados',
                    onTap: _showExportDataDialog,
                  ),
                  _buildOptionTile(
                    icon: Icons.delete_forever,
                    title: 'Eliminar Conta',
                    subtitle: 'Remover permanentemente a conta',
                    color: Colors.red,
                    onTap: _showDeleteAccountDialog,
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Palette.green7,
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color != null
                  ? color.withOpacity(0.1)
                  : Palette.green1,
              child: Icon(icon, color: color ?? Palette.green7),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: color ?? theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                        fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.6)),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: theme.colorScheme.onSurface.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SwitchListTile(
        secondary: CircleAvatar(
          backgroundColor: Palette.green1,
          child: Icon(icon, color: Palette.green7),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle,
            style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.6))),
        value: value,
        onChanged: onChanged,
        activeTrackColor: Palette.green7,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
