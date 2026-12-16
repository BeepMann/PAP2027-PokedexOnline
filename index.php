<?php
require_once 'conexao.php';

// Obter todos os tipos para preencher o filtro dropdown
$stmtTipos = $pdo->query("SELECT id_tipo, nome FROM tipos ORDER BY nome ASC");
$tipos = $stmtTipos->fetchAll();

// Capturar parâmetros de pesquisa/filtro via GET
$pesquisa = trim($_GET['nome'] ?? '');
$filtroTipo = $_GET['tipo'] ?? '';

// Construir a query base com JOIN para obter os nomes dos tipos
$sql = "SELECT 
            p.id_pokemon, 
            p.nome, 
            t1.nome AS tipo_1, 
            t2.nome AS tipo_2,
            p.hp, p.ataque, p.defesa, 
            p.ataque_especial, p.defesa_especial, p.velocidade
        FROM pokemons p
        JOIN tipos t1 ON p.id_tipo_1 = t1.id_tipo
        LEFT JOIN tipos t2 ON p.id_tipo_2 = t2.id_tipo
        WHERE 1=1";

$params = [];

if ($pesquisa !== '') {
    $sql .= " AND p.nome LIKE :nome";
    $params[':nome'] = "%$pesquisa%";
}

if ($filtroTipo !== '') {
    $sql .= " AND (p.id_tipo_1 = :tipo1 OR p.id_tipo_2 = :tipo2)";
    $params[':tipo1'] = $filtroTipo;
    $params[':tipo2'] = $filtroTipo;
}

$sql .= " ORDER BY p.id_pokemon ASC";

$stmt = $pdo->prepare($sql);
$stmt->execute($params);
$pokemons = $stmt->fetchAll();

// Função auxiliar para mapear cada tipo a classes de cores do Bootstrap
function corBadgeTipo(string $tipo): string {
    return match ($tipo) {
        'Fogo'      => 'bg-danger text-white',
        'Água'      => 'bg-primary text-white',
        'Erva'      => 'bg-success text-white',
        'Elétrico'  => 'bg-warning text-dark',
        'Gelo'      => 'bg-info text-dark',
        'Psíquico', 'Fada' => 'bg-danger-subtle text-danger-emphasis border border-danger-subtle',
        'Lutador', 'Terra', 'Pedra' => 'bg-warning-subtle text-warning-emphasis border border-warning-subtle',
        'Venenoso', 'Fantasma', 'Dragão' => 'bg-primary-subtle text-primary-emphasis border border-primary-subtle',
        'Noturno'   => 'bg-dark text-white',
        'Aço', 'Voador', 'Normal', 'Inseto' => 'bg-secondary text-white',
        default     => 'bg-secondary text-white',
    };
}
?>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pokédex Online — PAP</title>
    <!-- Bootstrap 5.3 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

    <!-- Barra de Navegação -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-danger shadow-sm mb-4">
        <div class="container">
            <a class="navbar-brand fw-bold" href="index.php">
                Pokédex Online
            </a>
            <span class="navbar-text text-white-50 small">
                1.ª Geração (Kanto) • Protótipo PAP (TGPSI)
            </span>
        </div>
    </nav>

    <main class="container mb-5">
        <!-- Cartão de Pesquisa e Filtros -->
        <div class="card shadow-sm border-0 mb-4">
            <div class="card-body">
                <form method="GET" action="index.php" class="row g-3 align-items-end">
                    <div class="col-md-5">
                        <label for="nome" class="form-label fw-semibold">Nome do Pokémon</label>
                        <input type="text" id="nome" name="nome" class="form-control" 
                               placeholder="Ex: Pikachu, Charizard..." 
                               value="<?= htmlspecialchars($pesquisa) ?>">
                    </div>
                    
                    <div class="col-md-4">
                        <label for="tipo" class="form-label fw-semibold">Tipo Elemental</label>
                        <select id="tipo" name="tipo" class="form-select">
                            <option value="">Todos os Tipos</option>
                            <?php foreach ($tipos as $t): ?>
                                <option value="<?= $t['id_tipo'] ?>" <?= ($filtroTipo == $t['id_tipo']) ? 'selected' : '' ?>>
                                    <?= htmlspecialchars($t['nome']) ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>

                    <div class="col-md-3 d-flex gap-2">
                        <button type="submit" class="btn btn-danger w-100 fw-semibold">Filtrar</button>
                        <a href="index.php" class="btn btn-outline-secondary w-100">Limpar</a>
                    </div>
                </form>
            </div>
        </div>

        <!-- Contador de Resultados -->
        <div class="d-flex justify-content-between align-items-center mb-3">
            <p class="text-muted mb-0">
                A mostrar <span class="badge bg-dark"><?= count($pokemons) ?></span> Pokémon(s)
            </p>
        </div>

        <!-- Grelha de Pokémon -->
        <?php if (count($pokemons) === 0): ?>
            <div class="alert alert-warning text-center shadow-sm" role="alert">
                Nenhum Pokémon encontrado com os filtros selecionados.
            </div>
        <?php else: ?>
            <div class="row row-cols-1 row-cols-sm-2 row-cols-md-3 row-cols-lg-4 g-4">
                <?php foreach ($pokemons as $p): ?>
                    <?php 
                        $totalStats = $p['hp'] + $p['ataque'] + $p['defesa'] + $p['ataque_especial'] + $p['defesa_especial'] + $p['velocidade'];
                    ?>
                    <div class="col">
                        <div class="card h-100 shadow-sm border-0">
                            <div class="card-header bg-white border-0 pt-3 pb-0 d-flex justify-content-between align-items-center">
                                <span class="text-muted fw-bold small">
                                    #<?= str_pad($p['id_pokemon'], 3, '0', STR_PAD_LEFT) ?>
                                </span>
                                <span class="badge bg-light text-dark border">
                                    Total: <?= $totalStats ?>
                                </span>
                            </div>
                            
                            <div class="card-body">
                                <h5 class="card-title fw-bold mb-2">
                                    <?= htmlspecialchars($p['nome']) ?>
                                </h5>
                                
                                <div class="mb-3">
                                    <span class="badge rounded-pill <?= corBadgeTipo($p['tipo_1']) ?>">
                                        <?= htmlspecialchars($p['tipo_1']) ?>
                                    </span>
                                    <?php if ($p['tipo_2']): ?>
                                        <span class="badge rounded-pill <?= corBadgeTipo($p['tipo_2']) ?>">
                                            <?= htmlspecialchars($p['tipo_2']) ?>
                                        </span>
                                    <?php endif; ?>
                                </div>

                                <hr class="my-2 text-muted">

                                <!-- Base Stats em Grelha Bootstrap -->
                                <div class="row g-1 text-center small mt-2">
                                    <div class="col-4">
                                        <div class="p-1 bg-light rounded">
                                            <span class="text-muted d-block">HP</span>
                                            <strong><?= $p['hp'] ?></strong>
                                        </div>
                                    </div>
                                    <div class="col-4">
                                        <div class="p-1 bg-light rounded">
                                            <span class="text-muted d-block">ATK</span>
                                            <strong><?= $p['ataque'] ?></strong>
                                        </div>
                                    </div>
                                    <div class="col-4">
                                        <div class="p-1 bg-light rounded">
                                            <span class="text-muted d-block">DEF</span>
                                            <strong><?= $p['defesa'] ?></strong>
                                        </div>
                                    </div>
                                    <div class="col-4">
                                        <div class="p-1 bg-light rounded">
                                            <span class="text-muted d-block">SpA</span>
                                            <strong><?= $p['ataque_especial'] ?></strong>
                                        </div>
                                    </div>
                                    <div class="col-4">
                                        <div class="p-1 bg-light rounded">
                                            <span class="text-muted d-block">SpD</span>
                                            <strong><?= $p['defesa_especial'] ?></strong>
                                        </div>
                                    </div>
                                    <div class="col-4">
                                        <div class="p-1 bg-light rounded">
                                            <span class="text-muted d-block">VEL</span>
                                            <strong><?= $p['velocidade'] ?></strong>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                <?php endforeach; ?>
            </div>
        <?php endif; ?>
    </main>

    <!-- Bootstrap 5.3 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
