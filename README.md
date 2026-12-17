# Pokédex Online
**PAP 2027 – TGPSI, Escola Secundária de Vergílio Ferreira**  
Aluno: Nuno José Patrício Agoas de Monte Cassamá · Turma 12.º 13.ª · N.º 18  
Professor orientador: Jorge Silva

## Descrição
O meu projeto vai ser um site onde será possível ver a informação sobre vários pokémons através de qualquer jogo em que eles estão presentes (stats, os ataques que conhecem, habilidades passivas, os sprites que têm através de cada jogo, as descrições que têm), vai ser possível pesquisar por eles só com o nome mas também a filtrar por tipo (exemplo: o pikachu é do tipo elétrico) ataques que sabem, o jogo onde foram introduzidos ou outros jogos em que aparecem. No mínimo eu vou ter a informação dos 151 pokémons da primeira geração mas se for possível eu irei adicionar os pokémons dos jogos futuros e até os dos spin-offs.

## Objetivos
- Acesso fácil à informação sobre os pokémons
- Facilitar encontrar um ou vários Pokémon específicos com base nos detalhes necessários
- Centralizar e comparar estatísticas, ataques, habilidades e formas alternativas (Mega Evoluções e Gigantamax) ao longo de diferentes jogos

## Funcionalidades
### Núcleo mínimo (obrigatório)
- [x] Listagem no mínimo dos 151 Pokémon da 1.ª geração com tipos e *base stats*
- [x] Pesquisa dinâmica por nome e filtragem por tipo
- [ ] Filtragem por ataques aprendidos e por jogo de introdução/aparição
- [ ] Página de detalhes de cada Pokémon (ataques, habilidades passivas, descrições por jogo e formas Mega Evolução /Formas Regionais/ Gigantamax)

### Extras (se houver tempo)
- [ ] Adição de Pokémon de gerações posteriores e jogos *spin-off*
- [ ] Curiosidades sobre a inspiração do design de cada Pokémon
- [ ] Integração de sprites por jogo e painel de administração para gestão de dados

## Tecnologias
| Camada | Tecnologia |
| --- | --- |
| Interface |HTML5, CSS3, JavaScript e **Bootstrap 5.3** |
| Servidor | PHP 8+ (PDO), Bootstrap |
| Base de dados | MySQL / MariaDB |
| Outras | XAMPP / Laragon, phpMyAdmin, Git & GitHub |

## Base de dados (tabelas previstas)
- `pokemons` (dados principais dos Pokémon e *base stats*)
- `tipos` (tipos elementais: Fogo, Água, Elétrico, etc.)
- `jogos` (jogos principais e *spin-offs* por geração)
- `habilidades` (habilidades passivas e ocultas)
- `ataques` (golpes, categoria, poder, precisão e PP)
- `pokemon_formas` (Mega Evoluções, formas Gigantamax e regionais)
- `pokemon_habilidades` (ligação entre Pokémon e habilidades)
- `pokemon_jogos_info` (descrições da Pokédex por jogo)
- `pokemon_ataques` (ataques aprendidos por cada Pokémon e método/nível)

## Planeamento
| Fase | Período | Estado |
| --- | --- | --- |
| Análise e modelação da base de dados | nov 2026 | Concluído mas poderá receber alterações|
| Desenvolvimento do núcleo mínimo | dez 2026 – mar 2027 | Em curso |
| Testes e correções | abr 2027 | Por fazer |
| Relatório e apresentação | mai 2027 – jun 2027 | Por fazer |

## Registo de progresso
- 11/12/2026 – Criação do repositório, estruturação da base de dados MySQL (151 Pokémon da Geração 1, Mega Evoluções e Gigantamax) e ligação inicial em PHP (`conexao.php` e `index.php`).
