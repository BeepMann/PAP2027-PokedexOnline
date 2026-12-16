<?php
// Configurações da Base de Dados
$host = 'localhost';
$dbname = 'pokedex_pap';
$username = 'root'; // Utilizador padrão do XAMPP/Laragon
$password = '';     // Password padrão (vazia no XAMPP/Laragon)

try {
    $dsn = "mysql:host=$host;dbname=$dbname;charset=utf8mb4";
    $options = [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => false,
    ];
    /* 
     * Caso a ligação ao MySQL falhe (ex: servidor desligado ou dados incorretos),
     * o script é interrompido com die() e gera uma página HTML completa com Bootstrap 5.
     * Isto evita mostrar uma mensagem de erro em texto simples sem formatação,
     * apresentando o erro técnico dentro de um alerta visual centrado no ecrã.
     */
    $pdo = new PDO($dsn, $username, $password, $options);
} catch (PDOException $e) {
    die('
    
    <!DOCTYPE html>
    <html lang="pt">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Erro de Ligação — Pokédex Online</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    </head>
    <body class="bg-light d-flex align-items-center justify-content-center vh-100">
        <div class="container">
            <div class="alert alert-danger shadow-sm" role="alert">
                <h4 class="alert-heading">Erro na ligação à base de dados!</h4>
                <p class="mb-0">' . htmlspecialchars($e->getMessage()) . '</p>
            </div>
        </div>
    </body>
    </html>
    ');
}
