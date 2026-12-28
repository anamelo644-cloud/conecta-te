<?php
/**
 * CONECTA-TE API - Notificar Instituição sobre Nova Participação
 * Enviado quando um utilizador submete uma participação num conteúdo da instituição.
 * Envia uma notificação FCM ao tópico da instituição (inst_<id>).
 */

require_once 'api_config.php';
require_once 'notification_helper.php';

requirePost();
requireAuth($conn);

$body = json_decode(file_get_contents('php://input'), true);

$idInstituicao   = isset($body['id_instituicao'])  ? (int)$body['id_instituicao']  : 0;
$tipoConteudo    = isset($body['tipo_conteudo'])    ? trim($body['tipo_conteudo'])   : '';
$nomeConteudo    = isset($body['nome_conteudo'])    ? trim($body['nome_conteudo'])   : '';
$nomeUtilizador  = isset($body['nome_utilizador'])  ? trim($body['nome_utilizador']) : '';

if ($idInstituicao <= 0 || empty($tipoConteudo) || empty($nomeConteudo) || empty($nomeUtilizador)) {
    sendError('Parâmetros em falta', 400);
}

// Verificar que a instituição existe e está ativa
$stmt = $conn->prepare("SELECT id FROM instituicoes WHERE id = ? AND ativo = 1");
$stmt->bind_param("i", $idInstituicao);
$stmt->execute();
if ($stmt->get_result()->num_rows === 0) {
    $stmt->close();
    sendError('Instituição não encontrada', 404);
}
$stmt->close();

$tipoLabel = match($tipoConteudo) {
    'voluntariado' => 'voluntariado',
    'projeto'      => 'projeto social',
    'evento'       => 'evento',
    'donativo'     => 'donativo',
    default        => $tipoConteudo,
};

$title = 'Nova participação recebida';
$bodyMsg = "$nomeUtilizador submeteu uma participação no seu $tipoLabel \"$nomeConteudo\".";

$topic = "inst_$idInstituicao";
$sent = sendNotificationToTopic($topic, $title, $bodyMsg, [
    'tipo'          => 'nova_participacao',
    'id_instituicao' => (string)$idInstituicao,
    'tipo_conteudo' => $tipoConteudo,
]);

logActivity("INSTITUTION_PARTICIPATION_NOTIFIED", [
    'institution_id'  => $idInstituicao,
    'tipo_conteudo'   => $tipoConteudo,
    'nome_conteudo'   => $nomeConteudo,
    'nome_utilizador' => $nomeUtilizador,
    'fcm_sent'        => $sent,
]);

sendSuccess(null, 'Notificação enviada com sucesso.', 200);
