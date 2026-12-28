# Conecta-te — Documentação da Base de Dados
**Charset:** utf8mb4

---

## Diagrama de Relações (resumo)

```
utilizadores ────────────────────────────────────────────┐
     │  id                                                │
     ├──► participacoes (id_utilizador)                   │
     ├──► resgates (id_utilizador)                        │
     ├──► notificacoes_config (id_utilizador)             │
     ├──► notificacoes_enviadas (id_utilizador)           │
     └──► certificados (id_utilizador)                    │
                                                          │
voluntariados ──────────────────────────────────────────►│
projetos ───────────────────────────────────────────────►│ participacoes
eventos                                                   │
                                                          │
instituicoes ────────────────────────────────────────────┘
     │  id
     ├──► voluntariados (instituicao_id)
     ├──► eventos (instituicao_id)
     ├──► projetos (instituicao_id)
     └──► donativos (instituicao_id)

recompensas ◄──── resgates (id_recompensa)
categorias  ◄──── eventos (id_categoria)
```

---

## Tabelas

---

### `utilizadores`
Utilizadores registados na aplicação móvel.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | |
| `email` | VARCHAR UNIQUE | |
| `password` | VARCHAR | Hash bcrypt (password_hash) |
| `tipo` | ENUM | `beneficiario`, `ajudante`, `hibrido`, `admin` |
| `idade` | INT | Mínimo 16 anos |
| `genero` | VARCHAR | `feminino`, `masculino`, `outro`, `prefiro_nao_dizer` |
| `telefone` | VARCHAR | Opcional |
| `morada` | VARCHAR | Opcional |
| `data_nascimento` | DATE | Opcional |
| `foto_perfil` | VARCHAR | Caminho relativo ou URL completa (Google) |
| `pontos` | INT | Default 0; incrementado ao aprovar participações |
| `data_criacao` | DATETIME | NOW() no registo |
| `email_verificado` | TINYINT | 0 = não verificado, 1 = verificado |
| `conta_eliminada` | TINYINT | 0 = ativa, 1 = eliminada (soft delete) |
| `google_id` | VARCHAR | ID da conta Google (login social) |
| `auth_token` | VARCHAR | Bearer token gerado no login |
| `token_expiry` | DATETIME | Expiração do token |
| `fcm_token` | VARCHAR | Token Firebase para notificações push |

**Relações:** → `participacoes`, `resgates`, `notificacoes_config`, `notificacoes_enviadas`, `certificados`

---

### `eventos`
Eventos sociais/culturais (criados pelo admin ou por instituições aprovadas).

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | |
| `descricao` | TEXT | |
| `localizacao` | VARCHAR | |
| `tipo` | VARCHAR | Ex: `cultural`, `desporto`, `solidariedade` |
| `data` | DATE | Data do evento |
| `hora` | TIME | Hora do evento |
| `site_inscricao` | VARCHAR | URL de inscrição externa (opcional) |
| `evento_pago` | TINYINT | 0 = gratuito, 1 = pago |
| `preco` | DECIMAL | Null se gratuito |
| `imagem_url` | VARCHAR | URL da imagem de capa |
| `responsavel` | VARCHAR | Nome do responsável |
| `organizacao` | VARCHAR | Nome da organização |
| `contacto_email` | VARCHAR | Email de contacto |
| `contacto_telefone` | VARCHAR | Telefone de contacto |
| `id_categoria` | INT FK | → `categorias.id` |
| `status` | VARCHAR | `aprovado`, `pendente`, `rejeitado` (NULL = admin) |
| `instituicao_id` | INT FK | → `instituicoes.id` (NULL se criado pelo admin) |

**Nota:** A app só mostra eventos com `status = 'aprovado'` ou NULL (criados pelo admin) e com `data >= CURDATE()`.

---

### `voluntariados`
Oportunidades de voluntariado.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | |
| `descricao` | TEXT | |
| `localizacao` | VARCHAR | |
| `tipo` | VARCHAR | Tipo de voluntariado |
| `categoria` | VARCHAR | Categoria temática |
| `data_inicio` | DATE | |
| `data_fim` | DATE | NULL = sem fim definido |
| `vagas_disponiveis` | INT | |
| `estado` | VARCHAR | `ativo`, `concluido` (atualizado pelo cron) |
| `status` | VARCHAR | `aprovado`, `pendente`, `rejeitado` (NULL = admin) |
| `publico_alvo` | VARCHAR | `beneficiario`, `ajudante`, `todos` |
| `responsavel` | VARCHAR | |
| `instituicao_id` | INT FK | → `instituicoes.id` |

**Nota:** Cron job (`cron_marcar_expirados.php`) corre diariamente e muda `estado` para `concluido` quando `data_fim < CURDATE()`.

---

### `projetos`
Projetos sociais de longa duração.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | |
| `descricao` | TEXT | |
| `localizacao` | VARCHAR | |
| `tipo` | VARCHAR | |
| `data_inicio` | DATE | |
| `data_fim` | DATE | NULL = sem fim definido |
| `estado` | VARCHAR | `ativo`, `concluido` |
| `status` | VARCHAR | `aprovado`, `pendente`, `rejeitado` |
| `publico_alvo` | VARCHAR | `beneficiario`, `ajudante`, `todos` |
| `instituicao_id` | INT FK | → `instituicoes.id` |

---

### `donativos`
Pedidos de donativo publicados por instituições.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | |
| `descricao` | TEXT | |
| `tipo` | VARCHAR | Tipo de bem pedido |
| `categoria` | VARCHAR | Categoria temática |
| `estado` | VARCHAR | `ativo`, `encerrado` |
| `status` | VARCHAR | `aprovado`, `pendente`, `rejeitado` |
| `instituicao_id` | INT FK | → `instituicoes.id` |

---

### `participacoes`
Registo de participações submetidas pelos utilizadores (em voluntariados ou projetos).

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `id_utilizador` | INT FK | → `utilizadores.id` |
| `tipo` | VARCHAR | `voluntariado` ou `projeto` |
| `id_atividade` | INT | ID do voluntariado ou projeto |
| `nome_atividade` | VARCHAR | Nome da atividade (denormalizado) |
| `data_participacao` | DATE | Data em que participou |
| `descricao_atividade` | TEXT | Descrição fornecida pelo utilizador |
| `foto_comprovativo` | VARCHAR | Nome do ficheiro em `/uploads/participacoes/` |
| `estado` | VARCHAR | `pendente`, `aprovada`, `rejeitada` |
| `pontos_atribuir` | INT | Pontos a atribuir (default 5) |
| `data_submissao` | DATETIME | NOW() ao submeter |
| `data_validacao` | DATETIME | Preenchido ao aprovar/rejeitar |
| `id_admin_validador` | INT | ID do admin que validou |
| `observacoes_admin` | TEXT | Notas do admin (motivo de rejeição) |

**Fluxo:** Utilizador submete (estado=`pendente`) → Admin aprova/rejeita → Se aprovada, `pontos` do utilizador são incrementados numa transação MySQL.

---

### `recompensas`
Catálogo de recompensas disponíveis para troca de pontos.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | |
| `descricao` | TEXT | |
| `pontos_necessarios` | INT | Custo em pontos |
| `tipo` | VARCHAR | `produto`, `voucher`, `experiencia` |
| `imagem_url` | VARCHAR | |
| `stock` | INT | NULL = ilimitado |
| `total_resgates` | INT | Contador total de resgates |

---

### `resgates`
Histórico de resgates de recompensas por utilizadores.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `id_utilizador` | INT FK | → `utilizadores.id` |
| `id_recompensa` | INT FK | → `recompensas.id` |
| `pontos_gastos` | INT | Pontos deduzidos no resgate |
| `estado` | VARCHAR | `pendente`, `enviado`, `entregue` |
| `morada_envio` | TEXT | Para recompensas físicas |
| `codigo` | VARCHAR(50) | Código único gerado para vouchers digitais |
| `data_resgate` | TIMESTAMP | CURRENT_TIMESTAMP |

**Regra:** Cada utilizador só pode resgatar cada recompensa uma vez. O sistema verifica antes de processar.

---

### `instituicoes`
Organizações/instituições parceiras que publicam conteúdo na plataforma.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | Nome da instituição |
| `email` | VARCHAR UNIQUE | |
| `password` | VARCHAR | Hash bcrypt |
| `telefone` | VARCHAR | |
| `descricao` | TEXT | |
| `tipo_instituicao` | VARCHAR | Ex: `IPSS`, `Fundação`, `Associação` |
| `areas_atuacao` | JSON | Array de áreas (ex: `["saúde","educação"]`) |
| `nome_responsavel` | VARCHAR | |
| `nif` | VARCHAR | Opcional |
| `morada` | VARCHAR | Opcional |
| `website` | VARCHAR | Opcional |
| `logo` | VARCHAR | URL do logótipo |
| `email_responsavel` | VARCHAR | Opcional |
| `telefone_responsavel` | VARCHAR | Opcional |
| `status` | VARCHAR | `pendente`, `aprovada`, `rejeitada` |
| `fcm_token` | VARCHAR | Token Firebase para notificações push |
| `fcm_platform` | VARCHAR | `android` ou `ios` |

**Fluxo:** Instituição regista-se → fica `pendente` → Admin aprova/rejeita no painel → Se aprovada, pode aceder ao painel de instituição e criar conteúdos.

---

### `categorias`
Categorias de eventos.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `nome` | VARCHAR | Ex: `Desporto`, `Cultura`, `Solidariedade` |

---

### `notificacoes_config`
Preferências de notificação por utilizador.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id_utilizador` | INT FK | → `utilizadores.id` |
| `novos_eventos` | TINYINT | 1 = ativo (default) |
| `novos_voluntariados` | TINYINT | |
| `novos_projetos` | TINYINT | |
| `novos_donativos` | TINYINT | |
| `participacao_validada` | TINYINT | Notificar quando participação é aprovada/rejeitada |
| `novas_recompensas` | TINYINT | |
| `anuncios_gerais` | TINYINT | |

**Nota:** Se o utilizador não tiver registo nesta tabela, assume-se que quer receber tudo.

---

### `notificacoes_enviadas`
Histórico de notificações push enviadas (inbox na app).

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `id_utilizador` | INT FK | → `utilizadores.id` |
| `tipo` | VARCHAR | Ex: `participacao_aprovada`, `novo_evento` |
| `titulo` | VARCHAR | Título da notificação |
| `mensagem` | TEXT | Corpo da notificação |
| `dados_extra` | JSON | Dados adicionais (ex: id do conteúdo) |
| `lida` | TINYINT | 0 = não lida, 1 = lida |
| `enviada_em` | DATETIME | |
| `lida_em` | DATETIME | NULL se ainda não lida |

---

### `password_reset_codes`
Códigos temporários para recuperação de password.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `email` | VARCHAR | Email do utilizador/instituição |
| `code` | VARCHAR(6) | Código de 6 dígitos gerado com `random_int()` |
| `expiry` | DATETIME | Válido por 15 minutos |
| `token` | VARCHAR(64) | Token para a etapa de reset |
| `token_expiry` | DATETIME | |
| `created_at` | TIMESTAMP | |

---

### `email_verificacao`
Controlo de verificação de email no registo.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `id_utilizador` | INT FK | → `utilizadores.id` |
| `token` | VARCHAR | Token de verificação enviado por email |
| `expiry` | DATETIME | |
| `created_at` | TIMESTAMP | |

---

### `certificados`
Certificados de participação emitidos.

| Coluna | Tipo | Notas |
|--------|------|-------|
| `id` | INT PK AUTO_INCREMENT | |
| `id_utilizador` | INT FK | → `utilizadores.id` |
| `titulo` | VARCHAR | |
| `data_emissao` | DATE | |
| `ficheiro` | VARCHAR | Caminho do PDF gerado |

---

## Constantes da Aplicação (api_config.php)

```php
PONTOS_POR_PARTICIPACAO = 10   // pontos base (referência)
PONTOS_POR_VOLUNTARIADO = 20   // pontos base (referência)
MAX_UPLOAD_SIZE         = 5MB  // tamanho máximo de upload
TIPOS_UTILIZADOR        = ['beneficiario', 'ajudante', 'hibrido', 'admin']
```

**Nota:** Na prática, as participações atribuem **5 pontos** fixos (definido em `submit_participacao.php`). O valor final de pontos a atribuir é guardado em `participacoes.pontos_atribuir` e só é creditado ao utilizador quando o admin aprova.

---

## Uploads / Ficheiros

| Diretório | Conteúdo |
|-----------|----------|
| `/uploads/participacoes/` | Fotos comprovativas de participações |
| `/uploads/perfis/` | Fotos de perfil dos utilizadores |
| `/uploads/conteudos/` | Imagens de voluntariados/eventos/projetos |

Nomenclatura dos ficheiros: `participacao_{id_utilizador}_{timestamp}_{uniqid}.{extensao}`

---

## Segurança

- Todas as queries usam **prepared statements** com `bind_param()` — proteção contra SQL Injection
- Passwords armazenadas com **bcrypt** (`password_hash` / `password_verify`)
- Autenticação via **Bearer Token** (gerado no login, guardado em `auth_token`)
- CORS configurado em todos os endpoints (`Access-Control-Allow-Origin: *`)
- Uploads validados por extensão (`jpg`, `jpeg`, `png`, `gif`, `webp`)
