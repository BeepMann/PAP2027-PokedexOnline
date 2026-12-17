<?php
// Fonte única de verdade para as cores de todos os tipos no site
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

/**
 * Devolve o estilo inline exato para qualquer badge de tipo.
 */
function estiloBadgeTipo(string $tipo, array $temasPorTipo): string {
    $t = $temasPorTipo[$tipo] ?? $temasPorTipo['Normal'];
    return "background-color: {$t['principal']}; color: {$t['texto']};";
}
?>