# Monitoramento Hidro RS

Aplicativo Android desenvolvido em Flutter para consultar níveis de rios, chuva e informações das estações hidrometeorológicas do Rio Grande do Sul. Os dados atuais e históricos são obtidos da API GraphQL da Casa Militar e Defesa Civil do RS.

---

## Funcionalidades

### Início
- Resume as estações por situação e lista as que estão em atenção ou em uma categoria mais grave.
- Permite atualizar os dados manualmente e mostra o horário informado pela API.

### Estações
- Permite buscar por nome, filtrar por região, município e tipo e ordenar por nome, situação, nível ou chuva.
- Os cartões mostram medições atuais, situação, risco informado pela API e atraso de transmissão quando identificado.

### Detalhes da estação
- Mostra nível, tendência, acumulados de chuva, temperatura, umidade, vento e horário da leitura quando disponíveis.
- Calcula e mostra o nível de chuva (normal, atenção, alerta ou emergência) comparando os acumulados de 24h e 48h com os limiares da atividade; o maior nível atingido entre esses períodos prevalece. O acumulado de 72h não é fornecido pela consulta da API e, portanto, não entra no cálculo. A classificação de chuva é separada do alerta de inundação do rio, cujo status é informado pela API.
- O gráfico consulta a API para os períodos de 24 horas, 48 horas e 7 dias. Ele apresenta as medições recebidas; não cria pontos simulados.
- Se não houver medições no período, a tela informa isso. Em caso de falha na consulta, é possível tentar novamente. A API pode limitar temporariamente o número de requisições.
- Indica dados não homologados e leituras com mais de duas horas de atraso.

### Mapa
- Mostra estações georreferenciadas em um mapa baseado em OpenStreetMap, com marcadores coloridos pela situação.
- Permite filtrar os marcadores e abrir os detalhes da estação.

### Favoritas
- Salva os códigos das estações no dispositivo usando `shared_preferences`.
- Quando configurado, também sincroniza esses códigos com o Firebase Firestore. A persistência na nuvem é por instalação do app, sem contas de usuário.

### Sobre e notificação de teste
- Apresenta a fonte dos dados, os indicadores e o aviso de que o app não substitui comunicados oficiais.
- O botão de teste dispara uma notificação local. O app verifica a permissão do Android e oferece abrir as configurações se ela estiver desativada. Isso não é um sistema de alertas automáticos.

As telas principais são acessadas pela navegação inferior.

---

## Configuração e compilação

### Pré-requisitos
- Flutter SDK compatível com Dart `>= 3.13.5`
- Android SDK com `compileSdk` 37

### Executar o projeto

1. Clone o repositório:
   ```bash
   git clone https://github.com/RotigoZ/monitoramento_hidro.git
   cd monitoramento_hidro
   ```

2. Baixe as dependências:
   ```bash
   flutter pub get
   ```

3. Execute em um emulador ou dispositivo conectado:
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

4. Execute os testes automatizados:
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

5. Gere uma APK para instalar manualmente:
   ```bash
   flutter build apk --release \
     --dart-define=FIREBASE_API_KEY=YOUR_FIREBASE_API_KEY \
     --dart-define=FIREBASE_APP_ID=YOUR_FIREBASE_APP_ID \
     --dart-define=FIREBASE_MESSAGING_SENDER_ID=YOUR_FIREBASE_SENDER_ID \
     --dart-define=FIREBASE_PROJECT_ID=YOUR_FIREBASE_PROJECT_ID \
     --dart-define=FIREBASE_STORAGE_BUCKET=YOUR_FIREBASE_STORAGE_BUCKET
   ```
   Use os mesmos valores do passo 3. Sem os `--dart-define`, a APK funciona, mas salva favoritos apenas localmente. O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

   A APK já compilada e compartilhada pelo grupo **não precisa de configuração no aparelho do professor**: ela já contém as opções Firebase usadas durante a compilação. Se o Firestore do grupo continuar ativo e suas regras permitirem acesso, essa APK grava no projeto do grupo. Quem clonar o repositório e gerar outra APK precisará fornecer opções Firebase próprias ou as do grupo.

   A configuração atual assina a variante release com a chave de depuração do Android. Ela serve para teste e instalação manual, mas não para publicação na Play Store.

6. Para gerar um Android App Bundle (AAB) com a configuração Firebase:
   ```bash
   flutter build appbundle --release \
     --dart-define=FIREBASE_API_KEY=YOUR_FIREBASE_API_KEY \
     --dart-define=FIREBASE_APP_ID=YOUR_FIREBASE_APP_ID \
     --dart-define=FIREBASE_MESSAGING_SENDER_ID=YOUR_FIREBASE_SENDER_ID \
     --dart-define=FIREBASE_PROJECT_ID=YOUR_FIREBASE_PROJECT_ID \
     --dart-define=FIREBASE_STORAGE_BUCKET=YOUR_FIREBASE_STORAGE_BUCKET
   ```
   Para publicar na Play Store, configure uma chave de assinatura de release e proteja-a fora do repositório.

---

## API e armazenamento

- Endpoint GraphQL da Defesa Civil RS:
  `https://redehidrometeorologica.defesacivil.rs.gov.br/graphql`
- Consultas usadas:
  - `tags_data(clients: ["casa-militar-defesa-civil-rs"])` retorna as medições atuais, alarmes, posição, homologação e outros campos das estações.
  - `historic` recebe estação, datas e intervalo. A resposta `historic.items` contém horário (`ts`) e nível (`rio_nivel`). Os períodos usam agregações de 1h, 3h e 6h. A API pode limitar temporariamente as requisições.
- Firebase Firestore:
  - **O que é persistido:** somente os códigos/IDs das estações favoritas e a data/hora da última sincronização; os dados hidrometeorológicos continuam vindo da API da Defesa Civil.
  - **Estrutura:** coleção `favoritos`; cada documento representa a instalação/dispositivo, com campos `estacoes` (array de códigos, por exemplo `["DCRS-00079"]`) e `ultima_sincronizacao` (timestamp do Firestore). O identificador do documento é gerado e guardado localmente pelo app.
  - **Persistência local e sincronização:** o app mantém os IDs também em `shared_preferences`. Com Firebase inicializado, tenta ler/gravar o documento do dispositivo no Firestore; sem Firebase ou em caso de falha de nuvem, os favoritos continuam disponíveis localmente. O identificador é por instalação, não é uma conta de usuário nem sincroniza automaticamente entre dispositivos.
  - **Instalar uma APK pronta:** não é necessário baixar nem configurar `google-services.json` no celular. As opções Firebase são incluídas na APK no momento da compilação. A APK compartilhada pelo grupo aponta para o projeto Firebase do grupo, desde que esse projeto e suas regras continuem ativos.
  - **Compilar o código-fonte:** o arquivo `google-services.json` não é necessário para este fluxo do app; as opções são recebidas por `--dart-define`. Para usar um projeto próprio, crie o projeto e o Firestore no Firebase Console e registre um app Android com o ID `br.gov.rs.defesacivil.monitoramento_hidro`. Os valores vêm do JSON do Firebase: `FIREBASE_API_KEY` corresponde a `client[0].api_key[0].current_key`; `FIREBASE_APP_ID` a `client[0].client_info.mobilesdk_app_id`; `FIREBASE_MESSAGING_SENDER_ID` a `project_info.project_number`; `FIREBASE_PROJECT_ID` a `project_info.project_id`; e `FIREBASE_STORAGE_BUCKET` a `project_info.storage_bucket`. Não adicione o arquivo JSON ao Git nem publique valores de configuração em documentação, capturas ou canais públicos.
  - **Regras e demonstração:** a base do grupo foi criada em modo de teste para validar a demonstração. Esse modo é temporário e permite acesso amplo enquanto as regras de teste estiverem ativas; não é adequado para dados pessoais ou uso público. Para produção, seria necessário implementar autenticação e regras que restrinjam a leitura e a gravação. Uma chave de API Firebase embutida no app não substitui essas regras de segurança.

---

## Permissões do Android

As seguintes permissões são declaradas no `AndroidManifest.xml`:

- `android.permission.INTERNET`: Comunicação com a API GraphQL da Defesa Civil RS e Firebase Firestore.
- `android.permission.ACCESS_NETWORK_STATE`: Verificação de status de conexão com a rede.
- `android.permission.POST_NOTIFICATIONS`: Disparo e exibição de alertas e notificações de emergência de teste (Android 13+).

---

## Testes automatizados

Para executar todos os testes a partir da raiz do projeto:
```bash
flutter test
```

Os testes ficam em `test/` e cobrem:
- **`test/models/estacao_test.dart`**: conversão de JSON da estação, conversão de nível de centímetros para metros, arredondamento da tendência, classificação de chuva pelos acumulados de 24h e 48h e valores ausentes.
- **`test/models/historico_ponto_test.dart`**: leitura e validação de horário e nível de uma medição histórica.
- **`test/data/defesa_civil_api_service_test.dart`**: construção das datas/intervalos dos períodos, ordenação e parsing de respostas com medições, vazias ou inválidas.
- **`test/view_models/estacoes_view_model_test.dart`**: busca textual, filtro por região e ordenação das estações, usando um repositório simulado.
- **`test/widget_test.dart`**: teste de widget que verifica a renderização da navegação inicial do `AppShell`.

Esses testes são automatizados e não dependem de internet; eles **não fazem chamadas reais** à API, não acessam o Firestore e não validam a exibição de notificações pelo Android. Para verificar integrações, faça também testes manuais:
1. Abra uma estação com histórico disponível, teste os períodos e observe a mensagem quando a API não retorna dados ou está temporariamente indisponível.
2. Favorite e desfavorite uma estação com a APK configurada, depois confirme no Firebase Console a atualização do documento em `favoritos`.
3. No Android, teste o botão de notificação e valide a permissão nas configurações do app.
