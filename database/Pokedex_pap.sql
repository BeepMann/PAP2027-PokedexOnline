-- ============================================================================
-- BASE DE DADOS: POKÉDEX ONLINE (PAP)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS pokedex_pap
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE pokedex_pap;

-- ============================================================================
-- 1. CRIAÇÃO DAS TABELAS (ORDEM DE DEPENDÊNCIA)
-- ============================================================================

-- Tabela de Tipos
CREATE TABLE tipos (
    id_tipo INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(30) NOT NULL UNIQUE
);

-- Tabela de Jogos
CREATE TABLE jogos (
    id_jogo INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL,
    geracao INT NOT NULL,
    is_spinoff BOOLEAN DEFAULT FALSE
);

-- Tabela de Habilidades Passivas
CREATE TABLE habilidades (
    id_habilidade INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao TEXT
);

-- Tabela de Ataques (Moves)
CREATE TABLE ataques (
    id_ataque INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    id_tipo INT NOT NULL,
    categoria ENUM('Físico', 'Especial', 'Estado') NOT NULL,
    poder INT NULL,
    precisao INT NULL,
    pp INT NOT NULL,
    descricao TEXT,
    FOREIGN KEY (id_tipo) REFERENCES tipos(id_tipo)
);

-- Tabela Principal de Pokémon (Geração 1)
CREATE TABLE pokemons (
    id_pokemon INT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    id_tipo_1 INT NOT NULL,
    id_tipo_2 INT NULL,
    hp INT NOT NULL,
    ataque INT NOT NULL,
    defesa INT NOT NULL,
    ataque_especial INT NOT NULL,
    defesa_especial INT NOT NULL,
    velocidade INT NOT NULL,
    id_jogo_introducao INT NOT NULL,
    inspiracao_design TEXT NULL,
    FOREIGN KEY (id_tipo_1) REFERENCES tipos(id_tipo),
    FOREIGN KEY (id_tipo_2) REFERENCES tipos(id_tipo),
    FOREIGN KEY (id_jogo_introducao) REFERENCES jogos(id_jogo)
);

-- Tabela de Formas Alternativas (Mega Evoluções, Gigantamax, Regionais)
CREATE TABLE pokemon_formas (
    id_forma INT AUTO_INCREMENT PRIMARY KEY,
    id_pokemon INT NOT NULL,
    nome_forma VARCHAR(60) NOT NULL,
    categoria_forma ENUM('Mega Evolução', 'Gigantamax', 'Regional', 'Outra') NOT NULL,
    id_tipo_1 INT NOT NULL,
    id_tipo_2 INT NULL,
    hp INT NOT NULL,
    ataque INT NOT NULL,
    defesa INT NOT NULL,
    ataque_especial INT NOT NULL,
    defesa_especial INT NOT NULL,
    velocidade INT NOT NULL,
    id_habilidade_forma INT NULL,
    id_jogo_introducao INT NOT NULL,
    FOREIGN KEY (id_pokemon) REFERENCES pokemons(id_pokemon),
    FOREIGN KEY (id_tipo_1) REFERENCES tipos(id_tipo),
    FOREIGN KEY (id_tipo_2) REFERENCES tipos(id_tipo),
    FOREIGN KEY (id_habilidade_forma) REFERENCES habilidades(id_habilidade),
    FOREIGN KEY (id_jogo_introducao) REFERENCES jogos(id_jogo)
);

-- Relação N:N entre Pokémon e Habilidades
CREATE TABLE pokemon_habilidades (
    id_pokemon INT NOT NULL,
    id_habilidade INT NOT NULL,
    is_oculta BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (id_pokemon, id_habilidade),
    FOREIGN KEY (id_pokemon) REFERENCES pokemons(id_pokemon),
    FOREIGN KEY (id_habilidade) REFERENCES habilidades(id_habilidade)
);

-- Relação N:N entre Pokémon, Jogos e Descrições da Pokédex
CREATE TABLE pokemon_jogos_info (
    id_pokemon INT NOT NULL,
    id_jogo INT NOT NULL,
    descricao_pokedex TEXT,
    PRIMARY KEY (id_pokemon, id_jogo),
    FOREIGN KEY (id_pokemon) REFERENCES pokemons(id_pokemon),
    FOREIGN KEY (id_jogo) REFERENCES jogos(id_jogo)
);

-- Relação N:N entre Pokémon e Ataques
CREATE TABLE pokemon_ataques (
    id_pokemon INT NOT NULL,
    id_ataque INT NOT NULL,
    metodo_aprendizagem ENUM('Nível', 'TM/HM', 'Ovo', 'Tutor') NOT NULL,
    nivel_aprendizagem INT NULL,
    PRIMARY KEY (id_pokemon, id_ataque, metodo_aprendizagem),
    FOREIGN KEY (id_pokemon) REFERENCES pokemons(id_pokemon),
    FOREIGN KEY (id_ataque) REFERENCES ataques(id_ataque)
);

-- Tabela de Linhas Evolutivas
CREATE TABLE IF NOT EXISTS evolucoes (
    id_evolucao INT AUTO_INCREMENT PRIMARY KEY,
    id_pokemon_origem INT NOT NULL,
    id_pokemon_destino INT NOT NULL,
    metodo VARCHAR(100) NULL,
    FOREIGN KEY (id_pokemon_origem) REFERENCES pokemons(id_pokemon) ON DELETE CASCADE,
    FOREIGN KEY (id_pokemon_destino) REFERENCES pokemons(id_pokemon) ON DELETE CASCADE
);

-- ============================================================================
-- 2. INSERÇÃO DE DADOS BASE (TIPOS, JOGOS E HABILIDADES)
-- ============================================================================

INSERT INTO tipos (id_tipo, nome) VALUES
(1, 'Normal'), (2, 'Fogo'), (3, 'Água'), (4, 'Erva'),
(5, 'Elétrico'), (6, 'Gelo'), (7, 'Lutador'), (8, 'Venenoso'),
(9, 'Terra'), (10, 'Voador'), (11, 'Psíquico'), (12, 'Inseto'),
(13, 'Pedra'), (14, 'Fantasma'), (15, 'Dragão'), (16, 'Noturno'),
(17, 'Aço'), (18, 'Fada');

INSERT INTO jogos (id_jogo, nome, geracao, is_spinoff) VALUES
(1, 'Pokémon Red', 1, FALSE),
(2, 'Pokémon Blue', 1, FALSE),
(3, 'Pokémon Yellow', 1, FALSE),
(4, 'Pokémon X', 6, FALSE),
(5, 'Pokémon Y', 6, FALSE),
(6, 'Pokémon Omega Ruby', 6, FALSE),
(7, 'Pokémon Alpha Sapphire', 6, FALSE),
(8, 'Pokémon Sun', 7, FALSE),
(9, 'Pokémon Moon', 7, FALSE),
(10, 'Pokémon Sword', 8, FALSE),
(11, 'Pokémon Shield', 8, FALSE),
(12, 'Pokémon Legends: Arceus', 8, FALSE),
(13, 'Pokémon Scarlet', 9, FALSE),
(14, 'Pokémon Violet', 9, FALSE);

INSERT INTO habilidades (id_habilidade, nome, descricao) VALUES
(1, 'Overgrow', 'Aumenta o poder dos ataques de tipo Erva quando o HP está baixo.'),
(2, 'Chlorophyll', 'Duplica a Velocidade sob luz solar intensa.'),
(3, 'Thick Fat', 'Reduz para metade o dano recebido de ataques de tipo Fogo e Gelo.'),
(4, 'Blaze', 'Aumenta o poder dos ataques de tipo Fogo quando o HP está baixo.'),
(5, 'Solar Power', 'Aumenta o Ataque Especial sob sol intenso, mas perde HP a cada turno.'),
(6, 'Tough Claws', 'Aumenta o poder dos ataques que fazem contacto físico direto.'),
(7, 'Drought', 'Invoca luz solar intensa ao entrar em batalha.'),
(8, 'Torrent', 'Aumenta o poder dos ataques de tipo Água quando o HP está baixo.'),
(9, 'Rain Dish', 'Recupera gradualmente HP durante a chuva.'),
(10, 'Mega Launcher', 'Aumenta o poder de ataques baseados em pulsos e auras.'),
(11, 'Static', 'Pode paralisar o oponente ao sofrer contacto físico.'),
(12, 'Lightning Rod', 'Atrai todos os ataques elétricos para si e aumenta o Ataque Especial.'),
(13, 'Cursed Body', 'Pode desativar um ataque usado pelo oponente contra este Pokémon.'),
(14, 'Shadow Tag', 'Impede que os Pokémon adversários fujam ou sejam trocados.'),
(15, 'Pressure', 'Faz com que o oponente gaste mais PP ao atacar.'),
(16, 'Steadfast', 'Aumenta a Velocidade sempre que o Pokémon recua (flinch).'),
(17, 'Insomnia', 'Impede que o Pokémon adormeça.'),
(18, 'Sand Stream', 'Invoca uma tempestade de areia ao entrar em batalha.'),
(19, 'Adaptability', 'Aumenta o bónus de ataques do mesmo tipo do Pokémon (STAB).'),
(20, 'Technician', 'Aumenta o poder de ataques mais fracos (poder base até 60).'),
(21, 'No Guard', 'Garante que todos os ataques usados por ou contra este Pokémon acertam.'),
(22, 'Aerilate', 'Transforma ataques de tipo Normal em tipo Voador e aumenta o seu poder.'),
(23, 'Parental Bond', 'Permite que o Pokémon ataque duas vezes no mesmo turno.'),
(24, 'Mold Breaker', 'Permite usar ataques ignorando as habilidades passivas do alvo.'),
(25, 'Shell Armor', 'Protege o Pokémon contra acertos críticos.'),
(26, 'Trace', 'Copia a habilidade passiva do Pokémon adversário ao entrar em batalha.'),
(27, 'Inner Focus', 'Protege o Pokémon contra recuo (flinch) e Intimidate.'),
(28, 'Gluttony', 'Faz o Pokémon comer a Berry equipada mais cedo do que o normal.'),
(29, 'Surge Surfer', 'Duplica a Velocidade do Pokémon em terreno elétrico (Electric Terrain).'),
(30, 'Snow Cloak', 'Aumenta a evasão durante tempestades de neve/granizo.'),
(31, 'Tangling Hair', 'Reduz a Velocidade do atacante ao sofrer contacto físico.'),
(32, 'Pickup', 'Pode apanhar itens usados em batalha ou encontrados após o combate.'),
(33, 'Rock Head', 'Protege o Pokémon contra dano de recuo (recoil).'),
(34, 'Poison Touch', 'Pode envenenar o alvo ao fazer contacto físico.'),
(35, 'Frisk', 'Permite ver o item que o Pokémon adversário está a segurar.'),
(36, 'Pastel Veil', 'Protege o próprio e aliados contra envenenamento.'),
(37, 'Quick Draw', 'Permite ocasionalmente atacar primeiro dentro da sua categoria de prioridade.'),
(38, 'Screen Cleaner', 'Anula os efeitos de Light Screen, Reflect e Aurora Veil ao entrar em batalha.'),
(39, 'Neutralizing Gas', 'Anula os efeitos das habilidades passivas de todos os Pokémon em campo.'),
(40, 'Water Absorb', 'Recupera HP ao ser atingido por ataques de tipo Água.');

-- ============================================================================
-- 3. INSERÇÃO DOS 151 POKÉMON DA 1.ª GERAÇÃO
-- ============================================================================

INSERT INTO pokemons (id_pokemon, nome, id_tipo_1, id_tipo_2, hp, ataque, defesa, ataque_especial, defesa_especial, velocidade, id_jogo_introducao) VALUES
(1, 'Bulbasaur', 4, 8, 45, 49, 49, 65, 65, 45, 1),
(2, 'Ivysaur', 4, 8, 60, 62, 63, 80, 80, 60, 1),
(3, 'Venusaur', 4, 8, 80, 82, 83, 100, 100, 80, 1),
(4, 'Charmander', 2, NULL, 39, 52, 43, 60, 50, 65, 1),
(5, 'Charmeleon', 2, NULL, 58, 64, 58, 80, 65, 80, 1),
(6, 'Charizard', 2, 10, 78, 84, 78, 109, 85, 100, 1),
(7, 'Squirtle', 3, NULL, 44, 48, 65, 50, 64, 43, 1),
(8, 'Wartortle', 3, NULL, 59, 63, 80, 65, 80, 58, 1),
(9, 'Blastoise', 3, NULL, 79, 83, 100, 85, 105, 78, 1),
(10, 'Caterpie', 12, NULL, 45, 30, 35, 20, 20, 45, 1),
(11, 'Metapod', 12, NULL, 50, 20, 55, 25, 25, 30, 1),
(12, 'Butterfree', 12, 10, 60, 45, 50, 90, 80, 70, 1),
(13, 'Weedle', 12, 8, 40, 35, 30, 20, 20, 50, 1),
(14, 'Kakuna', 12, 8, 45, 25, 50, 25, 25, 35, 1),
(15, 'Beedrill', 12, 8, 65, 90, 40, 45, 80, 75, 1),
(16, 'Pidgey', 1, 10, 40, 45, 40, 35, 35, 56, 1),
(17, 'Pidgeotto', 1, 10, 63, 60, 55, 50, 50, 71, 1),
(18, 'Pidgeot', 1, 10, 83, 80, 75, 70, 70, 101, 1),
(19, 'Rattata', 1, NULL, 30, 56, 35, 25, 35, 72, 1),
(20, 'Raticate', 1, NULL, 55, 81, 60, 50, 70, 97, 1),
(21, 'Spearow', 1, 10, 40, 60, 30, 31, 31, 70, 1),
(22, 'Fearow', 1, 10, 65, 90, 65, 61, 61, 100, 1),
(23, 'Ekans', 8, NULL, 35, 60, 44, 40, 54, 55, 1),
(24, 'Arbok', 8, NULL, 60, 95, 69, 65, 79, 80, 1),
(25, 'Pikachu', 5, NULL, 35, 55, 40, 50, 50, 90, 1),
(26, 'Raichu', 5, NULL, 60, 90, 55, 90, 80, 110, 1),
(27, 'Sandshrew', 9, NULL, 50, 75, 85, 20, 30, 40, 1),
(28, 'Sandslash', 9, NULL, 75, 100, 110, 45, 55, 65, 1),
(29, 'Nidoran♀', 8, NULL, 55, 47, 52, 40, 40, 41, 1),
(30, 'Nidorina', 8, NULL, 70, 62, 67, 55, 55, 56, 1),
(31, 'Nidoqueen', 8, 9, 90, 92, 87, 75, 85, 76, 1),
(32, 'Nidoran♂', 8, NULL, 46, 57, 40, 40, 40, 50, 1),
(33, 'Nidorino', 8, NULL, 61, 72, 57, 55, 55, 65, 1),
(34, 'Nidoking', 8, 9, 81, 102, 77, 85, 75, 85, 1),
(35, 'Clefairy', 18, NULL, 70, 45, 48, 60, 65, 35, 1),
(36, 'Clefable', 18, NULL, 95, 70, 73, 95, 90, 60, 1),
(37, 'Vulpix', 2, NULL, 38, 41, 40, 50, 65, 65, 1),
(38, 'Ninetales', 2, NULL, 73, 76, 75, 81, 100, 100, 1),
(39, 'Jigglypuff', 1, 18, 115, 45, 20, 45, 25, 20, 1),
(40, 'Wigglytuff', 1, 18, 140, 70, 45, 85, 50, 45, 1),
(41, 'Zubat', 8, 10, 40, 45, 35, 30, 40, 55, 1),
(42, 'Golbat', 8, 10, 75, 80, 70, 65, 75, 90, 1),
(43, 'Oddish', 4, 8, 45, 50, 55, 75, 65, 30, 1),
(44, 'Gloom', 4, 8, 60, 65, 70, 85, 75, 40, 1),
(45, 'Vileplume', 4, 8, 75, 80, 85, 110, 90, 50, 1),
(46, 'Paras', 12, 4, 35, 70, 55, 45, 55, 25, 1),
(47, 'Parasect', 12, 4, 60, 95, 80, 60, 80, 30, 1),
(48, 'Venonat', 12, 8, 60, 55, 50, 40, 55, 45, 1),
(49, 'Venomoth', 12, 8, 70, 65, 60, 90, 75, 90, 1),
(50, 'Diglett', 9, NULL, 10, 55, 25, 35, 45, 95, 1),
(51, 'Dugtrio', 9, NULL, 35, 100, 50, 50, 70, 120, 1),
(52, 'Meowth', 1, NULL, 40, 45, 35, 40, 40, 90, 1),
(53, 'Persian', 1, NULL, 65, 70, 60, 65, 65, 115, 1),
(54, 'Psyduck', 3, NULL, 50, 52, 48, 65, 50, 55, 1),
(55, 'Golduck', 3, NULL, 80, 82, 78, 95, 80, 85, 1),
(56, 'Mankey', 7, NULL, 40, 80, 35, 35, 45, 70, 1),
(57, 'Primeape', 7, NULL, 65, 105, 60, 60, 70, 95, 1),
(58, 'Growlithe', 2, NULL, 55, 70, 45, 70, 50, 60, 1),
(59, 'Arcanine', 2, NULL, 90, 110, 80, 100, 80, 95, 1),
(60, 'Poliwag', 3, NULL, 40, 50, 40, 40, 40, 90, 1),
(61, 'Poliwhirl', 3, NULL, 65, 65, 65, 50, 50, 90, 1),
(62, 'Poliwrath', 3, 7, 90, 95, 95, 70, 90, 70, 1),
(63, 'Abra', 11, NULL, 25, 20, 15, 105, 55, 90, 1),
(64, 'Kadabra', 11, NULL, 40, 35, 30, 120, 70, 105, 1),
(65, 'Alakazam', 11, NULL, 55, 50, 45, 135, 95, 120, 1),
(66, 'Machop', 7, NULL, 70, 80, 50, 35, 35, 35, 1),
(67, 'Machoke', 7, NULL, 80, 100, 70, 50, 60, 45, 1),
(68, 'Machamp', 7, NULL, 90, 130, 80, 65, 85, 55, 1),
(69, 'Bellsprout', 4, 8, 50, 75, 35, 70, 30, 40, 1),
(70, 'Weepinbell', 4, 8, 65, 90, 50, 85, 45, 55, 1),
(71, 'Victreebel', 4, 8, 80, 105, 65, 100, 70, 70, 1),
(72, 'Tentacool', 3, 8, 40, 40, 35, 50, 100, 70, 1),
(73, 'Tentacruel', 3, 8, 80, 70, 65, 80, 120, 100, 1),
(74, 'Geodude', 13, 9, 40, 80, 100, 30, 30, 20, 1),
(75, 'Graveler', 13, 9, 55, 95, 115, 45, 45, 35, 1),
(76, 'Golem', 13, 9, 80, 120, 130, 55, 65, 45, 1),
(77, 'Ponyta', 2, NULL, 50, 85, 55, 65, 65, 90, 1),
(78, 'Rapidash', 2, NULL, 65, 100, 70, 80, 80, 105, 1),
(79, 'Slowpoke', 3, 11, 90, 65, 65, 40, 40, 15, 1),
(80, 'Slowbro', 3, 11, 95, 75, 110, 100, 80, 30, 1),
(81, 'Magnemite', 5, 17, 25, 35, 70, 95, 55, 45, 1),
(82, 'Magneton', 5, 17, 50, 60, 95, 120, 70, 70, 1),
(83, 'Farfetch''d', 1, 10, 52, 90, 55, 58, 62, 60, 1),
(84, 'Doduo', 1, 10, 35, 85, 45, 35, 35, 75, 1),
(85, 'Dodrio', 1, 10, 60, 110, 70, 60, 60, 110, 1),
(86, 'Seel', 3, NULL, 65, 45, 55, 45, 70, 45, 1),
(87, 'Dewgong', 3, 6, 90, 70, 80, 70, 95, 70, 1),
(88, 'Grimer', 8, NULL, 80, 80, 50, 40, 50, 25, 1),
(89, 'Muk', 8, NULL, 105, 105, 75, 65, 100, 50, 1),
(90, 'Shellder', 3, NULL, 30, 65, 100, 45, 25, 40, 1),
(91, 'Cloyster', 3, 6, 50, 95, 180, 85, 45, 70, 1),
(92, 'Gastly', 14, 8, 30, 35, 30, 100, 35, 80, 1),
(93, 'Haunter', 14, 8, 45, 50, 45, 115, 55, 95, 1),
(94, 'Gengar', 14, 8, 60, 65, 60, 130, 75, 110, 1),
(95, 'Onix', 13, 9, 35, 45, 160, 30, 45, 70, 1),
(96, 'Drowzee', 11, NULL, 60, 48, 45, 43, 90, 42, 1),
(97, 'Hypno', 11, NULL, 85, 73, 70, 73, 115, 67, 1),
(98, 'Krabby', 3, NULL, 30, 105, 90, 25, 25, 50, 1),
(99, 'Kingler', 3, NULL, 55, 130, 115, 50, 50, 75, 1),
(100, 'Voltorb', 5, NULL, 40, 30, 50, 55, 55, 100, 1),
(101, 'Electrode', 5, NULL, 60, 50, 70, 80, 80, 150, 1),
(102, 'Exeggcute', 4, 11, 60, 40, 80, 60, 45, 40, 1),
(103, 'Exeggutor', 4, 11, 95, 95, 85, 125, 75, 55, 1),
(104, 'Cubone', 9, NULL, 50, 50, 95, 40, 50, 35, 1),
(105, 'Marowak', 9, NULL, 60, 80, 110, 50, 80, 45, 1),
(106, 'Hitmonlee', 7, NULL, 50, 120, 53, 35, 110, 87, 1),
(107, 'Hitmonchan', 7, NULL, 50, 105, 79, 35, 110, 76, 1),
(108, 'Lickitung', 1, NULL, 90, 55, 75, 60, 75, 30, 1),
(109, 'Koffing', 8, NULL, 40, 65, 95, 60, 45, 35, 1),
(110, 'Weezing', 8, NULL, 65, 90, 120, 85, 70, 60, 1),
(111, 'Rhyhorn', 9, 13, 80, 85, 95, 30, 30, 25, 1),
(112, 'Rhydon', 9, 13, 105, 130, 120, 45, 45, 40, 1),
(113, 'Chansey', 1, NULL, 250, 5, 5, 35, 105, 50, 1),
(114, 'Tangela', 4, NULL, 65, 55, 115, 100, 40, 60, 1),
(115, 'Kangaskhan', 1, NULL, 105, 95, 80, 40, 80, 90, 1),
(116, 'Horsea', 3, NULL, 30, 40, 70, 70, 25, 60, 1),
(117, 'Seadra', 3, NULL, 55, 65, 95, 95, 45, 85, 1),
(118, 'Goldeen', 3, NULL, 45, 67, 60, 35, 50, 63, 1),
(119, 'Seaking', 3, NULL, 80, 92, 65, 65, 80, 68, 1),
(120, 'Staryu', 3, NULL, 30, 45, 55, 70, 55, 85, 1),
(121, 'Starmie', 3, 11, 60, 75, 85, 100, 85, 115, 1),
(122, 'Mr. Mime', 11, 18, 40, 45, 65, 100, 120, 90, 1),
(123, 'Scyther', 12, 10, 70, 110, 80, 55, 80, 105, 1),
(124, 'Jynx', 6, 11, 65, 50, 35, 115, 95, 95, 1),
(125, 'Electabuzz', 5, NULL, 65, 83, 57, 95, 85, 105, 1),
(126, 'Magmar', 2, NULL, 65, 95, 57, 100, 85, 93, 1),
(127, 'Pinsir', 12, NULL, 65, 125, 100, 55, 70, 85, 1),
(128, 'Tauros', 1, NULL, 75, 100, 95, 40, 70, 110, 1),
(129, 'Magikarp', 3, NULL, 20, 10, 55, 15, 20, 80, 1),
(130, 'Gyarados', 3, 10, 95, 125, 79, 60, 100, 81, 1),
(131, 'Lapras', 3, 6, 130, 85, 80, 85, 95, 60, 1),
(132, 'Ditto', 1, NULL, 48, 48, 48, 48, 48, 48, 1),
(133, 'Eevee', 1, NULL, 55, 55, 50, 45, 65, 55, 1),
(134, 'Vaporeon', 3, NULL, 130, 65, 60, 110, 95, 65, 1),
(135, 'Jolteon', 5, NULL, 65, 65, 60, 110, 95, 130, 1),
(136, 'Flareon', 2, NULL, 65, 130, 60, 95, 110, 65, 1),
(137, 'Porygon', 1, NULL, 65, 60, 70, 85, 75, 40, 1),
(138, 'Omanyte', 13, 3, 35, 40, 100, 90, 55, 35, 1),
(139, 'Omastar', 13, 3, 70, 60, 125, 115, 70, 55, 1),
(140, 'Kabuto', 13, 3, 30, 80, 90, 55, 45, 55, 1),
(141, 'Kabutops', 13, 3, 60, 115, 105, 65, 70, 80, 1),
(142, 'Aerodactyl', 13, 10, 80, 105, 65, 60, 75, 130, 1),
(143, 'Snorlax', 1, NULL, 160, 110, 65, 65, 110, 30, 1),
(144, 'Articuno', 6, 10, 90, 85, 100, 95, 125, 85, 1),
(145, 'Zapdos', 5, 10, 90, 90, 85, 125, 90, 100, 1),
(146, 'Moltres', 2, 10, 90, 100, 90, 125, 85, 90, 1),
(147, 'Dratini', 15, NULL, 41, 64, 45, 50, 50, 50, 1),
(148, 'Dragonair', 15, NULL, 61, 84, 65, 70, 70, 70, 1),
(149, 'Dragonite', 15, 10, 91, 134, 95, 100, 100, 80, 1),
(150, 'Mewtwo', 11, NULL, 106, 110, 90, 154, 90, 130, 1),
(151, 'Mew', 11, NULL, 100, 100, 100, 100, 100, 100, 1);

-- ============================================================================
-- 4. FORMAS ALTERNATIVAS DA GERAÇÃO 1 (MEGA, GIGANTAMAX E REGIONAIS)
-- ============================================================================

INSERT INTO pokemon_formas (id_pokemon, nome_forma, categoria_forma, id_tipo_1, id_tipo_2, hp, ataque, defesa, ataque_especial, defesa_especial, velocidade, id_habilidade_forma, id_jogo_introducao) VALUES
-- Mega Evoluções (15)
(3, 'Mega Venusaur', 'Mega Evolução', 4, 8, 80, 100, 123, 122, 120, 80, 3, 4),
(6, 'Mega Charizard X', 'Mega Evolução', 2, 15, 78, 130, 111, 130, 85, 100, 6, 4),
(6, 'Mega Charizard Y', 'Mega Evolução', 2, 10, 78, 104, 78, 159, 115, 100, 7, 4),
(9, 'Mega Blastoise', 'Mega Evolução', 3, NULL, 79, 103, 120, 135, 115, 78, 10, 4),
(15, 'Mega Beedrill', 'Mega Evolução', 12, 8, 65, 150, 40, 15, 80, 145, 19, 6),
(18, 'Mega Pidgeot', 'Mega Evolução', 1, 10, 83, 80, 80, 135, 80, 121, 21, 6),
(65, 'Mega Alakazam', 'Mega Evolução', 11, NULL, 55, 50, 65, 175, 105, 150, 26, 4),
(80, 'Mega Slowbro', 'Mega Evolução', 3, 11, 95, 75, 180, 130, 80, 30, 25, 6),
(94, 'Mega Gengar', 'Mega Evolução', 14, 8, 60, 65, 80, 170, 95, 130, 14, 4),
(115, 'Mega Kangaskhan', 'Mega Evolução', 1, NULL, 105, 125, 100, 60, 100, 100, 23, 4),
(127, 'Mega Pinsir', 'Mega Evolução', 12, 10, 65, 155, 120, 65, 90, 105, 22, 4),
(130, 'Mega Gyarados', 'Mega Evolução', 3, 16, 95, 155, 109, 70, 130, 81, 24, 4),
(142, 'Mega Aerodactyl', 'Mega Evolução', 13, 10, 80, 135, 85, 70, 95, 150, 6, 4),
(150, 'Mega Mewtwo X', 'Mega Evolução', 11, 7, 106, 190, 100, 154, 100, 130, 16, 4),
(150, 'Mega Mewtwo Y', 'Mega Evolução', 11, NULL, 106, 150, 70, 194, 120, 140, 17, 4),

-- Formas Gigantamax (12)
(3, 'Venusaur Gigantamax', 'Gigantamax', 4, 8, 80, 82, 83, 100, 100, 80, 1, 10),
(6, 'Charizard Gigantamax', 'Gigantamax', 2, 10, 78, 84, 78, 109, 85, 100, 4, 10),
(9, 'Blastoise Gigantamax', 'Gigantamax', 3, NULL, 79, 83, 100, 85, 105, 78, 8, 10),
(12, 'Butterfree Gigantamax', 'Gigantamax', 12, 10, 60, 45, 50, 90, 80, 70, NULL, 10),
(25, 'Pikachu Gigantamax', 'Gigantamax', 5, NULL, 35, 55, 40, 50, 50, 90, 11, 10),
(52, 'Meowth Gigantamax', 'Gigantamax', 1, NULL, 40, 45, 35, 40, 40, 90, NULL, 10),
(68, 'Machamp Gigantamax', 'Gigantamax', 7, NULL, 90, 130, 80, 65, 85, 55, NULL, 10),
(94, 'Gengar Gigantamax', 'Gigantamax', 14, 8, 60, 65, 60, 130, 75, 110, 13, 10),
(99, 'Kingler Gigantamax', 'Gigantamax', 3, NULL, 55, 130, 115, 50, 50, 75, NULL, 10),
(131, 'Lapras Gigantamax', 'Gigantamax', 3, 6, 130, 85, 80, 85, 95, 60, NULL, 10),
(133, 'Eevee Gigantamax', 'Gigantamax', 1, NULL, 55, 55, 50, 45, 65, 55, NULL, 10),
(143, 'Snorlax Gigantamax', 'Gigantamax', 1, NULL, 160, 110, 65, 65, 110, 30, NULL, 10),

-- Formas Regionais de Alola (18)
(19, 'Alolan Rattata', 'Regional', 16, 1, 30, 56, 35, 25, 35, 72, 28, 8),
(20, 'Alolan Raticate', 'Regional', 16, 1, 75, 71, 70, 40, 80, 77, 28, 8),
(26, 'Alolan Raichu', 'Regional', 5, 11, 60, 85, 50, 95, 85, 110, 29, 8),
(27, 'Alolan Sandshrew', 'Regional', 6, 17, 50, 75, 90, 10, 35, 40, 30, 8),
(28, 'Alolan Sandslash', 'Regional', 6, 17, 75, 100, 120, 25, 65, 65, 30, 8),
(37, 'Alolan Vulpix', 'Regional', 6, NULL, 38, 41, 40, 50, 65, 65, 30, 8),
(38, 'Alolan Ninetales', 'Regional', 6, 18, 73, 67, 75, 81, 100, 109, 30, 8),
(50, 'Alolan Diglett', 'Regional', 9, 17, 10, 55, 30, 35, 45, 90, 31, 8),
(51, 'Alolan Dugtrio', 'Regional', 9, 17, 35, 100, 60, 50, 70, 110, 31, 8),
(52, 'Alolan Meowth', 'Regional', 16, NULL, 40, 35, 35, 50, 40, 90, 32, 8),
(53, 'Alolan Persian', 'Regional', 16, NULL, 65, 60, 60, 75, 65, 115, 20, 8),
(74, 'Alolan Geodude', 'Regional', 13, 5, 40, 80, 100, 30, 30, 20, 33, 8),
(75, 'Alolan Graveler', 'Regional', 13, 5, 55, 95, 115, 45, 45, 35, 33, 8),
(76, 'Alolan Golem', 'Regional', 13, 5, 80, 120, 130, 55, 65, 45, 33, 8),
(88, 'Alolan Grimer', 'Regional', 8, 16, 80, 80, 50, 40, 50, 25, 34, 8),
(89, 'Alolan Muk', 'Regional', 8, 16, 105, 105, 75, 65, 100, 50, 34, 8),
(103, 'Alolan Exeggutor', 'Regional', 4, 15, 95, 105, 85, 125, 75, 45, 35, 8),
(105, 'Alolan Marowak', 'Regional', 2, 14, 60, 80, 110, 50, 80, 45, 13, 8),

-- Formas Regionais de Galar (11)
(52, 'Galarian Meowth', 'Regional', 17, NULL, 50, 65, 55, 40, 40, 40, 32, 10),
(77, 'Galarian Ponyta', 'Regional', 11, NULL, 50, 85, 55, 65, 65, 90, 36, 10),
(78, 'Galarian Rapidash', 'Regional', 11, 18, 65, 100, 70, 80, 80, 105, 36, 10),
(79, 'Galarian Slowpoke', 'Regional', 11, NULL, 90, 65, 65, 40, 40, 15, 28, 10),
(80, 'Galarian Slowbro', 'Regional', 8, 11, 95, 100, 95, 100, 70, 30, 37, 10),
(83, 'Galarian Farfetch''d', 'Regional', 7, NULL, 52, 95, 55, 58, 62, 55, 16, 10),
(110, 'Galarian Weezing', 'Regional', 8, 18, 65, 90, 120, 85, 70, 60, 39, 10),
(122, 'Galarian Mr. Mime', 'Regional', 6, 11, 50, 65, 65, 90, 90, 100, 38, 10),
(144, 'Galarian Articuno', 'Regional', 11, 10, 90, 85, 85, 125, 100, 95, NULL, 10),
(145, 'Galarian Zapdos', 'Regional', 7, 10, 90, 125, 90, 85, 90, 100, NULL, 10),
(146, 'Galarian Moltres', 'Regional', 16, 10, 90, 85, 90, 100, 125, 90, NULL, 10),

-- Formas Regionais de Hisui (4)
(58, 'Hisuian Growlithe', 'Regional', 2, 13, 60, 75, 45, 65, 50, 55, 33, 12),
(59, 'Hisuian Arcanine', 'Regional', 2, 13, 95, 115, 80, 95, 80, 90, 33, 12),
(100, 'Hisuian Voltorb', 'Regional', 5, 4, 40, 30, 50, 55, 55, 100, NULL, 12),
(101, 'Hisuian Electrode', 'Regional', 5, 4, 60, 50, 70, 80, 80, 150, NULL, 12),

-- Formas Regionais de Paldea (4)
(128, 'Paldean Tauros (Combat)', 'Regional', 7, NULL, 75, 110, 105, 30, 70, 100, NULL, 13),
(128, 'Paldean Tauros (Blaze)', 'Regional', 7, 2, 75, 110, 105, 30, 70, 100, NULL, 13),
(128, 'Paldean Tauros (Aqua)', 'Regional', 7, 3, 75, 110, 105, 30, 70, 100, 40, 13);

-- ============================================================================
-- 5. DADOS DE TESTE (ATAQUES, HABILIDADES E DESCRIÇÕES POKÉDEX)
-- ============================================================================

INSERT INTO ataques (id_ataque, nome, id_tipo, categoria, poder, precisao, pp, descricao) VALUES
(1, 'Tackle', 1, 'Físico', 40, 100, 35, 'Um ataque físico onde o utilizador investe com o corpo todo.'),
(2, 'Vine Whip', 4, 'Físico', 45, 100, 25, 'Golpeia o alvo com vinhas finas como chicotes.'),
(3, 'Razor Leaf', 4, 'Físico', 55, 95, 25, 'Lança folhas afiadas com alta probabilidade de acerto crítico.'),
(4, 'Scratch', 1, 'Físico', 40, 100, 35, 'Arranha o alvo com garras duras e afiadas.'),
(5, 'Ember', 2, 'Especial', 40, 100, 25, 'Ataca o alvo com pequenas chamas; pode causar queimadura.'),
(6, 'Flamethrower', 2, 'Especial', 90, 100, 15, 'Dispara uma rajada intensa de fogo; pode queimar o alvo.'),
(7, 'Water Gun', 3, 'Especial', 40, 100, 25, 'Dispara um jato de água para atingir o alvo.'),
(8, 'Hydro Pump', 3, 'Especial', 110, 80, 5, 'Dispara um volume massivo de água sob alta pressão.'),
(9, 'Thunder Shock', 5, 'Especial', 40, 100, 30, 'Uma descarga elétrica que pode paralisar o alvo.'),
(10, 'Thunderbolt', 5, 'Especial', 90, 100, 15, 'Um raio elétrico forte que pode deixar o alvo paralisado.'),
(11, 'Shadow Ball', 14, 'Especial', 80, 100, 15, 'Lança uma esfera sombria que pode baixar a Defesa Especial do alvo.'),
(12, 'Psystrike', 11, 'Especial', 100, 100, 10, 'Materializa ondas psíquicas que causam dano físico ao alvo.');

INSERT INTO pokemon_habilidades (id_pokemon, id_habilidade, is_oculta) VALUES
(1, 1, FALSE), (1, 2, TRUE),
(4, 4, FALSE), (4, 5, TRUE),
(6, 4, FALSE), (6, 5, TRUE),
(7, 8, FALSE), (7, 9, TRUE),
(25, 11, FALSE), (25, 12, TRUE),
(94, 13, FALSE),
(150, 15, FALSE);

INSERT INTO pokemon_ataques (id_pokemon, id_ataque, metodo_aprendizagem, nivel_aprendizagem) VALUES
(1, 1, 'Nível', 1), (1, 2, 'Nível', 3), (1, 3, 'Nível', 12),
(4, 4, 'Nível', 1), (4, 5, 'Nível', 4), (4, 6, 'Nível', 24),
(6, 6, 'Nível', 30),
(7, 1, 'Nível', 1), (7, 7, 'Nível', 3), (7, 8, 'Nível', 33),
(25, 9, 'Nível', 1), (25, 10, 'Nível', 36),
(94, 11, 'Nível', 33),
(150, 12, 'Nível', 70);

INSERT INTO pokemon_jogos_info (id_pokemon, id_jogo, descricao_pokedex) VALUES
(1, 1, 'Uma estranha semente foi plantada nas suas costas ao nascer. A planta brota e cresce com este Pokémon.'),
(4, 1, 'Prefere lugares quentes. Quando chove, diz-se que sai vapor da ponta da sua cauda.'),
(6, 1, 'Cospe fogo tão quente que derrete pedregulhos. Pode causar incêndios florestais sem querer.'),
(7, 1, 'Após o nascimento, as suas costas incham e endurecem formando uma carapaça. Esguicha espuma pela boca.'),
(25, 1, 'Quando vários destes Pokémon se reúnem, a sua eletricidade pode acumular-se e causar tempestades de raios.'),
(25, 3, 'Mantém a cauda erguida para vigiar os arredores. Se puxares a cauda, ele tentará morder-te.'),
(94, 1, 'Sob a lua cheia, este Pokémon gosta de imitar as sombras das pessoas e rir-se do medo delas.'),
(150, 1, 'Foi criado por um cientista após anos de experiências horríveis de manipulação genética e engenharia de ADN.');

-- ============================================================================
-- 6. LINHAS EVOLUTIVAS DA 1.ª GERAÇÃO (69 REGISTOS)
-- ============================================================================

INSERT INTO evolucoes (id_pokemon_origem, id_pokemon_destino, metodo) VALUES
-- Bulbasaur -> Ivysaur -> Venusaur
(1, 2, 'Nível 16'),
(2, 3, 'Nível 32'),

-- Charmander -> Charmeleon -> Charizard
(4, 5, 'Nível 16'),
(5, 6, 'Nível 36'),

-- Squirtle -> Wartortle -> Blastoise
(7, 8, 'Nível 16'),
(8, 9, 'Nível 36'),

-- Caterpie -> Metapod -> Butterfree
(10, 11, 'Nível 7'),
(11, 12, 'Nível 10'),

-- Weedle -> Kakuna -> Beedrill
(13, 14, 'Nível 7'),
(14, 15, 'Nível 10'),

-- Pidgey -> Pidgeotto -> Pidgeot
(16, 17, 'Nível 18'),
(17, 18, 'Nível 36'),

-- Rattata -> Raticate
(19, 20, 'Nível 20'),

-- Spearow -> Fearow
(21, 22, 'Nível 20'),

-- Ekans -> Arbok
(23, 24, 'Nível 22'),

-- Pikachu -> Raichu
(25, 26, 'Pedra de Trovão'),

-- Sandshrew -> Sandslash
(27, 28, 'Nível 22'),

-- Nidoran♀ -> Nidorina -> Nidoqueen
(29, 30, 'Nível 16'),
(30, 31, 'Pedra da Lua'),

-- Nidoran♂ -> Nidorino -> Nidoking
(32, 33, 'Nível 16'),
(33, 34, 'Pedra da Lua'),

-- Clefairy -> Clefable
(35, 36, 'Pedra da Lua'),

-- Vulpix -> Ninetales
(37, 38, 'Pedra de Fogo'),

-- Jigglypuff -> Wigglytuff
(39, 40, 'Pedra da Lua'),

-- Zubat -> Golbat
(41, 42, 'Nível 22'),

-- Oddish -> Gloom -> Vileplume
(43, 44, 'Nível 21'),
(44, 45, 'Pedra Folha'),

-- Paras -> Parasect
(46, 47, 'Nível 24'),

-- Venonat -> Venomoth
(48, 49, 'Nível 31'),

-- Diglett -> Dugtrio
(50, 51, 'Nível 26'),

-- Meowth -> Persian
(52, 53, 'Nível 28'),

-- Psyduck -> Golduck
(54, 55, 'Nível 33'),

-- Mankey -> Primeape
(56, 57, 'Nível 28'),

-- Growlithe -> Arcanine
(58, 59, 'Pedra de Fogo'),

-- Poliwag -> Poliwhirl -> Poliwrath
(60, 61, 'Nível 25'),
(61, 62, 'Pedra de Água'),

-- Abra -> Kadabra -> Alakazam
(63, 64, 'Nível 16'),
(64, 65, 'Troca'),

-- Machop -> Machoke -> Machamp
(66, 67, 'Nível 28'),
(67, 68, 'Troca'),

-- Bellsprout -> Weepinbell -> Victreebel
(69, 70, 'Nível 21'),
(70, 71, 'Pedra Folha'),

-- Tentacool -> Tentacruel
(72, 73, 'Nível 30'),

-- Geodude -> Graveler -> Golem
(74, 75, 'Nível 25'),
(75, 76, 'Troca'),

-- Ponyta -> Rapidash
(77, 78, 'Nível 40'),

-- Slowpoke -> Slowbro
(79, 80, 'Nível 37'),

-- Magnemite -> Magneton
(81, 82, 'Nível 30'),

-- Doduo -> Dodrio
(84, 85, 'Nível 31'),

-- Seel -> Dewgong
(86, 87, 'Nível 34'),

-- Grimer -> Muk
(88, 89, 'Nível 38'),

-- Shellder -> Cloyster
(90, 91, 'Pedra de Água'),

-- Gastly -> Haunter -> Gengar
(92, 93, 'Nível 25'),
(93, 94, 'Troca'),

-- Drowzee -> Hypno
(96, 97, 'Nível 26'),

-- Krabby -> Kingler
(98, 99, 'Nível 28'),

-- Voltorb -> Electrode
(100, 101, 'Nível 30'),

-- Exeggcute -> Exeggutor
(102, 103, 'Pedra Folha'),

-- Cubone -> Marowak
(104, 105, 'Nível 28'),

-- Koffing -> Weezing
(109, 110, 'Nível 35'),

-- Rhyhorn -> Rhydon
(111, 112, 'Nível 42'),

-- Horsea -> Seadra
(116, 117, 'Nível 32'),

-- Goldeen -> Seaking
(118, 119, 'Nível 33'),

-- Staryu -> Starmie
(120, 121, 'Pedra de Água'),

-- Magikarp -> Gyarados
(129, 130, 'Nível 20'),

-- Eevee -> Vaporeon / Jolteon / Flareon
(133, 134, 'Pedra de Água'),
(133, 135, 'Pedra de Trovão'),
(133, 136, 'Pedra de Fogo'),

-- Omanyte -> Omastar
(138, 139, 'Nível 40'),

-- Kabuto -> Kabutops
(140, 141, 'Nível 40'),

-- Dratini -> Dragonair -> Dragonite
(147, 148, 'Nível 30'),
(148, 149, 'Nível 55');