<?php
/**
 * ========================================
 * CONECTA-TE API - Configuração Central
 * ========================================
 * Sistema de API REST para aplicação móvel Flutter
 * Base de dados: conectate_pap
 * Versão: 1.0
 * Data: Outubro 2025
 */




require_once __DIR__ . '/vendor/autoload.php';


// ============================================
// 1. CONFIGURAÇÃO DE HEADERS (CORS)
// ============================================


header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

// Responder a requisições OPTIONS (preflight do Flutter)
if (isset($_SERVER['REQUEST_METHOD']) && $_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// ============================================
// 2. CONFIGURAÇÃO DA BASE DE DADOS
// ============================================
// As credenciais ficam em config.local.php, que o Git ignora.
// Para criar o ficheiro, copiar config.local.example.php.
$configLocal = __DIR__ . '/config.local.php';
if (!file_exists($configLocal)) {
    error_log('Falta o ficheiro config.local.php');
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Servidor por configurar",
        "timestamp" => date('Y-m-d H:i:s')
    ], JSON_UNESCAPED_UNICODE);
    exit();
}
require_once $configLocal;

// Desativar exibição de erros em produção
ini_set('display_errors', 0);
ini_set('display_startup_errors', 0);
error_reporting(E_ALL);

// Criar conexão MySQL 
try {
    $conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
    $conn->set_charset("utf8mb4");
} catch (Exception $e) {
    error_log('Erro na conexão com a base de dados: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Erro na conexão com a base de dados",
        "timestamp" => date('Y-m-d H:i:s')
    ], JSON_UNESCAPED_UNICODE);
    exit();
}

// ============================================
// 3. CONFIGURAÇÕES DE SEGURANÇA
// ============================================

// (display_errors já configurado acima)

// Timeout de execução (30 segundos)
set_time_limit(30);

// ============================================
// 4. CONSTANTES DA APLICAÇÃO
// ============================================
define('PONTOS_POR_PARTICIPACAO', 10);
define('PONTOS_POR_VOLUNTARIADO', 20);
define('MAX_UPLOAD_SIZE', 5 * 1024 * 1024); // 5MB
define('TIPOS_UTILIZADOR', ['beneficiario', 'ajudante', 'hibrido', 'admin']);

// ============================================
// 5. FUNÇÕES DE RESPOSTA JSON
// ============================================

/**
 * Enviar resposta JSON de sucesso
 * 
 * @param mixed $data Dados a retornar
 * @param string $message Mensagem de sucesso
 * @param int $status Código HTTP (padrão: 200)
 */
function sendSuccess($data = [], $message = "Sucesso", $status = 200) {
    http_response_code($status);
    echo json_encode([
        "success" => true,
        "message" => $message,
        "data" => $data,
        "timestamp" => date('Y-m-d H:i:s')
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit();
}

/**
 * Enviar resposta JSON de erro
 * 
 * @param string $message Mensagem de erro
 * @param int $status Código HTTP (padrão: 400)
 * @param mixed $details Detalhes adicionais do erro
 */
function sendError($message = "Erro desconhecido", $status = 400, $details = null) {
    http_response_code($status);
    
    $response = [
        "success" => false,
        "message" => $message,
        "timestamp" => date('Y-m-d H:i:s')
    ];
    
    if ($details !== null) {
        $response["details"] = $details;
    }
    
    echo json_encode($response, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit();
}

// ============================================
// 6. FUNÇÕES DE VALIDAÇÃO
// ============================================

/**
 * Obter dados JSON do corpo da requisição
 * 
 * @return array Dados decodificados
 */
function getJsonInput() {
    $input = file_get_contents("php://input");
    
    if (empty($input)) {
        return [];
    }
    
    $data = json_decode($input, true);
    
    if (json_last_error() !== JSON_ERROR_NONE) {
        sendError("JSON inválido: " . json_last_error_msg(), 400);
    }
    
    return $data ?? [];
}

/**
 * Validar se campos obrigatórios existem
 * 
 * @param array $data Dados a validar
 * @param array $requiredFields Campos obrigatórios
 * @return bool
 */
function validateRequired($data, $requiredFields) {
    $missing = [];

    foreach ($requiredFields as $field) {
        // Verificar se o campo existe
        if (!isset($data[$field])) {
            $missing[] = $field;
            continue;
        }

        // Para valores numéricos (int/float), verificar se é 0 ou maior
        if (is_numeric($data[$field])) {
            continue; // Número válido, não está em falta
        }

        // Para strings, verificar se não está vazia
        if (is_string($data[$field]) && trim($data[$field]) === '') {
            $missing[] = $field;
        }
    }

    if (!empty($missing)) {
        sendError("Campos obrigatórios em falta: " . implode(', ', $missing), 400);
    }

    return true;
}

/**
 * Validar formato de email
 * 
 * @param string $email Email a validar
 * @return bool
 */
function validateEmail($email) {
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        sendError("Email inválido", 400);
    }
    return true;
}

/**
 * Validar tipo de utilizador
 * 
 * @param string $tipo Tipo a validar
 * @return bool
 */
function validateTipoUtilizador($tipo) {
    if (!in_array($tipo, TIPOS_UTILIZADOR)) {
        sendError("Tipo de utilizador inválido. Use: " . implode(', ', TIPOS_UTILIZADOR), 400);
    }
    return true;
}

/**
 * Validar força da senha
 * 
 * @param string $senha Senha a validar
 * @param int $minLength Comprimento mínimo (padrão: 6)
 * @return bool
 */
function validatePassword($senha, $minLength = 6) {
    if (strlen($senha) < $minLength) {
        sendError("A senha deve ter pelo menos {$minLength} caracteres", 400);
    }
    return true;
}

// ============================================
// 7. FUNÇÕES DE SEGURANÇA
// ============================================

/**
 * Criar hash seguro de password
 * 
 * @param string $password Password em texto simples
 * @return string Hash da password
 */
function hashPassword($password) {
    return password_hash($password, PASSWORD_BCRYPT, ['cost' => 12]);
}

/**
 * Verificar password contra hash
 * 
 * @param string $password Password em texto simples
 * @param string $hash Hash armazenado
 * @return bool
 */
function verifyPassword($password, $hash) {
    return password_verify($password, $hash);
}

/**
 * Sanitizar string (remover tags HTML e caracteres especiais)
 * 
 * @param string $string String a sanitizar
 * @return string String sanitizada
 */
function sanitize($string) {
    return htmlspecialchars(strip_tags(trim($string)), ENT_QUOTES, 'UTF-8');
}

/**
 * Sanitizar array de dados
 * 
 * @param array $data Array a sanitizar
 * @return array Array sanitizado
 */
function sanitizeArray($data) {
    $sanitized = [];
    foreach ($data as $key => $value) {
        if (is_array($value)) {
            $sanitized[$key] = sanitizeArray($value);
        } else {
            $sanitized[$key] = sanitize($value);
        }
    }
    return $sanitized;
}

// ============================================
// 8. FUNÇÕES DE BASE DE DADOS
// ============================================

/**
 * Verificar se utilizador existe por email
 * 
 * @param mysqli $conn Conexão com a BD
 * @param string $email Email a verificar
 * @return bool
 */
function userExists($conn, $email) {
    $stmt = $conn->prepare("SELECT id FROM utilizadores WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();
    $exists = $result->num_rows > 0;
    $stmt->close();
    return $exists;
}

/**
 * Verificar se evento existe
 * 
 * @param mysqli $conn Conexão com a BD
 * @param int $idEvento ID do evento
 * @return bool
 */
function eventoExists($conn, $idEvento) {
    $stmt = $conn->prepare("SELECT id FROM eventos WHERE id = ?");
    $stmt->bind_param("i", $idEvento);
    $stmt->execute();
    $result = $stmt->get_result();
    $exists = $result->num_rows > 0;
    $stmt->close();
    return $exists;
}

/**
 * Buscar utilizador por ID
 * 
 * @param mysqli $conn Conexão com a BD
 * @param int $userId ID do utilizador
 * @return array|null Dados do utilizador ou null
 */
function getUserById($conn, $userId) {
    $stmt = $conn->prepare("SELECT id, nome, email, tipo, pontos FROM utilizadores WHERE id = ?");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows === 0) {
        $stmt->close();
        return null;
    }
    
    $user = $result->fetch_assoc();
    $stmt->close();
    return $user;
}

// ============================================
// 9. FUNÇÕES DE MÉTODOS HTTP
// ============================================

/**
 * Obter método HTTP da requisição
 * 
 * @return string Método HTTP (GET, POST, PUT, DELETE, etc.)
 */
function getRequestMethod() {
    return $_SERVER['REQUEST_METHOD'];
}

/**
 * Verificar se é método POST
 */
function requirePost() {
    if (getRequestMethod() !== 'POST') {
        sendError("Método não permitido. Use POST.", 405);
    }
}

/**
 * Verificar se é método GET
 */
function requireGet() {
    if (getRequestMethod() !== 'GET') {
        sendError("Método não permitido. Use GET.", 405);
    }
}

/**
 * Verificar se é método PUT
 */
function requirePut() {
    if (getRequestMethod() !== 'PUT') {
        sendError("Método não permitido. Use PUT.", 405);
    }
}

/**
 * Verificar se é método DELETE
 */
function requireDelete() {
    if (getRequestMethod() !== 'DELETE') {
        sendError("Método não permitido. Use DELETE.", 405);
    }
}

// ============================================
// 10. FUNÇÕES DE LOGGING (OPCIONAL)
// ============================================

/**
 * Acrescentar uma linha a um registo em logs/.
 *
 * O ficheiro termina em .php e a primeira linha manda o PHP parar.
 * Assim, quem abrir o endereço no browser vê uma página vazia.
 */
function writeLog($nome, $linha) {
    $logDir = __DIR__ . '/logs';
    $logFile = $logDir . '/' . $nome . '.log.php';

    if (!file_exists($logDir)) {
        @mkdir($logDir, 0755, true);
    }

    if (!file_exists($logFile)) {
        @file_put_contents($logFile, "<?php exit; __halt_compiler(); ?>\n", LOCK_EX);
    }

    @file_put_contents($logFile, $linha, FILE_APPEND | LOCK_EX);
}

/**
 * Registar erro em ficheiro de log
 * 
 * @param string $message Mensagem de erro
 * @param array $context Contexto adicional
 */
function logError($message, $context = []) {
    $timestamp = date('Y-m-d H:i:s');
    $contextStr = !empty($context) ? json_encode($context, JSON_UNESCAPED_UNICODE) : '';
    $logMessage = "[{$timestamp}] {$message} {$contextStr}\n";
    
    writeLog('api_errors', $logMessage);
}

/**
 * Registar atividade em ficheiro de log
 * 
 * @param string $action Ação realizada
 * @param array $data Dados da ação
 */

function logActivity($action, $data = []) {
    $timestamp = date('Y-m-d H:i:s');
    $dataStr = json_encode($data, JSON_UNESCAPED_UNICODE);
    $logMessage = "[{$timestamp}] {$action}: {$dataStr}\n";
    
    writeLog('activity', $logMessage);
}

// ============================================
// 11. FUNÇÕES AUXILIARES
// ============================================

/**
 * Formatar data para padrão brasileiro
 * 
 * @param string $date Data no formato Y-m-d
 * @return string Data no formato d/m/Y
 */
function formatDate($date) {
    if (empty($date)) return '';
    $timestamp = strtotime($date);
    return date('d/m/Y', $timestamp);
}

/**
 * Formatar data e hora
 * 
 * @param string $datetime Data e hora no formato Y-m-d H:i:s
 * @return string Data e hora no formato d/m/Y H:i
 */
function formatDateTime($datetime) {
    if (empty($datetime)) return '';
    $timestamp = strtotime($datetime);
    return date('d/m/Y H:i', $timestamp);
}

/**
 * Verificar se data já passou
 * 
 * @param string $date Data no formato Y-m-d
 * @return bool
 */
function isPastDate($date) {
    return strtotime($date) < time();
}

// ============================================
// 12. AUTENTICAÇÃO POR TOKEN
// ============================================

function generateAuthToken() {
    return bin2hex(random_bytes(32));
}

function saveAuthToken($conn, $userId, $token) {
    $expiry = date('Y-m-d H:i:s', strtotime('+30 days'));
    $stmt = $conn->prepare("UPDATE utilizadores SET auth_token = ?, token_expiry = ? WHERE id = ?");
    $stmt->bind_param("ssi", $token, $expiry, $userId);
    $stmt->execute();
    $stmt->close();
}

function requireAuth($conn) {
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? '';

    if (empty($authHeader) || strpos($authHeader, 'Bearer ') !== 0) {
        sendError("Token de autenticação não fornecido", 401);
    }

    $token = substr($authHeader, 7);

    $stmt = $conn->prepare("SELECT id, nome, email, tipo, pontos FROM utilizadores WHERE auth_token = ? AND token_expiry > NOW() AND (conta_eliminada = 0 OR conta_eliminada IS NULL)");
    $stmt->bind_param("s", $token);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows === 0) {
        $stmt->close();
        sendError("Token inválido ou expirado", 401);
    }

    $user = $result->fetch_assoc();
    $stmt->close();
    return $user;
}

// ============================================
// 13. AUTENTICAÇÃO POR TOKEN — INSTITUIÇÕES
// ============================================

function saveInstituicaoAuthToken($conn, $instituicaoId, $token) {
    $expiry = date('Y-m-d H:i:s', strtotime('+30 days'));
    $stmt = $conn->prepare("UPDATE instituicoes SET auth_token = ?, token_expiry = ? WHERE id = ?");
    $stmt->bind_param("ssi", $token, $expiry, $instituicaoId);
    $stmt->execute();
    $stmt->close();
}

function requireInstituicaoAuth($conn) {
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? '';

    if (empty($authHeader) || strpos($authHeader, 'Bearer ') !== 0) {
        sendError("Token de autenticação não fornecido", 401);
    }

    $token = substr($authHeader, 7);

    $stmt = $conn->prepare("SELECT id, nome, email FROM instituicoes WHERE auth_token = ? AND token_expiry > NOW() AND ativo = 1");
    $stmt->bind_param("s", $token);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows === 0) {
        $stmt->close();
        sendError("Token inválido ou expirado", 401);
    }

    $inst = $result->fetch_assoc();
    $stmt->close();
    return $inst;
}

/**
 * Aceita o token de um utilizador ou de uma instituição.
 * Usado nos endpoints partilhados pelos dois (ex.: upload de imagens).
 */
function requireUserOrInstituicaoAuth($conn) {
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? '';

    if (strpos($authHeader, 'Bearer ') === 0) {
        $token = substr($authHeader, 7);
        $stmt = $conn->prepare("SELECT id FROM instituicoes WHERE auth_token = ? AND token_expiry > NOW() AND ativo = 1");
        $stmt->bind_param("s", $token);
        $stmt->execute();
        $instituicao = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if ($instituicao) {
            return ['tipo' => 'instituicao', 'id' => (int)$instituicao['id']];
        }
    }

    $user = requireAuth($conn);
    return ['tipo' => 'utilizador', 'id' => (int)$user['id']];
}

// ============================================
// 14. FUNÇÕES AUXILIARES
// ============================================

function tabelaExiste($conn, $tabela) {
    $result = $conn->query("SHOW TABLES LIKE '$tabela'");
    return $result && $result->num_rows > 0;
}

// ============================================
// FIM DA CONFIGURAÇÃO
// ============================================

?>