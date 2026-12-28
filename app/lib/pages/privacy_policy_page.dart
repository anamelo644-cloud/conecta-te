// lib/pages/privacy_policy_page.dart

import 'package:flutter/material.dart';
import '../main.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Política de Privacidade'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).padding.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.privacy_tip, size: 40, color: Palette.green7),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Política de Privacidade',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Última atualização: Janeiro 2025',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _buildSection(
              context,
              '1. Introdução',
              'O Conecta-te compromete-se a proteger a sua privacidade. Esta política '
                  'descreve como recolhemos, utilizamos e protegemos os seus dados pessoais '
                  'em conformidade com o Regulamento Geral de Proteção de Dados (RGPD).',
            ),

            _buildSection(
              context,
              '2. Dados Recolhidos',
              'Recolhemos os seguintes tipos de dados:\n\n'
                  'Dados de Registo:\n'
                  '- Nome completo\n'
                  '- Endereço de email\n'
                  '- Número de telefone (opcional)\n'
                  '- Data de nascimento\n'
                  '- Morada (opcional)\n'
                  '- Foto de perfil (opcional)\n\n'
                  'Dados de Utilização:\n'
                  '- Histórico de participações\n'
                  '- Pontos acumulados\n'
                  '- Recompensas resgatadas',
            ),

            _buildSection(
              context,
              '3. Finalidade do Tratamento',
              'Os seus dados são utilizados para:\n\n'
                  '- Criar e gerir a sua conta\n'
                  '- Permitir a participação em voluntariados,eventos e projetos\n'
                  '- Gerir o sistema de pontos e recompensas\n'
                  '- Enviar notificações relevantes\n'
                  '- Melhorar os nossos serviços\n'
                  '- Cumprir obrigações legais',
            ),

            _buildSection(
              context,
              '4. Base Legal',
              'O tratamento dos seus dados baseia-se em:\n\n'
                  '- Consentimento: dado no momento do registo\n'
                  '- Execução de contrato: para prestar os serviços\n'
                  '- Interesse legítimo: para melhorar a plataforma\n'
                  '- Obrigação legal: quando exigido por lei',
            ),

            _buildSection(
              context,
              '5. Partilha de Dados',
              'Os seus dados podem ser partilhados com:\n\n'
                  '- Organizações parceiras (apenas dados necessários para eventos)\n'
                  '- Prestadores de serviços técnicos\n'
                  '- Autoridades competentes (quando legalmente exigido)\n\n'
                  'Nunca vendemos os seus dados a terceiros.',
            ),

            _buildSection(
              context,
              '6. Segurança',
              'Implementamos medidas de segurança para proteger os seus dados:\n\n'
                  '- Encriptação de dados em trânsito e em repouso\n'
                  '- Acesso restrito a dados pessoais\n'
                  '- Monitorização regular de segurança\n'
                  '- Backups regulares',
            ),

            _buildSection(
              context,
              '7. Retenção de Dados',
              'Mantemos os seus dados enquanto a sua conta estiver ativa. '
                  'Após o encerramento da conta, os dados são eliminados num prazo de 30 dias, '
                  'exceto quando a retenção é exigida por lei.',
            ),

            _buildSection(
              context,
              '8. Os Seus Direitos',
              'Ao abrigo do RGPD, tem os seguintes direitos:\n\n'
                  '- Direito de acesso aos seus dados\n'
                  '- Direito de retificação de dados incorretos\n'
                  '- Direito ao apagamento (direito a ser esquecido)\n'
                  '- Direito à limitação do tratamento\n'
                  '- Direito à portabilidade dos dados\n'
                  '- Direito de oposição ao tratamento\n\n'
                  'Para exercer estes direitos, contacte-nos.',
            ),

            _buildSection(
              context,
              '9. Cookies',
              'A aplicação móvel não utiliza cookies. Utilizamos apenas o armazenamento '
                  'local do dispositivo para guardar as suas preferências e dados de sessão.',
            ),

            _buildSection(
              context,
              '10. Alterações à Política',
              'Podemos atualizar esta política periodicamente. Notificaremos sobre '
                  'alterações significativas através da aplicação ou por email.',
            ),

            _buildSection(
              context,
              '11. Contacto',
              'Para questões sobre privacidade ou exercer os seus direitos:\n\n'
                  'Email: conectate.suporte.pt@gmail.com\n'
                  'Encarregado de Proteção de Dados: conectate.suporte.pt@gmail.com',
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Palette.green7,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurface,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
