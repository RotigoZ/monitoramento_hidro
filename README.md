# 🌊 Monitoramento Hidro RS — Aplicativo de Monitoramento Hidrometeorológico e Risco de Enchentes

Aplicativo mobile em Flutter desenvolvido para o acompanhamento em tempo real dos níveis de rios, precipitações e riscos de enchentes no Estado do Rio Grande do Sul, consumindo os dados oficiais da Casa Militar e Defesa Civil do RS.

---

## 📱 Funcionalidades e Telas do Aplicativo

### 1. 🏠 Tela Início (Dashboard)
- **Banner de Sincronização Interativo:** Exibe a data/hora da última sincronização dos dados e permite clicar para atualizar em tempo real com animação de rotação e avisos (*SnackBar*).
- **Cards do Resumo Geral:** Grid com contadores por nível de gravidade (*Inundação*, *Alerta*, *Atenção* e *Normalidade*), destacados com bordas e ícones específicos.
- **Listagem Prioritária:** Exibe apenas as estações em situação de atenção ou pior, ordenadas por severidade.
- **Pull-to-Refresh:** Puxe para baixo para atualizar as informações instantaneamente.

### 2. 📋 Tela Estações
- **Busca Avançada:** Busca textual no nome das estações (ignorando caixa alta e espaços).
- **Filtros por Região, Município e Tipo:** Seletores suspensos (*Dropdowns*) com formatação limpa de títulos (*Title Case*) e ícones temáticos.
- **Ordenação Multi-critério Direcional:** Ordene simultaneamente por **Nome**, **Gravidade**, **Nível do Rio** ou **Chuva**, alternando a direção com setas (`↑` e `↓`).
- **Cards de Estação:** Exibem o nível atual, chuva das últimas 24h, barra de status na borda esquerda, ícone rápido para favoritar e badges indicativos para risco de alagamento ou transmissão atrasada.

### 3. 🔍 Tela de Detalhes da Estação
- **Tema Dinâmico por Situação:** A cor de fundo e os destaques visuais da tela adaptam-se automaticamente à gravidade da estação (Vermelho para *Inundação*, Laranja para *Alerta*, Âmbar para *Atenção* e Verde para *Normalidade*).
- **Medições Completas:** Exibe nível atual em metros (com conversão automática de centímetros para metros), tendência do nível, chuvas acumuladas em 1h, 6h, 24h, 48h e 7 dias (168h), além de temperatura, umidade e vento.
- **Gráfico de Histórico de Nível (`fl_chart`):** Consulta `historic` para os períodos `24h`, `48h` e `7 dias`, aguardando até 30 segundos por respostas mais lentas. O gráfico usa os níveis e horários efetivamente retornados; quando não há medições, informa a ausência em vez de simular pontos.
- **Diagnóstico do Histórico:** Se a API responder sem medições no período, a tela informa que não há dados. Se a solicitação falhar, informa que não foi possível consultar e permite tentar novamente.
- **Avisos de Homologação e Transmissão:** Alertas claros para dados não homologados ou com atraso superior a 2 horas.

### 4. 🗺️ Tela de Mapa
- **Mapa Interativo (`flutter_map`):** Visualização geográfica real das estações sobre mapas da OpenStreetMap centralizados no Rio Grande do Sul.
- **Marcadores por Status:** Pontos coloridos pela situação com ícones indicativos. Estações sem coordenadas são filtradas automaticamente.
- **Chips de Filtro Rápido no Mapa:** Permite filtrar instantaneamente entre *Todas*, *Críticas*, *Atenção* e *Normalidade*.
- **Modal ao Tocar (*Bottom Sheet*):** Exibe resumo da estação tocada com barra de status superior e acesso direto à tela de detalhes.

### 5. ⭐️ Tela de Favoritas & Armazenamento na Nuvem
- **Persistência local:** Os IDs das estações favoritas são guardados no dispositivo com `shared_preferences`.
- **Sincronização opcional com Firestore:** O código sincroniza os favoritos quando o Firebase está configurado e acessível. Sem essa configuração, a tela informa que os dados ficam apenas no dispositivo.
- Permite favoritar ou desfavoritar diretamente a partir dos cards em qualquer tela.

### 6. ℹ️ Tela Sobre
- **Informações do App & Fontes:** Apresentação e especificação da API oficial da Defesa Civil RS.
- **Critérios dos Indicadores:** Tabela explicativa detalhada de cada nível de alerta.
- **Explicação do Potencial Risco de Alagamento:** Esclarece a lógica do backend que cruza o nível dos rios e o acúmulo de precipitação na bacia.
- **Demonstração de Notificação de Teste:** Botão para disparar notificação local de teste (*Critério de Aceite*).
- **Permissão de Notificações:** Ao disparar o teste, o app verifica a permissão e solicita novamente quando o Android permite. Se as notificações estiverem bloqueadas, oferece atalho para as configurações do aplicativo.
- **Aviso Legal (Disclaimer):** Esclarecimento obrigatório de que os alertas possuem caráter consultivo e não substituem os canais oficiais de emergência.

---

## 🧩 Navegação e Design
- **AppShell com Navbar Flutuante:** Barra de navegação inferior flutuante com cantos arredondados, sem rótulos e com ícones centralizados.
- **Transição Direcional Suave:** Transições direcionais deslizantes (*Slide & Fade*) entre as abas.
- **AppBars Arredondadas:** Barras superiores transparentes/arredondadas em todas as telas.

---

## 🛠️ Instruções de Configuração e Compilação

### Pré-requisitos
- Flutter SDK `>= 3.13.5`
- Dart SDK `>= 3.1.0`
- Android SDK com suporte para compileSdk 34+

### Passos para Executar o Projeto

1. **Clonar o Repositório:**
   ```bash
   git clone https://github.com/RotigoZ/monitoramento_hidro.git
   cd monitoramento_hidro
   ```

2. **Obter as Dependências:**
   ```bash
   flutter pub get
   ```

3. **Executar em Emulador ou Dispositivo Conectado:**
   ```bash
   flutter run
   ```
   Sem configuração Firebase, o app continua executando com favoritos locais. Para habilitar Firestore numa compilação própria, forneça os valores do projeto Firebase por `--dart-define`, sem gravá-los no código ou no Git:
   ```bash
   flutter run \
     --dart-define=FIREBASE_API_KEY=YOUR_FIREBASE_API_KEY \
     --dart-define=FIREBASE_APP_ID=YOUR_FIREBASE_APP_ID \
     --dart-define=FIREBASE_MESSAGING_SENDER_ID=YOUR_FIREBASE_SENDER_ID \
     --dart-define=FIREBASE_PROJECT_ID=YOUR_FIREBASE_PROJECT_ID \
     --dart-define=FIREBASE_STORAGE_BUCKET=YOUR_FIREBASE_STORAGE_BUCKET
   ```
   Substitua cada valor `YOUR_...` pelos dados do projeto Firebase no grupo.

4. **Executar a Suíte de Testes Automatizados:**
   ```bash
   flutter test
   ```
   Para ver o nome e o resultado de cada teste:
   ```bash
   flutter test --reporter expanded
   ```
   Para verificar também erros estáticos e boas práticas Dart:
   ```bash
   dart analyze
   ```

5. **Gerar APK de Teste:**
   ```bash
   flutter build apk --debug \
     --dart-define=FIREBASE_API_KEY=YOUR_FIREBASE_API_KEY \
     --dart-define=FIREBASE_APP_ID=YOUR_FIREBASE_APP_ID \
     --dart-define=FIREBASE_MESSAGING_SENDER_ID=YOUR_FIREBASE_SENDER_ID \
     --dart-define=FIREBASE_PROJECT_ID=YOUR_FIREBASE_PROJECT_ID \
     --dart-define=FIREBASE_STORAGE_BUCKET=YOUR_FIREBASE_STORAGE_BUCKET
   ```
   Use os mesmos valores do passo 3. Sem os `--dart-define`, a APK funciona, mas salva favoritos apenas localmente. O arquivo fica em `build/app/outputs/flutter-apk/app-debug.apk`.

   A APK já compilada e compartilhada pelo grupo **não precisa de configuração no aparelho do professor**: ela já contém as opções Firebase usadas durante a compilação. Se o Firestore do grupo continuar ativo e suas regras permitirem acesso, essa APK grava no projeto do grupo. Quem clonar o repositório e gerar outra APK precisará fornecer opções Firebase próprias ou as do grupo.

6. **Gerar AAB (Android App Bundle para Play Store):**
   ```bash
   flutter build appbundle --release
   ```
   *A configuração atual de release ainda usa assinatura de depuração; configure uma chave de release antes de distribuir o app.*

---

## 🌐 Endpoints, Serviços e Nuvem

- **GraphQL Endpoint (Defesa Civil RS):**
  `https://redehidrometeorologica.defesacivil.rs.gov.br/graphql`
- **Queries Executadas:**
  - `tags_data(clients: ["casa-militar-defesa-civil-rs"])`: Busca completa dos dados atuais de todas as estações (nível, alarmes, chuva acumulada, posição, homologação e outras variáveis).
  - `historic`: Consulta os campos `system`, `client`, `stationCode`, `startDate`, `endDate`, `interval` e ordenação crescente. A resposta `historic.items` contém `ts` e `rio_nivel`; os períodos usam agregação de 1h, 3h e 6h.
- **Armazenamento em Nuvem (Firebase Firestore):**
  - **O que é persistido:** somente os códigos/IDs das estações favoritas e a data/hora da última sincronização; os dados hidrometeorológicos continuam vindo da API da Defesa Civil.
  - **Estrutura:** coleção `favoritos`; cada documento representa a instalação/dispositivo, com campos `estacoes` (array de códigos, por exemplo `["DCRS-00079"]`) e `ultima_sincronizacao` (timestamp do Firestore). O identificador do documento é gerado e guardado localmente pelo app.
  - **Persistência local e sincronização:** o app mantém os IDs também em `shared_preferences`. Com Firebase inicializado, tenta ler/gravar o documento do dispositivo no Firestore; sem Firebase ou em caso de falha de nuvem, os favoritos continuam disponíveis localmente. O identificador é por instalação, não é uma conta de usuário nem sincroniza automaticamente entre dispositivos.
  - **Instalar uma APK pronta:** não é necessário baixar nem configurar `google-services.json` no celular. As opções Firebase são incluídas na APK no momento da compilação. A APK compartilhada pelo grupo aponta para o projeto Firebase do grupo, desde que esse projeto e suas regras continuem ativos.
  - **Compilar o código-fonte:** o arquivo `google-services.json` não é necessário para este fluxo do app. As opções são recebidas por `--dart-define`. Para usar um projeto próprio, crie o projeto e o Firestore no Firebase Console, registre um app Android com o ID `br.gov.rs.defesacivil.monitoramento_hidro` e copie localmente os valores equivalentes aos campos do JSON para os argumentos do comando. O arquivo JSON e credenciais de configuração não devem ser adicionados ao Git. Não publique os valores dos argumentos em documentação, capturas de tela ou canais públicos.
  - **Regras e demonstração:** a base do grupo foi criada em modo de teste para validar a demonstração. Esse modo é temporário e permite acesso amplo enquanto as regras de teste estiverem ativas; não é adequado para dados pessoais ou uso público. Para produção, seria necessário implementar autenticação e regras que restrinjam a leitura e a gravação. Uma chave de API Firebase embutida no app não substitui essas regras de segurança.

---

## 🔑 Permissões do Dispositivo (Android)

As seguintes permissões são declaradas no `AndroidManifest.xml`:

- `android.permission.INTERNET`: Comunicação com a API GraphQL da Defesa Civil RS e Firebase Firestore.
- `android.permission.ACCESS_NETWORK_STATE`: Verificação de status de conexão com a rede.
- `android.permission.POST_NOTIFICATIONS`: Disparo e exibição de alertas e notificações de emergência de teste (Android 13+).

---

## 🧪 Testes Automatizados

Para executar todos os testes a partir da raiz do projeto:
```bash
flutter test
```

Os testes ficam em `test/` e cobrem:
- **`test/models/estacao_test.dart`**: conversão de JSON da estação, conversão de nível de centímetros para metros, arredondamento da tendência e valores ausentes.
- **`test/models/historico_ponto_test.dart`**: leitura e validação de horário e nível de uma medição histórica.
- **`test/data/defesa_civil_api_service_test.dart`**: construção das datas/intervalos dos períodos, ordenação e parsing de respostas com medições, vazias ou inválidas.
- **`test/view_models/estacoes_view_model_test.dart`**: busca textual, filtro por região e ordenação das estações, usando um repositório simulado.
- **`test/widget_test.dart`**: teste de widget que verifica a renderização da navegação inicial do `AppShell`.

Esses testes são automatizados e não dependem de internet; eles **não fazem chamadas reais** à API, não acessam o Firestore e não validam a exibição de notificações pelo Android. Para verificar integrações, faça também testes manuais:
1. Abra uma estação com histórico disponível, teste os períodos e observe a mensagem quando a API não retorna dados ou está temporariamente indisponível.
2. Favorite e desfavorite uma estação com a APK configurada, depois confirme no Firebase Console a atualização do documento em `favoritos`.
3. No Android, teste o botão de notificação e valide a permissão nas configurações do app.

---

## 📋 Verificação dos Critérios de Aceite

| Critério de Aceite | Status | Implementação no Projeto |
| :--- | :---: | :--- |
| **Guarda de Dados na Nuvem** | Parcial | Implementada a integração de favoritos, mas depende das opções reais do Firebase e das regras de acesso do projeto do grupo. |
| **Testes Automatizados** | Básico | Testes unitários e de widget cobrem modelos, parâmetros históricos, filtros e renderização; integrações externas precisam de validação. |
| **Dados e atualização temporal da API** | ✅ OK | Leitura GraphQL em tempo real, timestamps formatados e sincronização manual. |
| **Mapa, gráficos e categorias de alerta** | Parcial | Mapa e categorias integrados; histórico depende de a API retornar itens válidos para a estação/período. |
| **Recepção de notificação de teste** | ✅ OK | Sistema local de notificações (`flutter_local_notifications`) com botão de teste na Tela Sobre. |
| **Projeto compilável e documentação** | ✅ OK | Código-fonte limpo (*0 erros no Dart Analyze*), README detalhado e scripts de build. |
