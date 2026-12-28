// lib/widgets/legal/legal_consent_checkboxes.dart

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';

/// Widget para mostrar checkboxes de consentimento legal
/// USO: Tela de registo - obrigatório antes de criar conta
/// 
/// Exemplo:
/// ```dart
/// LegalConsentCheckboxes(
///   onChanged: (termsAccepted, ageConfirmed) {
///     setState(() {
///       _canRegister = termsAccepted && ageConfirmed;
///     });
///   },
/// )
/// ```
class LegalConsentCheckboxes extends StatefulWidget {
  /// Callback chamado quando algum checkbox muda
  /// [termsAccepted] - Aceitou termos e privacidade?
  /// [ageConfirmed] - Confirmou idade mínima?
  final Function(bool termsAccepted, bool ageConfirmed) onChanged;
  
  const LegalConsentCheckboxes({
    Key? key,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<LegalConsentCheckboxes> createState() => _LegalConsentCheckboxesState();
}

class _LegalConsentCheckboxesState extends State<LegalConsentCheckboxes> {
  bool _termsAccepted = false;
  bool _ageConfirmed = false;

  // ⚠️ IMPORTANTE: Substituir com os teus URLs reais após hospedar
  static const String _termsUrl = 'https://conecta-te.pt/termos-condicoes.html';
  static const String _privacyUrl = 'https://conecta-te.pt/politica-privacidade.html';

  void _updateConsent() {
    widget.onChanged(_termsAccepted, _ageConfirmed);
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível abrir o link'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título da seção
          const Row(
            children: [
              Icon(Icons.gavel, color: Color(0xFF6CB245), size: 20),
              SizedBox(width: 8),
              Text(
                'Consentimentos Obrigatórios',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E2E),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Checkbox 1: Termos e Privacidade
          InkWell(
            onTap: () {
              setState(() {
                _termsAccepted = !_termsAccepted;
                _updateConsent();
              });
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _termsAccepted,
                    onChanged: (value) {
                      setState(() {
                        _termsAccepted = value ?? false;
                        _updateConsent();
                      });
                    },
                    activeColor: const Color(0xFF6CB245),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'Li e aceito os '),
                        TextSpan(
                          text: 'Termos e Condições',
                          style: const TextStyle(
                            color: Color(0xFF6CB245),
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => _launchUrl(_termsUrl),
                        ),
                        const TextSpan(text: ' e a '),
                        TextSpan(
                          text: 'Política de Privacidade',
                          style: const TextStyle(
                            color: Color(0xFF6CB245),
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => _launchUrl(_privacyUrl),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Checkbox 2: Confirmação de Idade
          InkWell(
            onTap: () {
              setState(() {
                _ageConfirmed = !_ageConfirmed;
                _updateConsent();
              });
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _ageConfirmed,
                    onChanged: (value) {
                      setState(() {
                        _ageConfirmed = value ?? false;
                        _updateConsent();
                      });
                    },
                    activeColor: const Color(0xFF6CB245),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'Confirmo que tenho 16 ou mais anos de idade ',
                        ),
                        TextSpan(
                          text: 'OU ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: 'tenho autorização dos meus pais/responsáveis legais.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Info adicional
          if (!_termsAccepted || !_ageConfirmed) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ambos os consentimentos são obrigatórios para criar conta.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}