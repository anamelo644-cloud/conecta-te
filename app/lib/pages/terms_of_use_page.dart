// lib/pages/terms_of_use_page.dart

import 'package:flutter/material.dart';
import '../main.dart';

class TermsOfUsePage extends StatelessWidget {
  const TermsOfUsePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Termos de Uso'),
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
                  Icon(Icons.description, size: 40, color: Palette.green7),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Termos de Uso',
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
              '1. Aceitação dos Termos',
              'Ao utilizar a aplicação Conecta-te, você concorda com estes Termos de Uso. '
                  'Se não concordar com algum dos termos, não deverá utilizar a aplicação.',
            ),

            _buildSection(
              context,
              '2. Descrição do Serviço',
              'O Conecta-te é uma plataforma que conecta voluntários com organizações e '
                  'projetos sociais. A aplicação permite:\n\n'
                  '- Participar em eventos de voluntariado\n'
                  '- Contribuir para projetos sociais\n'
                  '- Fazer e receber donativos\n'
                  '- Acumular pontos e resgatar recompensas',
            ),

            _buildSection(
              context,
              '3. Registo e Conta',
              'Para utilizar o Conecta-te, deve criar uma conta fornecendo informações '
                  'verdadeiras e atualizadas. Você é responsável por:\n\n'
                  '- Manter a confidencialidade da sua senha\n'
                  '- Todas as atividades realizadas na sua conta\n'
                  '- Notificar imediatamente qualquer uso não autorizado',
            ),

            _buildSection(
              context,
              '4. Conduta do Utilizador',
              'Ao utilizar o Conecta-te, concorda em:\n\n'
                  '- Não publicar conteúdo ofensivo ou ilegal\n'
                  '- Respeitar outros utilizadores e organizações\n'
                  '- Não utilizar a plataforma para fins comerciais não autorizados\n'
                  '- Cumprir com os compromissos de voluntariado assumidos',
            ),

            _buildSection(
              context,
              '5. Sistema de Pontos',
              'Os pontos são atribuídos pela participação em atividades de voluntariado. '
                  'O Conecta-te reserva-se o direito de:\n\n'
                  '- Modificar o sistema de pontos\n'
                  '- Remover pontos obtidos de forma fraudulenta\n'
                  '- Alterar as recompensas disponíveis',
            ),

            _buildSection(
              context,
              '6. Propriedade Intelectual',
              'Todo o conteúdo da aplicação, incluindo logótipos, textos e imagens, '
                  'é propriedade do Conecta-te ou dos seus parceiros. É proibida a reprodução '
                  'sem autorização prévia.',
            ),

            _buildSection(
              context,
              '7. Limitação de Responsabilidade',
              'O Conecta-te não se responsabiliza por:\n\n'
                  '- Danos resultantes do uso da aplicação\n'
                  '- Interrupções no serviço\n'
                  '- Ações de terceiros ou organizações parceiras',
            ),

            _buildSection(
              context,
              '8. Modificações',
              'Reservamo-nos o direito de modificar estes termos a qualquer momento. '
                  'As alterações serão comunicadas através da aplicação.',
            ),

            _buildSection(
              context,
              '9. Contacto',
              'Para questões sobre estes Termos de Uso, contacte-nos através de:\n\n'
                  'Email: conectate.suporte.pt@gmail.com',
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
