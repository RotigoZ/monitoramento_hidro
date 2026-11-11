# monitoramento_hidro

OPÇÃO 3 — Aplicativo de monitoramento hidrometeorológico e risco de enchentes

Lógica geral:

Pasta data: dados da API - Services chama o endpoint e recebe o JSON bruto - 
Repository - Pega o JSON bruto e converte para os modelos dentro de /domain

Pasta domain: Regras de negócio e modelos de dados ("O que é uma estação?)

Pasta UI:

ViewModel: Gerencia o estado da tela, guarda informações digitadas, filtros, notifica quando a tela precisa ser atualizada

Widgets: Interface do usuário, deve exibir os dados e capturar os toques do usuário


lib/
├─ main.dart                              ← runApp(const App())
├─ app.dart                               ← MaterialApp, tema e tela inicial (o shell)
├─ ui/
│   ├─ core/
│   │   ├─ widgets/selo_situacao.dart     ← bolinha/etiqueta de situação (usada em várias telas)
│   │   ├─ widgets/aviso_dados.dart       ← "dado ausente / atrasado / não homologado"
│   │   └─ tema.dart
│   ├─ shell/
│   │   └─ widgets/app_shell.dart         ← barra de navegação de baixo (sem view model)
│   ├─ home/
│   │   ├─ view_models/home_view_model.dart
│   │   └─ widgets/ home_screen.dart, resumo_situacao.dart, lista_alertas.dart
│   ├─ estacoes/
│   │   ├─ view_models/estacoes_view_model.dart
│   │   └─ widgets/ estacoes_screen.dart, card_estacao.dart, filtros.dart
│   ├─ detalhes/
│   │   ├─ view_models/detalhes_view_model.dart
│   │   └─ widgets/ detalhes_screen.dart, medidas_atuais.dart, grafico_historico.dart
│   ├─ mapa/
│   │   ├─ view_models/mapa_view_model.dart
│   │   └─ widgets/mapa_screen.dart
│   ├─ favoritas/
│   │   ├─ view_models/favoritas_view_model.dart
│   │   └─ widgets/favoritas_screen.dart
│   └─ sobre/
│       └─ widgets/sobre_screen.dart      ← só texto, sem view model
├─ domain/
│   └─ models/
│       ├─ estacao.dart                   ← Estacao + fromJson + getters de regra
│       ├─ ponto_historico.dart
│       ├─ situacao_rio.dart              ← enum: semLimiar, normal, atencao, alerta, inundacao, semLeitura
│       └─ nivel_chuva.dart               ← enum + classificação da tabela do PDF
├─ data/
│   ├─ services/
│   │   ├─ defesa_civil_api_service.dart  ← o POST GraphQL (devolve JSON bruto)
│   │   └─ queries.dart                   ← as duas consultas, textos exatos do guia
│   └─ repositories/
│       ├─ estacao_repository.dart        ← converte em Estacao, guarda em memória até o proximaAtualizacaoEm
│       └─ favoritas_repository.dart      ← guarda os códigos no aparelho
└─ utils/formatadores.dart                ← datas e números
test/
├─ fixtures/tags_data_amostra.json        ← as estações que você já tem (inclusive as 00011 e 00129)
└─ domain/estacao_test.dart