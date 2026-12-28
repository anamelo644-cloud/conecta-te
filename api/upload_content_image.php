<?php
/**
 * ========================================
 * UPLOAD DE IMAGEM DE CONTEÚDO
 * ========================================
 * Endpoint genérico para upload de imagens de conteúdos
 * (eventos, voluntariados, projetos, donativos)
 * Requer o token de um utilizador ou de uma instituição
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

// Só utilizadores ou instituições com sessão iniciada
requireUserOrInstituicaoAuth($conn);

// ============================================
// VALIDAÇÃO DE ENTRADA
// ============================================

// Verificar se ficheiro foi enviado
if (!isset($_FILES['foto']) || $_FILES['foto']['error'] === UPLOAD_ERR_NO_FILE) {
    sendError("Nenhuma imagem foi enviada", 400);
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

$uploadDir = __DIR__ . '/uploads/conteudos';
$useAlternative = false;

if (!file_exists($uploadDir)) {
    @mkdir($uploadDir, 0777, true);
}

// Testar se consegue escrever
$testFile = $uploadDir . '/test_' . time() . '.txt';
if (@file_put_contents($testFile, 'test') === false) {
    $useAlternative = true;
    @unlink($testFile);
} else {
    @unlink($testFile);
}

if ($useAlternative) {
    $uploadDir = sys_get_temp_dir() . '/conectate_uploads';
    if (!file_exists($uploadDir)) {
        @mkdir($uploadDir, 0777, true);
    }
}

// Gerar nome único
$nomeArquivo = 'conteudo_' . time() . '_' . bin2hex(random_bytes(4)) . '.' . $extension;
$caminhoCompleto = $uploadDir . '/' . $nomeArquivo;

// ============================================
// FAZER UPLOAD
// ============================================

try {
    if (!@move_uploaded_file($foto['tmp_name'], $caminhoCompleto)) {
        if (!@copy($foto['tmp_name'], $caminhoCompleto)) {
            $conteudo = file_get_contents($foto['tmp_name']);
            if (file_put_contents($caminhoCompleto, $conteudo) === false) {
                throw new Exception("Não foi possível guardar o ficheiro");
            }
        }
    }

    if (!file_exists($caminhoCompleto)) {
        throw new Exception("Ficheiro não foi criado no servidor");
    }

} catch (Exception $e) {
    sendError("Erro ao fazer upload: " . $e->getMessage(), 500);
}

// ============================================
// RESPOSTA
// ============================================

$caminhoRelativo = $useAlternative
    ? 'temp_uploads/' . $nomeArquivo
    : 'uploads/conteudos/' . $nomeArquivo;

$fotoUrl = $baseApiUrl . '/' . $caminhoRelativo;

$response = [
    'foto_url' => $fotoUrl,
    'caminho' => $caminhoRelativo,
    'tamanho' => $foto['size'],
    'tipo' => $mimeType
];

sendSuccess($response, "Imagem enviada com sucesso", 200);
?>
