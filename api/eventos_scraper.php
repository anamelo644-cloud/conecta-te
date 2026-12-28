<?php
/**
 * ========================================
 * ENDPOINT: Eventos da Base de Dados
 * ========================================
 * Retorna eventos da BD no formato esperado pela app
 */

error_reporting(0);
ini_set('display_errors', 0);

require_once 'api_config.php';

requireGet();

/**
 * Obter eventos da base de dados
 */
function getEventosBD($conn) {
    $sql = "SELECT 
                id,
                nome as titulo,
                descricao,
                data,
                hora,
                localizacao as local,
                tipo,
                data_criacao
            FROM eventos
            WHERE data >= CURDATE()
            ORDER BY data ASC, hora ASC
            LIMIT 50";
    
    $result = $conn->query($sql);
    
    $eventos = [];
    
    if ($result && $result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $eventos[] = [
                'id' => (int)$row['id'],
                'titulo' => $row['titulo'],
                'descricao' => $row['descricao'] ?? '',
                'hora' => $row['hora'] ?? 'N/A',
                'data' => $row['data'],
                'local' => $row['local'],
                'categorias' => [$row['tipo']], // Converter tipo em array
                'url' => '',
                'fonte' => 'base_dados',
                'data_extracao' => $row['data_criacao']
            ];
        }
    }
    
    return $eventos;
}

/**
 * Eventos de exemplo (fallback se BD estiver vazia)
 */
function getEventosExemplo() {
    $hoje = date('Y-m-d');
    $amanha = date('Y-m-d', strtotime('+1 day'));
    $doisDias = date('Y-m-d', strtotime('+2 days'));
    $semana = date('Y-m-d', strtotime('+7 days'));
    
    return [
        [
            'id' => 1,
            'titulo' => 'Concerto no Coliseu do Porto',
            'descricao' => 'Espetáculo musical com artistas nacionais e internacionais.',
            'hora' => '21:00',
            'data' => $semana,
            'local' => 'Coliseu Porto Ageas',
            'categorias' => ['Música', 'Concerto'],
            'url' => 'https://www.viralagenda.com/pt/porto',
            'fonte' => 'exemplo',
            'data_extracao' => date('Y-m-d H:i:s')
        ],
        [
            'id' => 2,
            'titulo' => 'Exposição de Arte Contemporânea',
            'descricao' => 'Mostra de arte moderna de artistas portugueses.',
            'hora' => '14:30',
            'data' => $hoje,
            'local' => 'Museu de Serralves',
            'categorias' => ['Arte', 'Cultura'],
            'url' => 'https://www.serralves.pt',
            'fonte' => 'exemplo',
            'data_extracao' => date('Y-m-d H:i:s')
        ],
        [
            'id' => 3,
            'titulo' => 'Teatro: O Soldadinho de Chumbo',
            'descricao' => 'Peça teatral infantil para toda a família.',
            'hora' => '19:00',
            'data' => $amanha,
            'local' => 'Teatro Nacional São João',
            'categorias' => ['Teatro', 'Cultura'],
            'url' => 'https://www.tnsj.pt',
            'fonte' => 'exemplo',
            'data_extracao' => date('Y-m-d H:i:s')
        ],
        [
            'id' => 4,
            'titulo' => 'Festival de Gastronomia Portuguesa',
            'descricao' => 'Prova os melhores sabores da gastronomia portuguesa.',
            'hora' => '12:00',
            'data' => $doisDias,
            'local' => 'Mercado do Bolhão',
            'categorias' => ['Gastronomia', 'Festival'],
            'url' => 'https://www.mercadobolhao.pt',
            'fonte' => 'exemplo',
            'data_extracao' => date('Y-m-d H:i:s')
        ],
        [
            'id' => 5,
            'titulo' => 'Visita Guiada às Caves de Vinho do Porto',
            'descricao' => 'Descobre a história do Vinho do Porto.',
            'hora' => '15:30',
            'data' => $semana,
            'local' => 'Caves Ferreira',
            'categorias' => ['Vinho', 'Turismo'],
            'url' => 'https://www.viniportugal.pt',
            'fonte' => 'exemplo',
            'data_extracao' => date('Y-m-d H:i:s')
        ],
    ];
}

try {
    // Tentar obter eventos da BD
    $eventos = getEventosBD($conn);
    
    // Se BD estiver vazia, usar eventos de exemplo
    if (empty($eventos)) {
        $eventos = getEventosExemplo();
        $mensagem = "Eventos de exemplo do Porto (BD vazia)";
    } else {
        $mensagem = "Eventos carregados da base de dados (" . count($eventos) . " eventos)";
    }
    
    sendSuccess($eventos, $mensagem, 200);
    
} catch (Exception $e) {
    logError("Erro ao obter eventos", ['error' => $e->getMessage()]);
    sendSuccess(getEventosExemplo(), "Eventos de exemplo do Porto", 200);
}
?>