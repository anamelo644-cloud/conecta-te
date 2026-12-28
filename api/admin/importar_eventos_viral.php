<?php
/**
 * ========================================
 * CONECTA-TE API - Importar Eventos do Viral Agenda
 * ========================================
 * Endpoint: importar_eventos_viral.php
 * Método: POST
 * Descrição: Importa eventos do scraper para a base de dados
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once 'admin_config.php';

if (getRequestMethod() !== 'POST') {
    sendError("Método não permitido", 405);
}

$admin = validarAdmin($conn);

// ============================================
// OBTER EVENTOS DO VIRAL AGENDA
// ============================================

function obterEventosViralAgenda() {
    $hoje = date('Y-m-d');
    $urls = [
        "https://www.viralagenda.com/api/events?city=porto&date={$hoje}",
        "https://www.viralagenda.com/pt/events.json?city=porto",
        "https://www.viralagenda.com/api/v1/events?location=porto",
    ];
    
    foreach ($urls as $url) {
        $ch = curl_init();
        curl_setopt_array($ch, [
            CURLOPT_URL => $url,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_FOLLOWLOCATION => true,
            CURLOPT_TIMEOUT => 10,
            CURLOPT_SSL_VERIFYPEER => false,
            CURLOPT_HTTPHEADER => [
                'Accept: application/json',
                'User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
            ],
        ]);
        
        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        
        if ($httpCode === 200 && $response) {
            $data = json_decode($response, true);
            
            if (json_last_error() === JSON_ERROR_NONE && !empty($data)) {
                return processarEventosJSON($data);
            }
        }
    }
    
    return [];
}

function processarEventosJSON($data) {
    $eventos = [];
    
    $eventsList = $data['events'] ?? $data['data'] ?? $data;
    
    if (!is_array($eventsList)) {
        return [];
    }
    
    foreach ($eventsList as $event) {
        if (!is_array($event)) continue;
        
        $eventos[] = [
            'titulo' => $event['title'] ?? $event['name'] ?? 'Evento sem título',
            'descricao' => $event['description'] ?? $event['descricao'] ?? '',
            'hora' => $event['time'] ?? $event['hora'] ?? '00:00',
            'data' => $event['date'] ?? date('Y-m-d'),
            'local' => $event['venue']['name'] ?? $event['local'] ?? 'Local Desconhecido',
            'tipo' => isset($event['categories'][0]) ? $event['categories'][0] : 'geral',
            'url' => isset($event['url']) ? 'https://www.viralagenda.com' . $event['url'] : '',
        ];
    }
    
    return $eventos;
}

// ============================================
// EVENTOS DE EXEMPLO (FALLBACK)
// ============================================

function getEventosExemploPorto() {
    $hoje = date('Y-m-d');
    $amanha = date('Y-m-d', strtotime('+1 day'));
    $doisDias = date('Y-m-d', strtotime('+2 days'));
    $tresDias = date('Y-m-d', strtotime('+3 days'));
    $semana = date('Y-m-d', strtotime('+7 days'));
    $dezDias = date('Y-m-d', strtotime('+10 days'));
    
    return [
        [
            'titulo' => 'Concerto no Coliseu do Porto',
            'descricao' => 'Espetáculo musical com artistas nacionais e internacionais no icónico Coliseu Porto Ageas.',
            'hora' => '21:00',
            'data' => $semana,
            'local' => 'Coliseu Porto Ageas',
            'tipo' => 'musica',
        ],
        [
            'titulo' => 'Exposição de Arte Contemporânea',
            'descricao' => 'Mostra de arte moderna de artistas portugueses com entrada gratuita.',
            'hora' => '14:30',
            'data' => $hoje,
            'local' => 'Museu de Serralves',
            'tipo' => 'cultura',
        ],
        [
            'titulo' => 'Teatro: O Soldadinho de Chumbo',
            'descricao' => 'Peça teatral infantil baseada no conto de Hans Christian Andersen.',
            'hora' => '19:00',
            'data' => $amanha,
            'local' => 'Teatro Nacional São João',
            'tipo' => 'teatro',
        ],
        [
            'titulo' => 'Festival de Gastronomia Portuguesa',
            'descricao' => 'Prova os melhores sabores da gastronomia tradicional portuguesa no recém-renovado Mercado do Bolhão.',
            'hora' => '12:00',
            'data' => $doisDias,
            'local' => 'Mercado do Bolhão',
            'tipo' => 'gastronomia',
        ],
        [
            'titulo' => 'Visita Guiada às Caves de Vinho do Porto',
            'descricao' => 'Descobre a história do famoso Vinho do Porto com prova incluída.',
            'hora' => '15:30',
            'data' => $tresDias,
            'local' => 'Caves Ferreira - Vila Nova de Gaia',
            'tipo' => 'turismo',
        ],
        [
            'titulo' => 'Workshop de Fotografia Urbana',
            'descricao' => 'Aprende técnicas de fotografia urbana com fotógrafos profissionais.',
            'hora' => '10:00',
            'data' => $semana,
            'local' => 'Centro Português de Fotografia',
            'tipo' => 'workshop',
        ],
        [
            'titulo' => 'Feira Medieval no Centro Histórico',
            'descricao' => 'Viaja no tempo com artesanato, música e gastronomia medieval.',
            'hora' => '11:00',
            'data' => $dezDias,
            'local' => 'Praça da Batalha',
            'tipo' => 'festival',
        ],
        [
            'titulo' => 'Caminhada pela Foz do Douro',
            'descricao' => 'Caminhada guiada pelo passeio marítimo com vista para o Atlântico.',
            'hora' => '09:00',
            'data' => $amanha,
            'local' => 'Foz do Douro',
            'tipo' => 'desporto',
        ],
    ];
}

// ============================================
// IMPORTAR EVENTOS
// ============================================

try {
    // Tentar obter do Viral Agenda
    $eventosViral = obterEventosViralAgenda();
    
    $fonteEventos = 'viral_agenda';
    
    // Se API não responder, usar eventos de exemplo
    if (empty($eventosViral)) {
        $eventosViral = getEventosExemploPorto();
        $fonteEventos = 'exemplo';
    }
    
    if (empty($eventosViral)) {
        sendError("Nenhum evento disponível para importar", 404);
    }
    
    $conn->begin_transaction();
    
    $eventosImportados = 0;
    $eventosDuplicados = 0;
    $eventosErro = 0;
    
    foreach ($eventosViral as $evento) {
        $nome = sanitize($evento['titulo']);
        $descricao = sanitize($evento['descricao']);
        $data = $evento['data'];
        $hora = $evento['hora'];
        $localizacao = sanitize($evento['local']);
        $tipo = sanitize($evento['tipo']);
        
        // Verificar se evento já existe (mesmo nome, data e local)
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
    
    $mensagemFonte = $fonteEventos === 'viral_agenda' 
        ? "Eventos importados do Viral Agenda" 
        : "Eventos de exemplo do Porto importados (API Viral Agenda indisponível)";
    
    logActivity($mensagemFonte, [
        'fonte' => $fonteEventos,
        'total_eventos' => count($eventosViral),
        'importados' => $eventosImportados,
        'duplicados' => $eventosDuplicados,
        'erros' => $eventosErro
    ]);
    
    sendSuccess(
        [
            'fonte' => $fonteEventos,
            'total_eventos' => count($eventosViral),
            'importados' => $eventosImportados,
            'duplicados' => $eventosDuplicados,
            'erros' => $eventosErro
        ],
        $mensagemFonte . " - Importação concluída com sucesso",
        200
    );
    
} catch (Exception $e) {
    if ($conn->in_transaction) {
        $conn->rollback();
    }
    logError("Erro ao importar eventos", ['error' => $e->getMessage()]);
    sendError("Erro ao importar eventos: " . $e->getMessage(), 500);
}

?>