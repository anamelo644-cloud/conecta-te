<?php
/**
 * ========================================
 * CONECTA-TE API - Donativos
 * ========================================
 * Endpoint: donativos.php
 * Métodos: GET
 * Descrição: Listar e pesquisar donativos disponíveis
 */

require_once 'api_config.php';

requireGet();

// ============================================
// OBTER TIPOS DISPONÍVEIS
// ============================================
if (isset($_GET['action']) && $_GET['action'] === 'getTipos') {
    try {
        $sql = "SELECT DISTINCT tipo FROM donativos WHERE estado = 'ativo' AND (status IS NULL OR status = '' OR status = 'aprovado') ORDER BY tipo";
        $result = $conn->query($sql);
        
        $tipos = [];
        if ($result) {
            while ($row = $result->fetch_assoc()) {
                if (!empty($row['tipo'])) {
                    $tipos[] = $row['tipo'];
                }
            }
        }
        
        sendSuccess($tipos, "Tipos carregados com sucesso", 200);
    } catch (Exception $e) {
        logError("Erro ao obter tipos", ['error' => $e->getMessage()]);
        sendError("Erro ao carregar tipos", 500);
    }
}

// ============================================
// OBTER CATEGORIAS DISPONÍVEIS
// ============================================
elseif (isset($_GET['action']) && $_GET['action'] === 'getCategorias') {
    try {
        $categorias = [];

        // 1. Categorias da coluna 'categoria'
        $sql1 = "SELECT DISTINCT categoria FROM donativos WHERE estado = 'ativo' AND (status IS NULL OR status = '' OR status = 'aprovado') AND categoria IS NOT NULL AND categoria != ''";
        $result1 = $conn->query($sql1);
        if ($result1) {
            while ($row = $result1->fetch_assoc()) {
                $categorias[] = $row['categoria'];
            }
        }

        // 2. Tipos da coluna 'tipo' (fallback usado na app quando categoria está vazia)
        $sql2 = "SELECT DISTINCT tipo FROM donativos WHERE estado = 'ativo' AND (status IS NULL OR status = '' OR status = 'aprovado') AND tipo IS NOT NULL AND tipo != ''";
        $result2 = $conn->query($sql2);
        if ($result2) {
            while ($row = $result2->fetch_assoc()) {
                $tipo = $row['tipo'];
                // Evitar duplicados (case-insensitive)
                $found = false;
                foreach ($categorias as $cat) {
                    if (strtolower($cat) === strtolower($tipo)) {
                        $found = true;
                        break;
                    }
                }
                if (!$found) {
                    $categorias[] = ucfirst($tipo);
                }
            }
        }

        sort($categorias);
        sendSuccess($categorias, "Categorias carregadas com sucesso", 200);
    } catch (Exception $e) {
        logError("Erro ao obter categorias", ['error' => $e->getMessage()]);
        sendError("Erro ao carregar categorias", 500);
    }
}

// ============================================
// OBTER DONATIVO ESPECÍFICO
// ============================================
elseif (isset($_GET['id'])) {
    $id = (int)$_GET['id'];
    
    try {
        $sql = "SELECT 
                    id,
                    nome,
                    descricao,
                    descricao_curta,
                    organizacao,
                    localizacao,
                    tipo,
                    categoria,
                    estado,
                    imagem_url,
                    itens_precisos,
                    como_doar,
                    horario_recepcao,
                    contacto_email,
                    contacto_telefone,
                    criado_em
                FROM donativos
                WHERE id = ?";
        
        $stmt = $conn->prepare($sql);
        $stmt->bind_param("i", $id);
        $stmt->execute();
        $result = $stmt->get_result();
        
        if ($result->num_rows === 0) {
            $stmt->close();
            sendError("Donativo não encontrado", 404);
        }
        
        $donativo = $result->fetch_assoc();
        $stmt->close();
        
        sendSuccess($donativo, "Donativo carregado com sucesso", 200);
        
    } catch (Exception $e) {
        logError("Erro ao obter donativo", ['error' => $e->getMessage(), 'id' => $id]);
        sendError("Erro ao carregar donativo", 500);
    }
}

// ============================================
// LISTAR TODOS OS DONATIVOS
// ============================================
else {
    $search = isset($_GET['search']) ? sanitize($_GET['search']) : null;
    $tipo = isset($_GET['tipo']) ? sanitize($_GET['tipo']) : null;
    $categoria = isset($_GET['categoria']) ? sanitize($_GET['categoria']) : null;
    $estado = isset($_GET['estado']) ? sanitize($_GET['estado']) : 'ativo';
    $tipo_utilizador = isset($_GET['tipo_utilizador']) ? sanitize($_GET['tipo_utilizador']) : null;

    $whereConditions = ["1=1"];
    $params = [];
    $types = "";

    // Só mostrar donativos aprovados ou criados pelo admin
    $whereConditions[] = "(status IS NULL OR status = '' OR status = 'aprovado')";

    // Filtrar por público-alvo com base no tipo de utilizador
    if ($tipo_utilizador === 'beneficiario') {
        $whereConditions[] = "publico_alvo IN ('beneficiario', 'todos')";
    } elseif ($tipo_utilizador === 'ajudante') {
        $whereConditions[] = "publico_alvo IN ('ajudante', 'todos')";
    }
    // hibrido ou null = mostra tudo

    // Filtro de estado (padrão: apenas ativos)
    if ($estado !== 'todos') {
        $whereConditions[] = "estado = ?";
        $params[] = $estado;
        $types .= "s";
    }
    
    // Filtro de pesquisa
    if ($search !== null && !empty($search)) {
        $whereConditions[] = "(nome LIKE ? OR descricao LIKE ? OR organizacao LIKE ?)";
        $searchParam = "%{$search}%";
        $params[] = $searchParam;
        $params[] = $searchParam;
        $params[] = $searchParam;
        $types .= "sss";
    }
    
    // Filtro de tipo
    if ($tipo !== null && !empty($tipo)) {
        $whereConditions[] = "tipo = ?";
        $params[] = $tipo;
        $types .= "s";
    }
    
    // Filtro de categoria
    if ($categoria !== null && !empty($categoria)) {
        $whereConditions[] = "categoria = ?";
        $params[] = $categoria;
        $types .= "s";
    }
    
    $whereClause = implode(" AND ", $whereConditions);
    
    try {
        $sql = "SELECT
                    id,
                    nome,
                    descricao,
                    descricao_curta,
                    organizacao,
                    localizacao,
                    tipo,
                    categoria,
                    estado,
                    imagem_url,
                    itens_precisos,
                    como_doar,
                    horario_recepcao,
                    contacto_email,
                    contacto_telefone,
                    criado_em,
                    IFNULL((SELECT i.nome FROM instituicoes i WHERE i.id = instituicao_id), 'Administração') as publicado_por
                FROM donativos
                WHERE {$whereClause}
                ORDER BY criado_em DESC";
        
        $stmt = $conn->prepare($sql);
        
        if (!empty($params)) {
            $stmt->bind_param($types, ...$params);
        }
        
        $stmt->execute();
        $result = $stmt->get_result();
        
        $donativos = [];
        while ($row = $result->fetch_assoc()) {
            $donativos[] = [
                'id' => (int)$row['id'],
                'nome' => $row['nome'],
                'descricao' => $row['descricao'],
                'descricao_curta' => $row['descricao_curta'] ?: substr($row['descricao'], 0, 150) . '...',
                'organizacao' => $row['organizacao'],
                'localizacao' => $row['localizacao'],
                'tipo' => $row['tipo'],
                'categoria' => $row['categoria'],
                'estado' => $row['estado'],
                'imagem_url' => $row['imagem_url'],
                'itens_precisos' => $row['itens_precisos'],
                'como_doar' => $row['como_doar'],
                'horario_recepcao' => $row['horario_recepcao'],
                'contacto_email' => $row['contacto_email'],
                'contacto_telefone' => $row['contacto_telefone'],
                'criado_em' => $row['criado_em'],
                'publicado_por' => $row['publicado_por']
            ];
        }
        
        $stmt->close();
        
        sendSuccess($donativos, "Donativos carregados com sucesso", 200);
        
    } catch (Exception $e) {
        logError("Erro ao listar donativos", ['error' => $e->getMessage()]);
        sendError("Erro ao carregar donativos", 500);
    }
}

$conn->close();
?>