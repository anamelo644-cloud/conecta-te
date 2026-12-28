<?php
/**
 * ========================================
 * UPLOAD DE FOTO - WORKAROUND
 * ========================================
 * Esta versão usa uma abordagem diferente que
 * contorna problemas de permissões no Windows
 */

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once 'api_config.php';
require_once __DIR__ . '/base_url.php';

requirePost();

// ============================================
// VALIDAÇÃO DE ENTRADA
// ============================================

// Verificar autenticação: cada pessoa só altera a própria foto
$authUser = requireAuth($conn);
$id_utilizador = (int)$authUser['id'];

// Verificar se utilizador existe
$user = getUserById($conn, $id_utilizador);
if (!$user) {
    sendError("Utilizador não encontrado", 404);
}

// Verificar se ficheiro foi enviado
if (!isset($_FILES['foto']) || $_FILES['foto']['error'] === UPLOAD_ERR_NO_FILE) {
    sendError("Nenhuma foto foi enviada", 400);
}

$foto = $_FILES['foto'];

// Verificar erros de upload
if ($foto['error'] !== UPLOAD_ERR_OK) {
    $errorMessages = [
        UPLOAD_ERR_INI_SIZE => 'Ficheiro excede o tamanho máximo permitido pelo servidor',
        UPLOAD_ERR_FORM_SIZE => 'Ficheiro excede o tamanho máximo permitido',
        UPLOAD_ERR_PARTIAL => 'Upload foi interrompido',
        UPLOAD_ERR_NO_TMP_DIR => 'Pasta temporária não encontrada',
        UPLOAD_ERR_CANT_WRITE => 'Erro ao escrever ficheiro no disco',
        UPLOAD_ERR_EXTENSION => 'Upload bloqueado por extensão'
    ];

    $errorMsg = $errorMessages[$foto['error']] ?? 'Erro desconhecido no upload';
    sendError($errorMsg, 400);
}

// ============================================
// VALIDAÇÃO DO FICHEIRO
// ============================================

// Validar tamanho (5MB)
$maxSize = 5 * 1024 * 1024;
if ($foto['size'] > $maxSize) {
    sendError("Ficheiro muito grande. Máximo: 5MB", 400);
}

// Validar tipo MIME
$allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif'];
$finfo = finfo_open(FILEINFO_MIME_TYPE);
$mimeType = finfo_file($finfo, $foto['tmp_name']);
finfo_close($finfo);

if (!in_array($mimeType, $allowedTypes)) {
    sendError("Tipo de ficheiro inválido. Use: JPEG, PNG ou GIF", 400);
}

// Validar extensão
$extension = strtolower(pathinfo($foto['name'], PATHINFO_EXTENSION));
$allowedExtensions = ['jpg', 'jpeg', 'png', 'gif'];

if (!in_array($extension, $allowedExtensions)) {
    sendError("Extensão inválida. Use: .jpg, .png ou .gif", 400);
}

// ============================================
// PREPARAR DESTINO
// ============================================

// **ABORDAGEM 1: Tentar pasta uploads normal**
$uploadDir = __DIR__ . '/uploads/fotos_perfil';
$useAlternative = false;

// Se a pasta não existe OU não tem permissões, usar alternativa
if (!file_exists($uploadDir)) {
    @mkdir($uploadDir, 0777, true);
}

// Testar se consegue escrever
$testFile = $uploadDir . '/test_' . time() . '.txt';
if (@file_put_contents($testFile, 'test') === false) {
    // NÃO consegue escrever - usar pasta alternativa
    $useAlternative = true;
    @unlink($testFile);
} else {
    @unlink($testFile);
}

// **ABORDAGEM 2: Pasta alternativa no TEMP do Windows**
if ($useAlternative) {
    $uploadDir = sys_get_temp_dir() . '/conectate_uploads';
    if (!file_exists($uploadDir)) {
        @mkdir($uploadDir, 0777, true);
    }
}

// Gerar nome único
$nomeArquivo = 'perfil_' . $id_utilizador . '_' . time() . '.' . $extension;
$caminhoCompleto = $uploadDir . '/' . $nomeArquivo;

// ============================================
// FAZER UPLOAD
// ============================================

try {
    // Tentar move_uploaded_file primeiro
    if (!@move_uploaded_file($foto['tmp_name'], $caminhoCompleto)) {
        // Se falhar, tentar copy
        if (!@copy($foto['tmp_name'], $caminhoCompleto)) {
            // Se ainda falhar, tentar file_get_contents + file_put_contents
            $conteudo = file_get_contents($foto['tmp_name']);
            if (file_put_contents($caminhoCompleto, $conteudo) === false) {
                throw new Exception("Não foi possível guardar o ficheiro");
            }
        }
    }

    // Verificar se ficheiro foi realmente criado
    if (!file_exists($caminhoCompleto)) {
        throw new Exception("Ficheiro não foi criado no servidor");
    }

} catch (Exception $e) {
    logError("Erro no upload", [
        'user_id' => $id_utilizador,
        'error' => $e->getMessage(),
        'upload_dir' => $uploadDir
    ]);

    sendError("Erro ao fazer upload: " . $e->getMessage(), 500);
}

// ============================================
// ATUALIZAR BASE DE DADOS
// ============================================

// Caminho relativo para guardar na BD
$caminhoRelativo = $useAlternative
    ? 'temp_uploads/' . $nomeArquivo
    : 'uploads/fotos_perfil/' . $nomeArquivo;

$sqlUpdate = "UPDATE utilizadores SET foto_perfil = ? WHERE id = ?";
$stmtUpdate = $conn->prepare($sqlUpdate);

if (!$stmtUpdate) {
    @unlink($caminhoCompleto);
    sendError("Erro ao preparar atualização da BD", 500);
}

$stmtUpdate->bind_param("si", $caminhoRelativo, $id_utilizador);

if (!$stmtUpdate->execute()) {
    $stmtUpdate->close();
    @unlink($caminhoCompleto);
    sendError("Erro ao atualizar foto na BD", 500);
}

$stmtUpdate->close();

// ============================================
// REMOVER FOTO ANTIGA
// ============================================

if (!empty($user['foto_perfil']) && $user['foto_perfil'] !== $caminhoRelativo) {
    $fotoAntiga = __DIR__ . '/' . $user['foto_perfil'];
    if (file_exists($fotoAntiga)) {
        @unlink($fotoAntiga);
    }
}

// ============================================
// LOG E RESPOSTA
// ============================================

// Construir URL completa da foto
$fotoUrl = $baseApiUrl . '/' . $caminhoRelativo;

logActivity("Upload de foto de perfil", [
    'user_id' => $id_utilizador,
    'filename' => $nomeArquivo,
    'size' => $foto['size'],
    'type' => $mimeType,
    'alternative_dir' => $useAlternative,
    'foto_url' => $fotoUrl
]);

$response = [
    'id_utilizador' => $id_utilizador,
    'foto_perfil' => $caminhoRelativo,
    'foto_url' => $fotoUrl, // URL completa para o Flutter
    'tamanho' => $foto['size'],
    'tipo' => $mimeType
];

if ($useAlternative) {
    $response['aviso'] = 'Foto guardada em pasta temporária. Configure permissões em uploads/fotos_perfil/';
}

sendSuccess($response, "Foto de perfil atualizada com sucesso", 200);
?>
