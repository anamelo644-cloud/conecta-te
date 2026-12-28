// lib/pages/institution/institution_guia_page.dart

import 'package:flutter/material.dart';
import '../../main.dart';

class InstitutionGuiaPage extends StatelessWidget {
  const InstitutionGuiaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Como Funciona'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Palette.green7, Palette.green5],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.school, color: Colors.white, size: 40),
                SizedBox(height: 12),
                Text(
                  'Guia para Instituições',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Saiba como utilizar a plataforma Conecta-te para publicar conteúdos e alcançar a comunidade certa.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Como funciona
          _buildSection(
            title: 'Como funciona?',
            icon: Icons.info_outline,
            content:
                'O Conecta-te permite à sua instituição publicar oportunidades de voluntariado, eventos, projetos sociais e donativos exclusivamente da zona metropolitana do Porto, conectando-se diretamente com pessoas que querem ajudar e com quem precisa de apoio. '
                'Após a publicação, o administrador revê o conteúdo antes de ficar visível para os utilizadores da app.',
          ),
          const SizedBox(height: 16),

          // Voluntariados
          _buildContentTypeCard(
            title: 'Voluntariados',
            icon: Icons.volunteer_activism,
            color: Palette.green7,
            description:
              'Publique oportunidades de voluntariado indicando localização, horário, contacto, requisitos, etc. '
              'Escolha se a oportunidade é para quem quer ajudar (visível para Ajudantes e Híbridos) ou para quem precisa de ajuda (visível para Beneficiários e Híbridos). '
              'Os Ajudantes que participarem ganham pontos ao submeter comprovativo fotográfico, trocáveis por recompensas.',
            steps: [
              'Vá à tab "Criar" e selecione "Voluntariado"',
              'Preencha o formulário indicado',
              'Submeta e aguarde aprovação do administrador',
            ],
          ),
          const SizedBox(height: 16),

          // Eventos
          _buildContentTypeCard(
            title: 'Eventos',
            icon: Icons.event,
            color: Palette.green7,
            description:
                'Divulgue eventos culturais, desportivos, educativos ou comunitários na área metropolitana do Porto. '
                'Os eventos são visíveis para todos os utilizadores na aplicação. '
                'Os interessados veem as informações e comparecem, ou contactam a instituição caso seja necessário.',
            steps: [
              'Vá à tab "Criar" e selecione "Evento"',
              'Preencha o título, descrição e localização',
              'Submeta e aguarde aprovação do administrador',
            ],
          ),
          const SizedBox(height: 16),

          // Projetos Sociais
          _buildContentTypeCard(
            title: 'Projetos Sociais',
            icon: Icons.assignment,
            color: Palette.green8,
            description:
                'Publique projetos sociais da sua instituição, como programas de apoio contínuo, iniciativas comunitárias ou serviços regulares. '
                'Escolha se o projeto é para quem quer ajudar (Ajudantes e Híbridos) ou para quem precisa de ajuda (Beneficiários e Híbridos). '
                'Os interessados contactam diretamente a instituição através do contacto fornecido.',
            steps: [
              'Vá à tab "Criar" e selecione "Projeto"',
              'Preencha o formulário indicado',
              'Submeta e aguarde aprovação',
            ],
          ),
          const SizedBox(height: 16),

          // Donativos
          _buildContentTypeCard(
            title: 'Donativos',
            icon: Icons.card_giftcard,
            color: Palette.green7,
            description:
                'Publique locais onde é possível fazer donativos, sejam físicos ou online. '
                'Indique os tipos de donativos aceites (roupa, alimentos, brinquedos, etc.), como proceder para doar e, se aplicável, horário de funcionamento e morada, ou website para doações online. '
                'Visível para Ajudantes e Híbridos.',
            steps: [
              'Vá à tab "Criar" e selecione "Donativo"',
              'Preencha o formulário indicado',
              'Submeta e aguarde aprovação do administrador',
            ],
          ),
          const SizedBox(height: 16),

          // Tipos de Utilizadores
          _buildSection(
            title: 'Tipos de utilizadores na app',
            icon: Icons.people_alt,
            content:
                'A app Conecta-te tem três tipos de utilizadores, e é importante compreendê-los ao criar voluntariados:\n\n'
                '- Ajudantes: Pessoas que querem oferecer o seu tempo e competências para ajudar. Participam em voluntariados, ganham pontos e trocam por recompensas.\n\n'
                '- Beneficiários: Pessoas que precisam de apoio e procuram ajuda na comunidade. Podem encontrar voluntariados, projetos e eventos que respondam às suas necessidades.\n\n'
                '- Híbridos: Utilizadores que tanto ajudam como precisam de ajuda. Têm acesso a todo o conteúdo da plataforma.\n\n'
                'Ao criar um voluntariado, o campo "Destinado a" permite definir se a oportunidade é para quem quer ajudar ou para quem precisa de ajuda, garantindo que chega às pessoas certas.',
          ),
          const SizedBox(height: 16),

          // Processo de Aprovação
          _buildSection(
            title: 'Processo de Aprovação',
            icon: Icons.verified,
            content:
                'Todos os conteúdos publicados passam por um processo de revisão pelo administrador da plataforma. '
                'Isto garante a qualidade e segurança dos conteúdos apresentados aos utilizadores.\n\n'
                '- Pendente: O conteúdo foi submetido e aguarda revisão\n'
                '- Aprovado: O conteúdo está visível para todos os utilizadores\n'
                '- Rejeitado: O conteúdo não foi aprovado (veja o motivo e edite)',
          ),
          const SizedBox(height: 16),

          // Como os utilizadores veem
          _buildSection(
            title: 'Como os utilizadores veem o seu conteúdo?',
            icon: Icons.phone_android,
            content:
                'Após a aprovação, o seu conteúdo aparece na app dos utilizadores:\n\n'
                '• Voluntariados: na secção "Voluntariados"\n'
                '• Projetos Sociais: na secção "Projetos Sociais"\n'
                '• Eventos: na secção "Eventos"\n'
                '• Donativos: na secção "Donativos"\n\n'
                'Em cada secção, os utilizadores podem:\n'
                '• Pesquisar por nome ou palavra-chave\n'
                '• Filtrar por categoria\n'
                '• Ver num mapa os conteúdos mais próximos\n'
                '• Clicar num card para ver todos os detalhes publicados\n\n'
                'Os utilizadores recebem notificações quando novo conteúdo é publicado.',
          ),
          const SizedBox(height: 16),

          // Dicas
          _buildSection(
            title: 'Dicas para melhor visibilidade',
            icon: Icons.lightbulb,
            content:
                '- Adicione sempre uma imagem atrativa ao seu conteúdo\n'
                '- Escreva descrições claras e detalhadas\n'
                '- Mantenha os contactos atualizados\n'
                '- Adicione o website da sua instituição\n'
                '- Atualize regularmente as vagas e datas\n'
                '- Esteja sempre atento às notificações',
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark ? theme.cardColor : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: Palette.green7, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Palette.green8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                content,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContentTypeCard({
    required String title,
    required IconData icon,
    required Color color,
    required String description,
    required List<String> steps,
  }) {
    return Builder(
      builder: (context) {
      final theme = Theme.of(context);
      return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header colorido
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Descricao
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Como criar:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...steps.asMap().entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${entry.key + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}
