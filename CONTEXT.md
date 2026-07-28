# Contexto do Projeto: Treino Mais

## Visão Geral

**Nome:** `treino_mais` (Treino Mais)
**Versão:** 1.0.0+1
**Descrição:** App de treinos e gamificação - Combina rastreamento de treinos fitness com mecânicas de jogo estilo RPG para motivar o usuário a exercitar-se consistentemente.

---

## Stack Tecnológica

| Categoria | Pacotes |
|---|---|
| **Flutter/Dart SDK** | SDK `^3.12.2` (Dart 3.x recente) |
| **Firebase** | `firebase_core ^3.12.1`, `firebase_auth ^5.5.1`, `cloud_firestore ^5.6.5` |
| **State Management** | `flutter_riverpod ^2.6.1` |
| **Navegação** | `go_router ^14.8.1` |
| **Armazenamento Local** | `hive ^2.2.3`, `hive_flutter ^1.1.0` |
| **UI/Gráficos** | `cached_network_image`, `flutter_svg`, `fl_chart ^0.70.2` |
| **Mídia** | `image_picker`, `screenshot ^3.0.0`, `audioplayers ^6.1.0` |
| **Compartilhamento** | `share_plus ^10.1.4` |
| **Notificações** | `flutter_local_notifications ^18.0.1` |
| **Utilitários** | `uuid ^4.5.1`, `intl ^0.20.2`, `path_provider ^2.1.5` |
| **Dev Dependencies** | `flutter_lints ^6.0.0`, `flutter_launcher_icons ^0.14.3` |

---

## Estrutura de Diretórios

```
D:\TreinoMais-Flutter\
├── android/                          # Arquivos de plataforma Android
├── assets/
│   ├── exercicios.json               # ~8600 linhas de exercícios embutidos com imagens
│   ├── icon.png                      # Ícone do app
│   └── sounds/                       # 5 arquivos WAV para sons de descanso
│       ├── beep_digital.wav
│       ├── bell_ding.wav
│       ├── notification_gentle.wav
│       ├── pop_click.wav
│       └── soft_chime.wav
├── lib/
│   ├── main.dart                     # Ponto de entrada do app
│   ├── app/
│   │   ├── router.dart               # Definições de rotas GoRouter
│   │   └── theme.dart                # AppColors + AppTheme (tema dinâmico)
│   ├── data/
│   │   └── treinos_predefinidos.dart  # 4 templates de treino pré-definidos (Peito+Tríceps, Costas+Bíceps, Pernas, Ombros+Abdômen)
│   ├── engine/                       # Lógica de negócio pura (sem dependência de UI)
│   │   ├── gamification_engine.dart  # Cálculo de PE, streak, XP, level-up, atributos
│   │   ├── battle_engine.dart        # Simulação de batalha baseada em turnos
│   │   ├── missions_engine.dart      # Geração de missões, progresso, resetes
│   │   ├── store_engine.dart         # Compras na loja, ativação/expiração de power-ups
│   │   └── stats_engine.dart         # Cálculos de evolução de exercício, frequência semanal, resumo de período
│   ├── features/                     # Organização de telas por feature
│   │   ├── auth/                     # login_screen.dart, register_screen.dart
│   │   ├── home/                     # home_screen.dart, mapa_screen.dart, compartilhar_screen.dart
│   │   ├── treinos/                  # 11 telas: treinos, criar, selecionar, executar, resumo, detalhe, historico, iniciar, concluidos, graficos, treino_predefinido
│   │   ├── exercicios/               # exercicios_screen, exercicio_detalhe, criar_exercicio
│   │   ├── agua/                     # agua_screen, agua_config_screen, agua_historico_screen
│   │   ├── cardio/                   # cardio_screen, adicionar_cardio_screen
│   │   ├── medidas/                  # medidas_screen
│   │   ├── perfil/                   # perfil_screen
│   │   ├── gamification/             # missoes_screen, batalha_screen, progressao_screen
│   │   ├── loja/                     # loja_screen (shop)
│   │   ├── compartilhar/             # (vazio)
│   │   ├── historico/                # (vazio)
│   │   └── configuracoes/            # configuracoes_screen (settings)
│   ├── models/                       # Modelos de dados (todos com serialização JSON)
│   │   ├── treino.dart               # Exercicio, Serie, ExercicioTreino, Treino, TreinoCompleto, etc.
│   │   ├── perfil.dart               # PerfilUsuario, MedidaCorporal, CardioEntry, Agua models
│   │   ├── gamification.dart         # Personagem, Atributos, ResultadoTreino
│   │   ├── battle.dart               # Inimigo, Bioma, TurnoBatalha, ResultadoBatalha
│   │   ├── missions.dart             # Missao, EstadoMissoes
│   │   └── store.dart                # ItemLoja, Inventario, PowerUpAtivo, catalogoItens
│   ├── providers/                    # State management Riverpod
│   │   ├── auth_provider.dart
│   │   ├── treinos_provider.dart
│   │   ├── exercicios_provider.dart
│   │   ├── gamification_provider.dart
│   │   ├── battle_provider.dart
│   │   ├── missions_provider.dart
│   │   ├── store_provider.dart
│   │   ├── medidas_provider.dart
│   │   ├── agua_provider.dart
│   │   ├── cardio_provider.dart
│   │   └── theme_provider.dart
│   ├── services/                     # Serviços de backend/infraestrutura
│   │   ├── auth_service.dart         # Wrapper do Firebase Auth
│   │   ├── firestore_service.dart    # CRUD Firestore (usuários, treinos, histórico, etc.)
│   │   ├── storage_service.dart      # Armazenamento local Hive (12 boxes)
│   │   ├── cloud_sync.dart           # Sincronização offline-first: Hive <-> Firestore
│   │   ├── theme_service.dart        # 6 configurações de tema
│   │   ├── sound_service.dart        # Singleton de áudio para sons de descanso
│   │   └── notification_service.dart  # Lembretes de água via flutter_local_notifications
│   └── widgets/                      # Componentes UI reutilizáveis
│       ├── calendar_widget.dart      # Calendário customizado com dots de atividade
│       ├── error_boundary.dart       # Widget de captura de erros Flutter (não utilizado ainda)
│       ├── agua/                     # (vazio) Scaffold para widgets de água
│       ├── compartilhar/             # (vazio) Scaffold para widgets de compartilhamento
│       ├── treino/                   # (vazio) Scaffold para widgets de treino
│       └── exercicio/
│           ├── exercicio_card.dart    # Card de exibição de exercício
│           └── exercicio_imagem.dart  # Imagem do exercício (URL/placeholder)
├── test/
│   └── widget_test.dart
├── pubspec.yaml
├── analysis_options.yaml
├── flutter_launcher_icons.yaml
└── README.md
```

---

## Arquitetura

### State Management: Riverpod (v2)
- **Tipos de provider usados:** `StateNotifierProvider`, `Provider`, `StreamProvider`, `StateProvider`
- Cada domínio de feature tem sua própria classe `StateNotifier` que gerencia a lógica de negócio
- Providers carregam dados do armazenamento local Hive na inicialização, depois sincronizam com a nuvem

### Navegação: GoRouter (declarativa)
- Todas as rotas definidas em um único `routerProvider` em `lib/app/router.dart`
- **Roteamento com autenticação:** lógica de redirecionamento verifica `authStateProvider` — usuários não autenticados são redirecionados para `/login`, usuários autenticados são redirecionados para fora das rotas de auth
- Estrutura de rotas plana (sem shells aninhados), com 32 rotas no total
- Parâmetros de caminho para telas de detalhe (`/treino/:id`, `/exercicios/:id`, `/executar-treino/:id`)
- Parâmetros de query para modo de edição (`/criar-treino?id=xxx`)
- **`rootNavObserver`** (`RouteObserver<ModalRoute>`) definido globalmente, usado para detectar retorno à Home via `RouteAware`

### Camada de Dados: Offline-First com Cloud Sync
- **Local:** Hive (12 named boxes) com dados serializados via JSON através de `StorageService`
- **Nuvem:** Firestore via `FirestoreService` com helpers de CRUD tipados
- **Sync:** `CloudSync` singleton ponte entre local e nuvem usando padrão fire-and-forget
- No login: `CloudSync.loadAll()` puxa todos os dados do Firestore para Hive, depois invalida todos os providers
- Cada provider `_salvar()` escreve no Hive (awaited) e Firestore (fire-and-forget)

### Engine Pattern (Funções Puras)
O diretório `lib/engine/` contém lógica de negócio pura separada do Flutter e do estado:
- `gamification_engine.dart` — Cálculo de PE (Physical Energy), lógica de streak, fórmulas de XP, distribuição de atributos, cálculo de stats de combate
- `battle_engine.dart` — Simulação de batalha RPG baseada em turnos com dano, críticos, esquivas, recompensas
- `missions_engine.dart` — Geração de missões (diárias/semanais/personalizadas), cálculo de progresso, detecção de reset
- `store_engine.dart` — Validação de compra, ativação/expiração de power-ups
- `stats_engine.dart` — Cálculos de evolução de exercício, frequência semanal, resumo de período

Esta é uma separação limpa: providers chamam funções de engine, nunca o contrário.

### Modelos de Dados
- Todos os modelos usam construtores `const`, factories `fromJson` e métodos `toJson`
- Padrão imutável com métodos `copyWith` nos modelos principais (`Personagem`, `PerfilUsuario`, `Atributos`)
- Sem code generation (sem `json_serializable`, `freezed`, etc.) — serialização manuscrita em toda parte

---

## Funcionalidades Principais

### Funcionalidades Core de Treino
| Tela | Rota | Descrição |
|---|---|---|
| **Home** | `/` | Dashboard com card de progresso gamificado (XP/lvl/streak/PE), 9 tiles de ação rápida, painel flutuante de treino em andamento (lê Hive ao voltar via RouteObserver) |
| **Treinos** | `/treinos` | Lista de rotinas de treino criadas pelo usuário |
| **Criar Treino** | `/criar-treino` | Criar/editar treino (com ID opcional para edição) |
| **Selecionar Exercício** | `/selecionar-exercicio` | Escolher exercícios para um treino |
| **Executar Treino** | `/executar-treino/:id` | Sessão ativa de treino com timer, contagem regressiva, acompanhamento de séries, auto-save, menu "..." por exercício (excluir/substituir/modo de contagem) |
| **Resumo Treino** | `/resumo-treino` | Resumo pós-treino |
| **Treino Detalhe** | `/treino/:id` | Ver detalhes do treino |
| **Gráficos** | `/graficos` | Gráficos de evolução (barras de volume/séries, linha de peso máximo, pizza de grupos musculares) com filtro de período (7/15/30/Custom) |
| **Histórico** | `/historico` | Log de treinos passados com visualização de calendário |
| **Iniciar Treino** | `/iniciar-treino` | Opções de início de treino |
| **Concluídos** | `/concluidos` | Treinos concluídos |
| **Treino Pré-definido** | `/treino-predefinido/:id` | Detalhe + importação de treino pré-definido para a conta do usuário |

### Banco de Dados de Exercícios
| Tela | Rota | Descrição |
|---|---|---|
| **Exercícios** | `/exercicios` | Navegar/pesquisar exercícios (JSON embutido + personalizados) |
| **Exercício Detalhe** | `/exercicios/:id` | Detalhe do exercício com imagem e descrição |
| **Criar Exercício** | `/criar-exercicio` | Criar exercício personalizado |

### Acompanhamento de Saúde
| Tela | Rota | Descrição |
|---|---|---|
| **Água** | `/agua` | Rastreador de ingestão diária de água (adicionar/remover copos). AppBar possui ícone de calendário que navega para o histórico. |
| **Água Config** | `/agua-config` | Configurações de lembretes de água (intervalo de notificação, tamanho do copo, meta diária) |
| **Água Histórico** | `/agua-historico` | Calendário com dots de atividade (reutiliza CalendarWidget). Ao clicar em um dia com dados, exibe card com copos, ml total, meta e barra de progresso. |
| **Cardio** | `/cardio` | Log de sessões de cardio (8 tipos: ciclismo, corrida, natação, etc.) |
| **Adicionar Cardio** | `/adicionar-cardio` | Adicionar nova entrada de cardio |
| **Medidas** | `/medidas` | Medidas corporais (peso, cintura, peito, braços, coxas, gordura corporal) |
| **Perfil** | `/perfil` | Perfil do usuário (nome, idade, altura, nível, objetivos, dias/semana) |

### Sistema de Gamificação
| Tela | Rota | Descrição |
|---|---|---|
| **Missões** | `/missoes` | Missões diárias/semanais/personalizadas com barras de progresso e recompensas coletáveis |
| **Batalha** | `/batalha` | Batalha RPG baseada em turnos contra bosses de bioma |
| **Progressão** | `/progressao` | Mapa de progressão mostrando biomas, nível atual e desbloqueios |
| **Loja** | `/loja` | Loja do jogo (power-ups e cosméticos, comprados com moedas/gemas) |
| **Mapa** | `/mapa` | Mapa de jornada mostrando progressão de bioma |
| **Compartilhar** | `/compartilhar` | Compartilhar resumo do treino (baseado em screenshot) |

### Configurações
| Tela | Rota | Descrição |
|---|---|---|
| **Configurações** | `/configuracoes` | Seleção de tema (6 temas) e seleção de som de descanso (5 sons) |
| **Login** | `/login` | Autenticação email/senha |
| **Register** | `/register` | Criação de conta |

---

## Deep Dive: Sistema de Gamificação

Esta é a característica mais distintiva do app.

### Sistema de Personagem (`Personagem`)
- **Nível** com progressão de XP (`nivel * 100 + 500` XP para próximo nível)
- **Atributos:** Força, Vigor, Agilidade — cada um começa em 5
- **Moedas:** Moedas e Gemas
- **Streak** com bônus escalonados (+10% em 3 dias, +20% em 7, +30% em 14, +50% em 30)
- **Sistema de HP** para batalhas: `100 + nivel * 10 + vigor * 5`

### Sistema de PE (Physical Energy)
- Calculado a partir do volume do treino: `(weight * reps) / (bodyWeight / 10)`
- PE da ingestão de água: `cups * 2`
- PE limitado a 500 por sessão
- XP ganho = PE ganho
- Moedas ganhas: `10 + PE * 0.05`

### Sistema de Batalha
- **4 biomas** com dificuldade crescente: Acampamento (níveis 1-5) -> Templo da Força (6-10) -> Cidadela (11-20) -> Castelo do Herói (21-99)
- Cada bioma tem um boss (Lobo Selvagem, Dragão de Ferro, Rei Zumbi, Demônio Final)
- Combate baseado em turnos com: ataque do jogador, chance de acerto crítico (baseado em agilidade), esquiva do inimigo, redução de defesa
- **Completar missões** dentro de um bioma determina se você pode avançar
- Recompensas: moedas, XP, pontos de atributo, gemas (apenas boss final)

### Sistema de Missões
- **Missões diárias** (4): completar treino, beber água, fazer cardio, registrar medidas
- **Missões semanais** (4): treinar X dias, acumular 10K volume, 5h cardio, 50 copos de água
- **Missões personalizadas** (3-4): escaladas ao nível do jogador, desafios específicos do bioma
- Reset diário à meia-noite, reset semanal na segunda-feira
- Recompensas coletáveis (PE + moedas) com bônus por completar todas as missões diárias

### Sistema de Loja
- **6 power-ups:** Poção do Dobro (2x PE), Escudo de Streak (proteção de streak), Elixir de Energia (+50 PE), Peso Mágico (+20% PE de força por 1hr), Tênis da Velocidade (+20% PE de cardio por 1hr), Pedra do Herói (2x XP por 24hr)
- **8 cosméticos:** Vários itens temáticos (boné, regata, espadas, escudos, coroa, montaria de dragão)
- Requisitos de nível para itens, rastreamento de inventário, sistema de ativação/expiração de power-ups

---

## Convenções de Código

### Idioma
- **Texto da UI e comentários:** Português (Brasileiro)
- **Identificadores de código:** Mix de português e inglês. Campos de modelo, nomes de métodos e variáveis são predominantemente em português (ex: `salvar`, `obterPorId`, `reivindicarMissao`, `exercicioId`)
- **Nomes de classes e termos técnicos:** Inglês (ex: `StateNotifier`, `ConsumerWidget`, `GoRouter`)
- **Nomes de arquivos:** Português (ex: `executar_treino_screen.dart`, `missoes_screen.dart`, `agua_provider.dart`)

### Organização de Arquivos
- **Estrutura baseada em features:** Cada feature tem seu próprio diretório sob `lib/features/`
- **Telas sufixadas com `_screen.dart`**
- **Providers sufixados com `_provider.dart`**
- **Widgets privados** dentro dos arquivos de tela usam prefixo underscore (ex: `_MissaoCard`, `_ItemCard`, `_StatRow`)
- **Classes de estado interno privado** (ex: `_ExercicioExecucao`, `_SerieExecucao` no executor de treino)

### Padrões de Widget
- `ConsumerWidget` para widgets simples de leitura de estado
- `ConsumerStatefulWidget` para widgets que precisam de estado local e acesso a provider
- `StatelessWidget` para widgets de apresentação pura
- Todas as telas usam `AppBar` com navegação de volta para `/`
- Estilo consistente de cards: fundo `AppColors.card`, `BorderRadius.circular(12-16)`, bordas `Color(0xFF333333)`

### Sistema de Cores
- `AppColors` fornece cores dinâmicas (dependentes do tema) e estáticas
- Cores semânticas estáticas: `sucesso` (verde), `aviso` (laranja), `erro` (vermelho), `ouro` (dourado), `gems` (roxo), `streak` (laranja), `pe` (verde)
- Mapeamento de cores por grupo muscular: 14 cores distintas para partes do corpo (Peito=rosa, Costas=azul, Quadríceps=verde, etc.)
- Cores por nível: iniciante (verde), intermediário (laranja), avançado (vermelho)

### Sistema de Temas
- **6 temas:** Dark (padrão), Light, Pink, Orange, Red, Green
- Cada tema define: fundo (background), primaria (primary), card, textPrimary, textSecondary, divider
- Seleção de tema persistida localmente (Hive) e sincronizada com a nuvem (Firestore)
- `AppTheme.fromConfig()` gera um `ThemeData` completo a partir de uma config

### Padrão de Persistência de Estado
Cada provider segue o mesmo padrão:
1. Construtor chama `_carregar()` que lê do `StorageService()` (Hive)
2. Cada mutação chama `_salvar()` que:
   - Escreve no Hive (awaited)
   - Dispara para `CloudSync` (fire-and-forget com log de erros)

### Testes
- Apenas um `widget_test.dart` existe (template padrão do Flutter)
- Sem testes unitários para engines, models ou providers

---

## Padrões e Bibliotecas Notáveis

1. **Arquitetura offline-first:** O app funciona completamente offline com Hive, sincronizando com Firestore em background. Esta é uma escolha de design deliberada para um app de fitness que pode ser usado em áreas com conectividade ruim (academias, ao ar livre).

2. **Separação engine/lógica de negócio:** O diretório `lib/engine/` é uma camada Dart puro sem imports do Flutter. Isso permite testes unitários potenciais das mecânicas de jogo sem dependências do Flutter (embora testes ainda não tenham sido escritos).

3. **Auto-save e retomada de treino:** O executor de treino (`executar_treino_screen.dart`) salva automaticamente a cada 30 segundos no Hive, permitindo que os usuários retomem treinos interrompidos. Ao pressionar voltar, auto-save silencioso (sem diálogo).

4. **Timer de descanso com feedback háptico/áudio:** Quando uma série é marcada como completa, um cronômetro regressivo inicia. Ao chegar a zero, dispara `HapticFeedback.heavyImpact()` e toca o som configurado. Cinco opções de som estão disponíveis.

5. **Exibição da série anterior:** Durante a execução do treino, o app mostra o desempenho anterior do usuário para cada exercício (últimos pesos/repetições), permitindo rastreamento de sobrecarga progressiva.

6. **Modos de contagem por exercício:** O executor de treino suporta 3 modos de contagem por exercício: `'peso_reps'` (Kg + Reps), `'reps'` (apenas repetições), `'tempo'` (Min + Seg). Modificável via menu "..." durante a sessão.

7. **Substituição de exercício durante treino:** Via menu "..." do exercício, o usuário pode substituir um exercício por outro da lista de exercícios, mantendo o histórico de séries.

8. **RouteObserver para retorno à Home:** A HomeScreen usa `RouteAware` com `rootNavObserver` (definido em `router.dart`) para detectar quando o usuário navega de volta para ela e reler dados do Hive (ex: treino em andamento). Isso resolve o problema de widgets que não são recriados ao navegar com `push`.

9. **Banco de dados de exercícios:** ~8600 linhas de JSON (`assets/exercicios.json`) contendo exercícios com descrições, grupos musculares, equipamentos e URLs de imagens do repositório free-exercise-db. Exercícios personalizados podem ser criados e persistidos separadamente.

10. **Cloud sync fire-and-forget:** A classe `CloudSync` usa um padrão `_fireAndForget` que captura erros silenciosamente, impedindo que falhas de sincronização bloqueiem a UI.

11. **Sem code generation:** Apesar da complexidade da camada de dados, toda serialização JSON é manuscrita. Nenhum `json_serializable`, `freezed` ou `built_value` é usado.

12. **Singletons:** `SoundService` e `CloudSync` usam o padrão singleton (`factory constructor + private constructor`).

13. **Formatação de datas:** O app usa `intl` com inicialização de locale `pt_BR`, embora muitas operações de data usem formatação manual de string (padrão `yyyy-MM-dd`).

14. **Gráficos com fl_chart:** A tela de Gráficos usa `fl_chart ^0.70.2` para gerar gráficos de barras (volume/séries por treino), linha (peso máximo por exercício), e pizza (distribuição de grupos musculares). Período filtrável (7/15/30/Custom).

15. **Treinos pré-definidos:** 4 templates de treino embutidos em `data/treinos_predefinidos.dart` que podem ser importados para a conta do usuário. Acessível pela tela de Treinos e via rota `/treino-predefinido/:id`.

16. **Sistema de notificações:** `NotificationService` gerencia lembretes de água via `flutter_local_notifications`, com agendamento de notificações periódicas baseado nas configurações do usuário.

---

## Rotas do GoRouter (32 rotas)

```
/login
/register
/
/treinos
/criar-treino?id=xxx
/selecionar-exercicio
/executar-treino/:id
/resumo-treino
/treino/:id
/historico
/iniciar-treino
/concluidos
/exercicios
/exercicios/:id
/criar-exercicio
/editar-exercicio/:id
/agua
/agua-config
/agua-historico
/cardio
/adicionar-cardio
/medidas
/perfil
/missoes
/batalha
/loja
/mapa
/compartilhar
/configuracoes
/progressao
/treino-predefinido/:id
/graficos
```

---

## Boxes Hive (12)

O `StorageService` usa 12 boxes nomeados para persistência local (detalhes exatos a serem verificados no `storage_service.dart`).

---

## Notas para Desenvolvimento

- **Sem testes escritos:** O projeto não possui testes unitários ou de integração. O `lib/engine/` é ideal para testes unitários por ser código Dart puro.
- **Serialização JSON manual:** Qualquer novo modelo precisa de `fromJson`/`toJson` manuscritos.
- **Padrão de provider consistente:** Seguir o padrão `_carregar()` → `_salvar()` ao adicionar novos providers.
- **Widgets privados:** Usar underscore prefix para widgets auxiliares dentro dos arquivos de tela.
- **Idioma do código:** Manter a convenção de identificadores em português para domínio de negócio, inglês para termos técnicos.
