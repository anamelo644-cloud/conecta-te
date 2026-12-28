<?php
/**
 * ========================================
 * CONECTA-TE API - Importar Eventos OpenData Porto
 * ========================================
 * Endpoint: importar_opendata_porto.php
 * Método: POST
 * Fonte: https://opendata.porto.digital/
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once 'admin_config.php';

if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido", 405);
}

$admin = validarAdmin($conn);

// ============================================
// OBTER EVENTOS DO OPENDATA PORTO
// ============================================

function obterEventosOpenDataPorto() {
    // URLs possíveis da API OpenData Porto
    $urls = [
        'https://opendata.porto.digital/api/3/action/datastore_search?resource_id=agenda-cultural',
        'https://opendata.porto.digital/dataset/agenda-cultural-do-porto.json',
        'https://dados.cm-porto.pt/api/3/action/datastore_search?resource_id=agenda-cultural',
    ];
    
    foreach ($urls as $url) {
        $ch = curl_init();
        curl_setopt_array($ch, [
            CURLOPT_URL => $url,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_FOLLOWLOCATION => true,
            CURLOPT_TIMEOUT => 15,
            CURLOPT_SSL_VERIFYPEER => false,
            CURLOPT_HTTPHEADER => [
                'Accept: application/json',
                'User-Agent: ConectaTe-App/1.0',
            ],
        ]);
        
        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        
        if ($httpCode === 200 && $response) {
            $data = json_decode($response, true);
            
            if (json_last_error() === JSON_ERROR_NONE && !empty($data)) {
                $eventos = processarEventosOpenData($data);
                if (!empty($eventos)) {
                    return $eventos;
                }
            }
        }
    }
    
    return [];
}

/**
 * Processar eventos do OpenData Porto
 */
function processarEventosOpenData($data) {
    $eventos = [];
    
    // Tentar diferentes estruturas possíveis
    $records = $data['result']['records'] ?? $data['records'] ?? $data['data'] ?? $data;
    
    if (!is_array($records)) {
        return [];
    }
    
    foreach ($records as $record) {
        if (!is_array($record)) continue;
        
        // Extrair informações (ajustar campos conforme API real)
        $titulo = $record['titulo'] ?? $record['designacao'] ?? $record['nome'] ?? $record['name'] ?? 'Evento sem título';
        $descricao = $record['descricao'] ?? $record['resumo'] ?? $record['description'] ?? '';
        $local = $record['local'] ?? $record['localizacao'] ?? $record['venue'] ?? 'Porto';
        $tipo = $record['tipo'] ?? $record['categoria'] ?? $record['category'] ?? 'cultura';
        
        // Processar data
        $dataEvento = $record['data'] ?? $record['data_inicio'] ?? $record['date'] ?? date('Y-m-d');
        $dataEvento = converterData($dataEvento);
        
        // Processar hora
        $hora = $record['hora'] ?? $record['hora_inicio'] ?? $record['time'] ?? '00:00';
        $hora = converterHora($hora);
        
        // URL (se existir)
        $url = $record['url'] ?? $record['link'] ?? '';
        
        // Apenas eventos futuros
        if (strtotime($dataEvento) >= strtotime(date('Y-m-d'))) {
            $eventos[] = [
                'titulo' => limparTexto($titulo),
                'descricao' => limparTexto($descricao),
                'hora' => $hora,
                'data' => $dataEvento,
                'local' => limparTexto($local),
                'tipo' => normalizarTipo($tipo),
                'url' => $url
            ];
        }
    }
    
    return $eventos;
}

/**
 * Converter data para formato MySQL (Y-m-d)
 */
function converterData($data) {
    // Já está no formato correto
    if (preg_match('/^\d{4}-\d{2}-\d{2}$/', $data)) {
        return $data;
    }
    
    // Formato d/m/Y ou d-m-Y
    if (preg_match('/^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})$/', $data, $matches)) {
        return sprintf('%04d-%02d-%02d', $matches[3], $matches[2], $matches[1]);
    }
    
    // Tentar converter com strtotime
    $timestamp = strtotime($data);
    if ($timestamp !== false) {
        return date('Y-m-d', $timestamp);
    }
    
    // Fallback: hoje
    return date('Y-m-d');
}

/**
 * Converter hora para formato MySQL (HH:MM)
 */
function converterHora($hora) {
    // Já está no formato correto
    if (preg_match('/^\d{2}:\d{2}(:\d{2})?$/', $hora)) {
        return substr($hora, 0, 5); // Apenas HH:MM
    }
    
    // Formato "14h30" ou "14h"
    if (preg_match('/^(\d{1,2})h(\d{0,2})/', $hora, $matches)) {
        $h = str_pad($matches[1], 2, '0', STR_PAD_LEFT);
        $m = isset($matches[2]) && $matches[2] !== '' ? str_pad($matches[2], 2, '0', STR_PAD_LEFT) : '00';
        return "$h:$m";
    }
    
    // Tentar converter com strtotime
    $timestamp = strtotime($hora);
    if ($timestamp !== false) {
        return date('H:i', $timestamp);
    }
    
    // Fallback
    return '00:00';
}

/**
 * Normalizar tipo de evento
 */
function normalizarTipo($tipo) {
    $tipo = strtolower(limparTexto($tipo));
    
    $mapeamento = [
        'musica' => 'musica',
        'música' => 'musica',
        'concerto' => 'musica',
        'teatro' => 'teatro',
        'danca' => 'danca',
        'dança' => 'danca',
        'exposicao' => 'cultura',
        'exposição' => 'cultura',
        'cinema' => 'cinema',
        'workshop' => 'workshop',
        'formacao' => 'workshop',
        'formação' => 'workshop',
        'desporto' => 'desporto',
        'gastronomia' => 'gastronomia',
        'festival' => 'festival',
        'feira' => 'festival',
    ];
    
    foreach ($mapeamento as $chave => $valor) {
        if (strpos($tipo, $chave) !== false) {
            return $valor;
        }
    }
    
    return 'cultura';
}

/**
 * Limpar texto
 */
function limparTexto($texto) {
    $texto = trim($texto);
    $texto = strip_tags($texto);
    $texto = html_entity_decode($texto, ENT_QUOTES | ENT_HTML5, 'UTF-8');
    return $texto;
}

// ============================================
// IMPORTAR EVENTOS
// ============================================

try {
    // Obter eventos do OpenData Porto
    $eventosOpenData = obterEventosOpenDataPorto();
    
    if (empty($eventosOpenData)) {
        sendError("Nenhum evento disponível no OpenData Porto no momento", 404);
    }
    
    $conn->begin_transaction();
    
    $eventosImportados = 0;
    $eventosDuplicados = 0;
    $eventosErro = 0;
    
    foreach ($eventosOpenData as $evento) {
        $nome = sanitize($evento['titulo']);
        $descricao = sanitize($evento['descricao']);
        $data = $evento['data'];
        $hora = $evento['hora'];
        $localizacao = sanitize($evento['local']);
        $tipo = sanitize($evento['tipo']);
        
        // Verificar se evento já existe
        $sqlCheck = "SELECT id FROM eventos WHERE nome = ? AND data = ? AND localizacao = ?";
        $stmtCheck = $conn->prepare($sqlCheck);
        $stmtCheck->bind_param("sss", $nome, $data, $localizacao);
        $stmtCheck->execute();
        $resultCheck = $stmtCheck->get_result();
        
        if ($resultCheck->num_rows > 0) {
            $eventosDuplicados++;
            $stmtCheck->close();
            continue;
        }
        $stmtCheck->close();
        
        // Inserir evento
        $sqlInsert = "INSERT INTO eventos (nome, descricao, data, hora, localizacao, tipo, data_criacao) 
                      VALUES (?, ?, ?, ?, ?, ?, NOW())";
        
        $stmtInsert = $conn->prepare($sqlInsert);
        
        if (!$stmtInsert) {
            $eventosErro++;
            continue;
        }
        
        $stmtInsert->bind_param("ssssss", $nome, $descricao, $data, $hora, $localizacao, $tipo);
        
        if ($stmtInsert->execute()) {
            $eventosImportados++;
        } else {
            $eventosErro++;
        }
        
        $stmtInsert->close();
    }
    
    $conn->commit();
    
    logActivity("Eventos importados do OpenData Porto", [
        'fonte' => 'opendata_porto',
        'total_eventos' => count($eventosOpenData),
        'importados' => $eventosImportados,
        'duplicados' => $eventosDuplicados,
        'erros' => $eventosErro
    ]);
    
    sendSuccess(
        [
            'fonte' => 'opendata_porto',
            'total_eventos' => count($eventosOpenData),
            'importados' => $eventosImportados,
            'duplicados' => $eventosDuplicados,
            'erros' => $eventosErro
        ],
        "Eventos do OpenData Porto importados com sucesso",
        200
    );
    
} catch (Exception $e) {
    if ($conn->in_transaction) {
        $conn->rollback();
    }
    logError("Erro ao importar eventos do OpenData Porto", ['error' => $e->getMessage()]);
    sendError("Erro ao importar eventos: " . $e->getMessage(), 500);
}

?>