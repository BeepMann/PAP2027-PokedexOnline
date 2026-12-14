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
?>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pokédex Online - PAP</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f4f9; margin: 0; padding: 20px; }
        header { background-color: #dc0a2d; color: white; padding: 15px 20px; border-radius: 8px; margin-bottom: 20px; }
        .filtros { background: white; padding: 15px; border-radius: 8px; margin-bottom: 20px; display: flex; gap: 10px; flex-wrap: wrap; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        input, select, button { padding: 8px 12px; border: 1px solid #ccc; border-radius: 4px; font-size: 14px; }
        button { background-color: #dc0a2d; color: white; border: none; cursor: pointer; font-weight: bold; }
        button:hover { background-color: #b00824; }
        .btn-limpar { background-color: #666; text-decoration: none; color: white; padding: 8px 12px; border-radius: 4px; font-size: 14px; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 15px; }
        .card { background: white; padding: 15px; border-radius: 8px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .numero { color: #777; font-size: 13px; font-weight: bold; }
        .nome { font-size: 18px; margin: 5px 0 10px; color: #222; }
        .badge { display: inline-block; padding: 3px 8px; border-radius: 12px; font-size: 12px; background: #e0e0e0; margin-right: 5px; font-weight: bold; }
        .stats { margin-top: 12px; font-size: 12px; color: #444; border-top: 1px solid #eee; padding-top: 8px; }
    </style>
</head>
<body>

<header>
    <h1>Pokédex Online — 1.ª Geração (Kanto)</h1>
    <p>Protótipo Funcional (1.ª Fase PAP - TGPSI)</p>
</header>

<form method="GET" action="index.php" class="filtros">
    <input type="text" name="nome" placeholder="Pesquisar por nome..." value="<?= htmlspecialchars($pesquisa) ?>">
    
    <select name="tipo">
        <option value="">Todos os Tipos</option>
        <?php foreach ($tipos as $t): ?>
            <option value="<?= $t['id_tipo'] ?>" <?= ($filtroTipo == $t['id_tipo']) ? 'selected' : '' ?>>
                <?= htmlspecialchars($t['nome']) ?>
            </option>
        <?php endforeach; ?>
    </select>

    <button type="submit">Filtrar</button>
    <a href="index.php" class="btn-limpar">Limpar</a>
</form>

<p>A mostrar <strong><?= count($pokemons) ?></strong> Pokémon(s).</p>

<div class="grid">
    <?php foreach ($pokemons as $p): ?>
        <div class="card">
            <div class="numero">#<?= str_pad($p['id_pokemon'], 3, '0', STR_PAD_LEFT) ?></div>
            <div class="nome"><?= htmlspecialchars($p['nome']) ?></div>
            <div>
                <span class="badge"><?= htmlspecialchars($p['tipo_1']) ?></span>
                <?php if ($p['tipo_2']): ?>
                    <span class="badge"><?= htmlspecialchars($p['tipo_2']) ?></span>
                <?php endif; ?>
            </div>
            <div class="stats">
                <strong>HP:</strong> <?= $p['hp'] ?> | 
                <strong>ATK:</strong> <?= $p['ataque'] ?> | 
                <strong>DEF:</strong> <?= $p['defesa'] ?><br>
                <strong>SpA:</strong> <?= $p['ataque_especial'] ?> | 
                <strong>SpD:</strong> <?= $p['defesa_especial'] ?> | 
                <strong>VEL:</strong> <?= $p['velocidade'] ?>
            </div>
        </div>
    <?php endforeach; ?>
</div>

</body>
</html>