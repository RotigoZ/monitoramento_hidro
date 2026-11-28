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
- **Gráfico de Histórico de Nível (`fl_chart`):** Gráfico de linha real com seletor de períodos (`24h`, `48h`, `7 dias`), acionado via requisição de rede (`historic`).
- **Avisos de Homologação e Transmissão:** Alertas claros para dados não homologados ou com atraso superior a 2 horas.

### 4. 🗺️ Tela de Mapa
- **Mapa Interativo (`flutter_map`):** Visualização geográfica real das estações sobre mapas da OpenStreetMap centralizados no Rio Grande do Sul.
- **Marcadores por Status:** Pontos coloridos pela situação com ícones indicativos. Estações sem coordenadas são filtradas automaticamente.
- **Chips de Filtro Rápido no Mapa:** Permite filtrar instantaneamente entre *Todas*, *Críticas*, *Atenção* e *Normalidade*.
- **Modal ao Tocar (*Bottom Sheet*):** Exibe resumo da estação tocada com barra de status superior e acesso direto à tela de detalhes.

### 5. ⭐️ Tela de Favoritas
- Listagem filtrada das estações salvas pelo usuário no aparelho via `shared_preferences`.
- Permite favoritar ou desfavoritar diretamente a partir dos cards em qualquer tela.

### 6. ℹ️ Tela Sobre
- **Informações do App & Fontes:** Apresentação e especificação da API oficial da Defesa Civil RS.
- **Critérios dos Indicadores:** Tabela explicativa detalhada de cada nível de alerta.
- **Explicação do Potencial Risco de Alagamento:** Esclarece a lógica do backend que cruza o nível dos rios e o acúmulo de precipitação na bacia.
- **Demonstração de Notificação de Teste:** Botão para disparar notificação local de teste (*Critério de Aceite*).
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

4. **Gerar APK de Teste:**
   ```bash
   flutter build apk --release
   ```
   *O APK compilado estará disponível em `build/app/outputs/flutter-apk/app-release.apk`.*

5. **Gerar AAB (Android App Bundle para Play Store):**
   ```bash
   flutter build appbundle --release
   ```

---

## 🌐 Endpoints e APIs Consumidas

- **GraphQL Endpoint:**
  `https://redehidrometeorologica.defesacivil.rs.gov.br/graphql`
- **Queries Executadas:**
  - `tags_data(clients: ["casa-militar-defesa-civil-rs"])`: Busca completa dos dados atuais de todas as estações (nível, alarmes, chuva acumulada, posição, homologação e outras variáveis).
  - `historic`: Consulta de série temporal/histórico para alimentação do gráfico na tela de detalhes.

---

## 🔑 Permissões do Dispositivo (Android)

As seguintes permissões são declaradas no `AndroidManifest.xml`:

- `android.permission.INTERNET`: Comunicação com a API GraphQL da Defesa Civil RS.
- `android.permission.ACCESS_NETWORK_STATE`: Verificação de status de conexão com a rede.
- `android.permission.POST_NOTIFICATIONS`: Disparo e exibição de alertas e notificações de emergência de teste (Android 13+).

---

## 📋 Verificação dos Critérios de Aceite

| Critério de Aceite | Status | Implementação no Projeto |
| :--- | :---: | :--- |
| **Dados e atualização temporal da API** | ✅ OK | Leitura GraphQL em tempo real, timestamps formatados e sincronização manual. |
| **Mapa, gráficos e categorias de alerta** | ✅ OK | Mapa interativo OpenStreetMap, gráficos `fl_chart` e categorias *Inundação/Alerta/Atenção/Normal*. |
| **Recepção de notificação de teste** | ✅ OK | Sistema local de notificações (`flutter_local_notifications`) com botão de teste na Tela Sobre. |
| **Projeto compilável e documentação** | ✅ OK | Código-fonte limpo (*0 erros no Dart Analyze*), README detalhado e scripts de build. |
