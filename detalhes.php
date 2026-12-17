<?php
require_once 'conexao.php';
require_once 'tipos_config.php';

// 1. Validar o ID vindo do URL (ex: detalhes.php?id=6)
$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT);

if (!$id) {
    header('Location: index.php');
    exit;
}

// 2. Buscar dados da forma base do Pokémon
$sqlPokemon = "SELECT 
                    p.*, 
                    t1.nome AS tipo_1, 
                    t2.nome AS tipo_2,
                    j.nome AS jogo_introducao
               FROM pokemons p
               JOIN tipos t1 ON p.id_tipo_1 = t1.id_tipo
               LEFT JOIN tipos t2 ON p.id_tipo_2 = t2.id_tipo
               JOIN jogos j ON p.id_jogo_introducao = j.id_jogo
               WHERE p.id_pokemon = :id";

$stmt = $pdo->prepare($sqlPokemon);
$stmt->execute([':id' => $id]);
$pokemon = $stmt->fetch();

if (!$pokemon) {
    die("Pokémon não encontrado.");
}

// 3. Buscar formas alternativas (Mega, Gigantamax, Regionais)
$sqlFormas = "SELECT 
                    f.*, 
                    t1.nome AS tipo_1, 
                    t2.nome AS tipo_2,
                    h.nome AS habilidade_forma,
                    j.nome AS jogo_introducao
              FROM pokemon_formas f
              JOIN tipos t1 ON f.id_tipo_1 = t1.id_tipo
              LEFT JOIN tipos t2 ON f.id_tipo_2 = t2.id_tipo
              LEFT JOIN habilidades h ON f.id_habilidade_forma = h.id_habilidade
              JOIN jogos j ON f.id_jogo_introducao = j.id_jogo
              WHERE f.id_pokemon = :id
              ORDER BY f.id_forma ASC";

$stmtFormas = $pdo->prepare($sqlFormas);
$stmtFormas->execute([':id' => $id]);
$formasAlt = $stmtFormas->fetchAll();

// 3b. Buscar Pré-evoluções (quem evolui para este Pokémon)
$sqlPreEvo = "SELECT p.id_pokemon, p.nome, t1.nome AS tipo_1, e.metodo
              FROM evolucoes e
              JOIN pokemons p ON e.id_pokemon_origem = p.id_pokemon
              JOIN tipos t1 ON p.id_tipo_1 = t1.id_tipo
              WHERE e.id_pokemon_destino = :id";
$stmtPre = $pdo->prepare($sqlPreEvo);
$stmtPre->execute([':id' => $id]);
$preEvolucoes = $stmtPre->fetchAll();

// 3c. Buscar Evoluções (para quem este Pokémon evolui)
$sqlEvo = "SELECT p.id_pokemon, p.nome, t1.nome AS tipo_1, e.metodo
           FROM evolucoes e
           JOIN pokemons p ON e.id_pokemon_destino = p.id_pokemon
           JOIN tipos t1 ON p.id_tipo_1 = t1.id_tipo
           WHERE e.id_pokemon_origem = :id";
$stmtEvo = $pdo->prepare($sqlEvo);
$stmtEvo->execute([':id' => $id]);
$evolucoes = $stmtEvo->fetchAll();

// 4. Paleta de cores para cada tipo
$temasPorTipo = [
    'Fogo'      => ['principal' => '#F08030', 'fundo' => '#FFF3EB', 'texto' => '#ffffff'],
    'Água'      => ['principal' => '#6890F0', 'fundo' => '#EEF3FE', 'texto' => '#ffffff'],
    'Erva'      => ['principal' => '#78C850', 'fundo' => '#F0F9EB', 'texto' => '#ffffff'],
    'Elétrico'  => ['principal' => '#F8D030', 'fundo' => '#FEF9E6', 'texto' => '#212529'],
    'Gelo'      => ['principal' => '#98D8D8', 'fundo' => '#F2FAFA', 'texto' => '#212529'],
    'Lutador'   => ['principal' => '#C03028', 'fundo' => '#F9EAE9', 'texto' => '#ffffff'],
    'Venenoso'  => ['principal' => '#A040A0', 'fundo' => '#F5EBF5', 'texto' => '#ffffff'],
    'Terra'     => ['principal' => '#E0C068', 'fundo' => '#FCF8EE', 'texto' => '#212529'],
    'Voador'    => ['principal' => '#A890F0', 'fundo' => '#F5F2FD', 'texto' => '#ffffff'],
    'Psíquico'  => ['principal' => '#F85888', 'fundo' => '#FEECEF', 'texto' => '#ffffff'],
    'Inseto'    => ['principal' => '#A8B820', 'fundo' => '#F6F8E8', 'texto' => '#ffffff'],
    'Pedra'     => ['principal' => '#B8A038', 'fundo' => '#F7F5EA', 'texto' => '#ffffff'],
    'Fantasma'  => ['principal' => '#705898', 'fundo' => '#F0EDF4', 'texto' => '#ffffff'],
    'Dragão'    => ['principal' => '#7038F8', 'fundo' => '#F0EAFF', 'texto' => '#ffffff'],
    'Noturno'   => ['principal' => '#705848', 'fundo' => '#F0EEEC', 'texto' => '#ffffff'],
    'Aço'       => ['principal' => '#B8B8D0', 'fundo' => '#F7F7FA', 'texto' => '#212529'],
    'Fada'      => ['principal' => '#EE99AC', 'fundo' => '#FDF3F5', 'texto' => '#212529'],
    'Normal'    => ['principal' => '#A8A878', 'fundo' => '#F5F5F0', 'texto' => '#ffffff'],
];

// 5. Preparar array único com a Forma Base + Formas Alternativas para o JavaScript
$listaFormas = [
    [
        'id'              => 'base',
        'nome'            => $pokemon['nome'],
        'categoria'       => 'Forma Base',
        'tipo_1'          => $pokemon['tipo_1'],
        'tipo_2'          => $pokemon['tipo_2'],
        'habilidade'      => null,
        'jogo_introducao' => $pokemon['jogo_introducao'],
        'hp'              => (int)$pokemon['hp'],
        'ataque'          => (int)$pokemon['ataque'],
        'defesa'          => (int)$pokemon['defesa'],
        'ataque_especial' => (int)$pokemon['ataque_especial'],
        'defesa_especial' => (int)$pokemon['defesa_especial'],
        'velocidade'      => (int)$pokemon['velocidade'],
    ]
];

foreach ($formasAlt as $f) {
    $listaFormas[] = [
        'id'              => 'forma_' . $f['id_forma'],
        'nome'            => $f['nome_forma'],
        'categoria'       => $f['categoria_forma'],
        'tipo_1'          => $f['tipo_1'],
        'tipo_2'          => $f['tipo_2'],
        'habilidade'      => $f['habilidade_forma'],
        'jogo_introducao' => $f['jogo_introducao'],
        'hp'              => (int)$f['hp'],
        'ataque'          => (int)$f['ataque'],
        'defesa'          => (int)$f['defesa'],
        'ataque_especial' => (int)$f['ataque_especial'],
        'defesa_especial' => (int)$f['defesa_especial'],
        'velocidade'      => (int)$f['velocidade'],
    ];
}

// Cores iniciais (Forma Base)
$t1 = $temasPorTipo[$pokemon['tipo_1']] ?? $temasPorTipo['Normal'];
$t2 = $pokemon['tipo_2'] ? ($temasPorTipo[$pokemon['tipo_2']] ?? $t1) : $t1;
?>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= htmlspecialchars($pokemon['nome']) ?> — Pokédex Online</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, var(--cor-fundo-1) 0%, var(--cor-fundo-2) 100%);
            min-height: 100vh;
            transition: background 0.35s ease;
        }
        .tema-navbar {
            background: linear-gradient(90deg, var(--cor-1) 0%, var(--cor-2) 100%);
            color: var(--cor-texto-1);
            transition: background 0.35s ease;
        }
        .tema-card {
            border-top: 6px solid transparent !important;
            border-image: linear-gradient(90deg, var(--cor-1), var(--cor-2)) 1 !important;
        }
        .tema-titulo {
            color: var(--cor-1);
            transition: color 0.35s ease;
        }
        .tema-barra {
            background: linear-gradient(90deg, var(--cor-1) 0%, var(--cor-2) 100%) !important;
            transition: width 0.4s ease, background 0.35s ease;
        }
        .badge-tipo-1 {
            background-color: var(--cor-1) !important;
            color: var(--cor-texto-1) !important;
        }
        .badge-tipo-2 {
            background-color: var(--cor-2) !important;
            color: var(--cor-texto-2) !important;
        }
        .btn-forma.active {
            background: linear-gradient(90deg, var(--cor-1) 0%, var(--cor-2) 100%);
            color: var(--cor-texto-1);
            border-color: transparent;
        }
    </style>
</head>
<body style="
    --cor-1: <?= $t1['principal'] ?>;
    --cor-2: <?= $t2['principal'] ?>;
    --cor-fundo-1: <?= $t1['fundo'] ?>;
    --cor-fundo-2: <?= $t2['fundo'] ?>;
    --cor-texto-1: <?= $t1['texto'] ?>;
    --cor-texto-2: <?= $t2['texto'] ?>;
">

    <nav class="navbar tema-navbar shadow-sm mb-4">
        <div class="container">
            <a class="navbar-brand fw-bold" style="color: var(--cor-texto-1);" href="index.php">
                &larr; Voltar à Pokédex
            </a>
            <span class="fw-bold">#<?= str_pad($pokemon['id_pokemon'], 3, '0', STR_PAD_LEFT) ?></span>
        </div>
    </nav>

    <main class="container mb-5">
        <!-- Botões de seleção de formas (só aparecem se o Pokémon tiver formas alternativas) -->
        <?php if (count($listaFormas) > 1): ?>
            <div class="card shadow-sm border-0 mb-3">
                <div class="card-body py-2 d-flex align-items-center flex-wrap gap-2">
                    <span class="small fw-semibold text-muted me-2">Formas disponíveis:</span>
                    <?php foreach ($listaFormas as $idx => $f): ?>
                        <button type="button"
                                class="btn btn-sm btn-outline-secondary btn-forma <?= $idx === 0 ? 'active' : '' ?>"
                                data-index="<?= $idx ?>">
                            <?= htmlspecialchars($f['nome']) ?>
                            <span class="opacity-75 small">(<?= htmlspecialchars($f['categoria']) ?>)</span>
                        </button>
                    <?php endforeach; ?>
                </div>
            </div>
        <?php endif; ?>

        <!-- Cartão Principal de Detalhes -->
        <div class="card tema-card shadow-sm border-0">
            <div class="card-body p-4">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-2">
                    <div>
                        <span id="categoria-forma" class="badge bg-light text-dark border mb-1">Forma Base</span>
                        <h1 id="nome-pokemon" class="fw-bold mb-0 tema-titulo"><?= htmlspecialchars($pokemon['nome']) ?></h1>
                    </div>
                    <div id="container-tipos" class="d-flex gap-2">
                        <span id="badge-tipo-1" class="badge rounded-pill fs-6 badge-tipo-1"><?= htmlspecialchars($pokemon['tipo_1']) ?></span>
                        <span id="badge-tipo-2" class="badge rounded-pill fs-6 badge-tipo-2 <?= $pokemon['tipo_2'] ? '' : 'd-none' ?>">
                            <?= htmlspecialchars($pokemon['tipo_2'] ?? '') ?>
                        </span>
                    </div>
                </div>

                <p class="text-muted mb-1">
                    Introduzido em: <strong id="jogo-introducao"><?= htmlspecialchars($pokemon['jogo_introducao']) ?></strong>
                </p>
                <p id="bloco-habilidade" class="text-muted mb-0 d-none">
                    Habilidade da forma: <strong id="nome-habilidade"></strong>
                </p>

                <hr>

                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="fw-bold mb-0">Base Stats</h5>
                    <span class="badge bg-dark fs-6">Total: <span id="total-stats">
                        <?= $pokemon['hp'] + $pokemon['ataque'] + $pokemon['defesa'] + $pokemon['ataque_especial'] + $pokemon['defesa_especial'] + $pokemon['velocidade'] ?>
                    </span></span>
                </div>

                <?php
                $statsConfig = [
                    'hp'              => ['label' => 'HP', 'valor' => $pokemon['hp']],
                    'ataque'          => ['label' => 'Ataque', 'valor' => $pokemon['ataque']],
                    'defesa'          => ['label' => 'Defesa', 'valor' => $pokemon['defesa']],
                    'ataque_especial' => ['label' => 'Ataque Especial', 'valor' => $pokemon['ataque_especial']],
                    'defesa_especial' => ['label' => 'Defesa Especial', 'valor' => $pokemon['defesa_especial']],
                    'velocidade'      => ['label' => 'Velocidade', 'valor' => $pokemon['velocidade']],
                ];
                foreach ($statsConfig as $key => $info):
                    $percentagem = min(100, round(($info['valor'] / 255) * 100));
                ?>
                    <div class="mb-2">
                        <div class="d-flex justify-content-between small fw-semibold">
                            <span><?= $info['label'] ?></span>
                            <span id="val-<?= $key ?>"><?= $info['valor'] ?></span>
                        </div>
                        <div class="progress" style="height: 12px;">
                            <div id="bar-<?= $key ?>" class="progress-bar tema-barra" role="progressbar" style="width: <?= $percentagem ?>%;"></div>
                        </div>
                    </div>
                <?php endforeach; ?>
            </div>
        </div>
    </main>

    <!-- Linha Evolutiva (Pré-evoluções e Evoluções) -->
<?php if (count($preEvolucoes) > 0 || count($evolucoes) > 0): ?>
    <div class="card shadow-sm border-0 mt-4">
        <div class="card-body p-4">
            <h5 class="fw-bold mb-3">Linha Evolutiva</h5>
            <div class="row g-3">
                <?php if (count($preEvolucoes) > 0): ?>
                    <div class="col-md-6">
                        <p class="small text-muted fw-semibold mb-2">Evolui de:</p>
                        <div class="d-flex flex-wrap gap-2">
                            <?php foreach ($preEvolucoes as $pre): ?>
                                <a href="detalhes.php?id=<?= $pre['id_pokemon'] ?>" 
                                   class="btn btn-outline-secondary btn-sm d-flex align-items-center gap-2">
                                    <span>&larr; #<?= str_pad($pre['id_pokemon'], 3, '0', STR_PAD_LEFT) ?> <strong><?= htmlspecialchars($pre['nome']) ?></strong></span>
                                    <?php if ($pre['metodo']): ?>
                                        <span class="badge bg-light text-dark border"><?= htmlspecialchars($pre['metodo']) ?></span>
                                    <?php endif; ?>
                                </a>
                            <?php endforeach; ?>
                        </div>
                    </div>
                <?php endif; ?>

                <?php if (count($evolucoes) > 0): ?>
                    <div class="col-md-6">
                        <p class="small text-muted fw-semibold mb-2">Evolui para:</p>
                        <div class="d-flex flex-wrap gap-2">
                            <?php foreach ($evolucoes as $evo): ?>
                                <a href="detalhes.php?id=<?= $evo['id_pokemon'] ?>" 
                                   class="btn btn-outline-secondary btn-sm d-flex align-items-center gap-2">
                                    <span>#<?= str_pad($evo['id_pokemon'], 3, '0', STR_PAD_LEFT) ?> <strong><?= htmlspecialchars($evo['nome']) ?></strong></span>
                                    <?php if ($evo['metodo']): ?>
                                        <span class="badge bg-light text-dark border"><?= htmlspecialchars($evo['metodo']) ?></span>
                                    <?php endif; ?>
                                    <span>&rarr;</span>
                                </a>
                            <?php endforeach; ?>
                        </div>
                    </div>
                <?php endif; ?>
            </div>
        </div>
    </div>
<?php endif; ?>

    <script>
        const formas = <?= json_encode($listaFormas, JSON_UNESCAPED_UNICODE) ?>;
        const temas = <?= json_encode($temasPorTipo, JSON_UNESCAPED_UNICODE) ?>;
        const statKeys = ['hp', 'ataque', 'defesa', 'ataque_especial', 'defesa_especial', 'velocidade'];

        function aplicarForma(index) {
            const f = formas[index];
            if (!f) return;

            // 1. Atualizar cores (gradiente se tiver 2 tipos)
            const t1 = temas[f.tipo_1] || temas['Normal'];
            const t2 = f.tipo_2 ? (temas[f.tipo_2] || t1) : t1;

            document.body.style.setProperty('--cor-1', t1.principal);
            document.body.style.setProperty('--cor-2', t2.principal);
            document.body.style.setProperty('--cor-fundo-1', t1.fundo);
            document.body.style.setProperty('--cor-fundo-2', t2.fundo);
            document.body.style.setProperty('--cor-texto-1', t1.texto);
            document.body.style.setProperty('--cor-texto-2', t2.texto);

            // 2. Atualizar textos principais
            document.getElementById('nome-pokemon').textContent = f.nome;
            document.getElementById('categoria-forma').textContent = f.categoria;
            document.getElementById('jogo-introducao').textContent = f.jogo_introducao;

            // 3. Atualizar badges de tipos
            document.getElementById('badge-tipo-1').textContent = f.tipo_1;
            const badge2 = document.getElementById('badge-tipo-2');
            if (f.tipo_2) {
                badge2.textContent = f.tipo_2;
                badge2.classList.remove('d-none');
            } else {
                badge2.classList.add('d-none');
            }

            // 4. Atualizar habilidade da forma (se existir)
            const blocoHab = document.getElementById('bloco-habilidade');
            if (f.habilidade) {
                document.getElementById('nome-habilidade').textContent = f.habilidade;
                blocoHab.classList.remove('d-none');
            } else {
                blocoHab.classList.add('d-none');
            }

            // 5. Atualizar base stats e barras de progresso
            let total = 0;
            statKeys.forEach(key => {
                const val = Number(f[key]) || 0;
                total += val;
                const pct = Math.min(100, Math.round((val / 255) * 100));
                document.getElementById('val-' + key).textContent = val;
                document.getElementById('bar-' + key).style.width = pct + '%';
            });
            document.getElementById('total-stats').textContent = total;
        }

        // Ligar eventos aos botões de formas
        document.querySelectorAll('.btn-forma').forEach(btn => {
            btn.addEventListener('click', () => {
                document.querySelectorAll('.btn-forma').forEach(b => b.classList.remove('active'));
                btn.classList.add('active');
                aplicarForma(Number(btn.dataset.index));
            });
        });
    </script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>