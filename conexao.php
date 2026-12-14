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
    
    $pdo = new PDO($dsn, $username, $password, $options);
} catch (PDOException $e) {
    die("Erro na ligação à base de dados: " . $e->getMessage());
}
?>