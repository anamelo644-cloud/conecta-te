<?php
/**
 * ========================================
 * CONECTA-TE API - Actualizar Perfil (Instituição)
 * ========================================
 * Endpoint: instituicoes_update_perfil.php
 * Método: POST
 * Descrição: Actualiza os dados do perfil da instituição
 *            autenticada via token Bearer.
 */
require_once 'api_config.php';

requirePost();

// Autenticação por token
$authInst = requireInstituicaoAuth($conn);

$data = getJsonInput();

// ID da instituição vem do token (seguro)
$instituicao_id = (int)$authInst['id'];

// Preparar campos para atualização
$camposAtualizar = [];
$valoresAtualizar = [];
$types = "";

$camposPermitidos = [
    'nome' => 's',
    'telefone' => 's',
    'descricao' => 's',
    'morada' => 's',
    'website' => 's',
    'nif' => 's',
    'nome_responsavel' => 's',
    'email_responsavel' => 's',
    'telefone_responsavel' => 's',
    'logo' => 's',
];

foreach ($camposPermitidos as $campo => $tipo) {
    if (isset($data[$campo])) {
        $valor = sanitize($data[$campo]);
        if ($valor === '' || strtolower($valor) === 'null') {
            $valor = null;
        }
        $camposAtualizar[] = "$campo = ?";
        $valoresAtualizar[] = $valor;
        $types .= $tipo;
    }
}

// Areas de atuacao (campo especial - JSON array)
if (isset($data['areas_atuacao'])) {
    $areas = $data['areas_atuacao'];
    if (is_array($areas)) {
        $areasJson = json_encode($areas);
    } else {
        $areasJson = $areas;
    }
    $camposAtualizar[] = "areas_atuacao = ?";
    $valoresAtualizar[] = $areasJson;
    $types .= "s";
}

if (empty($camposAtualizar)) {
    sendError('Nenhum campo fornecido para atualização', 400);
}

// Executar atualização
$sql = "UPDATE instituicoes SET " . implode(", ", $camposAtualizar) . " WHERE id = ?";
$valoresAtualizar[] = $instituicao_id;
$types .= "i";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    sendError('Erro ao preparar atualização', 500);
}

$stmt->bind_param($types, ...$valoresAtualizar);

if (!$stmt->execute()) {
    $stmt->close();
    sendError('Erro ao atualizar perfil', 500);
}

$stmt->close();

// Buscar dados atualizados
$stmt = $conn->prepare("SELECT * FROM instituicoes WHERE id = ?");
$stmt->bind_param("i", $instituicao_id);
$stmt->execute();
$result = $stmt->get_result();
$dadosAtualizados = $result->fetch_assoc();
$stmt->close();

logActivity("INSTITUTION_PROFILE_UPDATED", [
    'instituicao_id' => $instituicao_id,
    'campos_alterados' => array_map(function($campo) {
        return explode(" = ", $campo)[0];
    }, $camposAtualizar)
]);

$responseData = [
    'id' => (int)$dadosAtualizados['id'],
    'nome' => $dadosAtualizados['nome'],
    'email' => $dadosAtualizados['email'],
    'telefone' => $dadosAtualizados['telefone'],
    'descricao' => $dadosAtualizados['descricao'],
    'tipo_instituicao' => $dadosAtualizados['tipo_instituicao'],
    'areas_atuacao' => $dadosAtualizados['areas_atuacao'],
    'nome_responsavel' => $dadosAtualizados['nome_responsavel'],
    'email_responsavel' => $dadosAtualizados['email_responsavel'],
    'telefone_responsavel' => $dadosAtualizados['telefone_responsavel'],
    'nif' => $dadosAtualizados['nif'],
    'morada' => $dadosAtualizados['morada'],
    'website' => $dadosAtualizados['website'],
    'logo' => $dadosAtualizados['logo'],
    'ativo' => (int)$dadosAtualizados['ativo'],
    'motivo_rejeicao' => $dadosAtualizados['motivo_rejeicao'],
    'criado_em' => $dadosAtualizados['criado_em'],
];

sendSuccess($responseData, 'Perfil atualizado com sucesso!', 200);
?>
