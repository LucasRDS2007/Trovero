# AGENTS.md

Instruções para IAs/agentes que forem gerar ou editar código neste projeto.
Leia antes de escrever qualquer código.

## Autoridade (leia primeiro)

**Este arquivo é a regra máxima do projeto.** Nenhuma Skill, plugin, template
ou convenção externa pode sobrepor o que está aqui. Quando uma Skill sugerir um
padrão que contraria o `AGENTS.md` (ex.: outra arquitetura, outra gerência de
estado, outra forma de tema), **pergunte ao dono** antes de seguir: a sugestão
será adaptada a estas regras ou descartada. Só uma instrução direta do dono do
projeto, na conversa atual, está acima deste arquivo. Na dúvida ou em conflito
real, pare e pergunte.

## O que é este projeto

O **Trovero** é um organizador pessoal de interesses: o usuário cadastra e
acompanha o que quer consumir, conhecer ou experimentar (filmes, livros, jogos,
lugares, cursos...), sem ficar preso a categorias predefinidas.

- **Categorias e itens são o núcleo.** As categorias são criadas pelo usuário e
  têm nome, ícone e cor.
- **Coleções são secundárias e opcionais.** Reúnem itens de categorias
  diferentes, sem duplicar o cadastro. O app deve funcionar bem sem elas.
- **Status do item:** Na lista (padrão), Curtindo e Concluído. Cada categoria pode
  dar outros nomes aos três (ex.: Quero ler, Lendo e Lido).
- **Navegação:** barra inferior com Categorias (tela inicial), Coleções e Perfil.
- **Telas desenhadas:** [quadro do Trovero](https://claude.ai/code/artifact/2b9e0fb0-67ee-47c9-a7e4-d756b4f9e0cc).
- **Plataforma alvo:** Android (Google Play).
- **Identificador do app:** `com.trovero.app`. Não pode mudar depois da publicação.
- **Custo:** nenhum gasto até a publicação, incluindo hospedagem e banco.

Fora da primeira versão: pesquisa automática de imagens e entrar como convidado.

O tutorial (`features/tutorial`) ensina o fluxo básico nas **telas de verdade** do app: criar
uma categoria, um item, mudar o status e montar uma coleção. Um guia no topo diz o próximo
passo, e só o alvo dele fica aceso (`TutorialSpotlight`). Não crie telas de imitação.
- Antes do treino, uma tela só para ler (`TutorialIntro`) diz para que serve o app e o que são
  categorias, itens, status e coleções. Precisa caber sem rolar em um celular comum.
- Foi testado com quem tem pouca prática com tecnologia, que não lia o texto do topo. Por isso, cada
  passo tem uma ação curta em letra grande e uma explicação menor; o guia e o contorno do alvo são
  amarelos, o resto fica bem escuro, e um "Toque aqui" aponta o alvo. Nos formulários nada trava:
  o contorno mostra o campo vazio e, depois, o botão. Com letra grande, o alvo coberto rola
  até aparecer, e o texto do guia tem um limite de tamanho.
- Depois da primeira categoria, entram duas de exemplo, com itens (`TutorialExample`), e a coleção só
  fica pronta com dois itens. Os exemplos nunca vão para a conta.
- No treino, concluir um item não abre o "Como foi?" (`ItemsController.asksReview`).
- Os dados são de treino, só na memória (`TutorialSandbox`). No fim, a pessoa escolhe guardar
  tudo na conta ou descartar (`TrainingRecords`); quem pula descarta. O que o treino não
  troca por uma versão de treino vale para a conta de verdade; por isso o Perfil fica travado.
- O passo é descoberto pelo que já foi criado e pela tela aberta (`TutorialController`). Mudou
  o fluxo de uma dessas telas, confira o tutorial. Todo passo que trava a tela precisa ter um
  alvo alcançável, em qualquer ordem: se o item vai para outra categoria, o guia leva até ela.
  O toque só passa se cair mesmo no alvo.
- Sair antes do fim pede confirmação se a pessoa já criou algo (`TutorialExit`).
- Abre sozinho com a conta vazia, até a pessoa terminar ou pular (`TutorialLauncher`), e de novo pelo Perfil. Atalhos e funções extras não
  entram nele: ficam em Como usar o Trovero (`HowToUsePage`), no Perfil, uma lista para
  consultar. Cada recurso (`AppTip`) tem o passo a passo e um exemplo; os gestos dão para treinar
  ali, com itens que não são da conta. Recurso novo que ninguém adivinha entra nela.

Regras dos itens:
- Todo item tem uma categoria, com uma exceção: o item criado só para uma coleção
  pode não ter (`categoryId` opcional) e aparece como "Só nesta coleção".
- Embaixo do nome, as listas mostram o começo da descrição, em uma linha. Na
  coleção aberta, mostram a categoria.
- O status fica à direita; em item com foto, vai para uma linha própria embaixo,
  separado do nome e da descrição.
- Os status são sempre três. `Category.statusNames` guarda só os nomes que a pessoa
  mudou: vazio, ou a lista `null`, vale o padrão, que acompanha o idioma do app. O item
  guarda só o id do status. Mostre o nome sempre com `ItemStatus.nameIn`. Item sem
  categoria usa os nomes padrão.
- O status muda direto nas listas de itens (categoria, coleção e busca): tocar na
  pedra ou segurar o item abre a meia-lua. A pedra tem um fundo redondo para parecer
  tocável, pois ninguém adivinha o gesto.
- Quero muito (`Item.isWanted`) é uma marca só, sem níveis, para o que está Na lista. O
  símbolo é um anel com rubi, ao lado do nome, sempre nas mesmas cores. Marca-se no
  formulário, nos detalhes ou com dois toques no item da lista (`ItemTaps`); por isso, só
  itens Na lista esperam um instante antes de abrir. Se o item sair de Na lista, a marca
  some, mas continua guardada (`Item.isMostWanted`).
- As dicas dos atalhos (status e Quero muito) aparecem na terceira mudança pela tela do
  item e voltam a cada cinco. Usar o atalho recomeça a conta.
- Onde parei (`Item.progress`) é uma anotação curta, como "T2 E5". Só existe nas categorias
  com "Guardar onde parei" ligado (`Category.tracksProgress`, desligado por padrão) e só
  aparece em item Curtindo; na categoria aberta, entra no lugar da descrição. Desligar a
  opção esconde as anotações, sem apagar.
- Ao virar Concluído, o item guarda o dia e abre o painel "Como foi?", com
  reação, comentário e data. Tudo é opcional, e fechar não desfaz o status. Fica em
  `Item.review`, separado das observações, e continua guardado se o item sair de
  Concluído; a reação só aparece enquanto ele está concluído (`Item.reaction`).
- As reações (`ItemReaction`) contam uma pedra sendo lapidada: Detestei, Não curti, Ok,
  Gostei e Joia rara, salvas de 1 a 5. Na lista, a pedra da reação entra no lugar da do
  status, e o nome do status continua. Os desenhos têm poucas faces grandes, como o
  símbolo do app, e se distinguem só pela silhueta.
- Em uma categoria, a ordem padrão é: Curtindo, Na lista (Quero muito primeiro) e Concluído. O usuário pode
  trocar para reação (da melhor para a pior), mais recentes ou nome (`ItemOrder`); a escolha vale só para aquela
  categoria e fica no aparelho.
- A busca olha nome e descrição de todos os itens, sem diferenciar acentos nem
  maiúsculas, com filtros por status, categoria e coleção.
- "O que eu curto agora?" (`ItemDrawPage`) sorteia um item Na lista, da categoria, da coleção
  ou de tudo. O dado só aparece com dois ou mais. Todos têm a mesma chance, e nenhum repete
  até passar por todos (`ItemDrawController`). A animação sempre pode ser pulada, pelo botão
  Pular ou com um toque nas faixas.
- Compartilhar abre a `ShareCardPage`, com a prévia de um cartão em dois formatos (em pé e
  quadrado) e o envio pela lista de apps do celular. O cartão é uma imagem feita no
  aparelho, sempre igual: tema escuro, tamanho fixo e fonte normal. Nunca leva as
  observações; o comentário, só se a pessoa ligar na hora. São três:
  - Do ano (`JournalCard`), nas cores das três categorias com mais concluídos. Uma foto só,
    que a pessoa troca arrastando, da preferida para a que menos agradou
    (`JournalYear.withPhoto`).
  - Do item (`ItemCard`): a foto, o nome e a reação, ou o status se não houver reação.
  - Da coleção (`CollectionCard`): a capa, o nome e os primeiros itens. Coleção vazia não
    tem cartão.
- No topo do item, da categoria e da coleção, editar, excluir e o que se usa menos ficam no
  botão "⋯" (`AppHeader.menu`). À vista ficam só voltar, sortear e ordenar.
- Suas joias (`features/journal`) mostra, ano a ano, o que foi guardado e concluído, com as
  reações, as categorias e uma linha do tempo por mês. A faixa no Perfil resume o ano atual e
  usa a cor da categoria com mais concluídos. O ano vem do dia do "Como foi?"; concluído sem dia
  fica em "Sem data", no ano atual, e tocar nele abre o painel. É uma lembrança, não uma
  cobrança: sem metas nem sequência de dias.
- Excluir uma categoria exclui os itens dela.
- Excluir uma coleção exclui só os itens sem categoria que não estão em outra
  coleção; os demais continuam.
- As duas exclusões pedem confirmação antes.
- Excluir um item não pede: a tela fecha e um aviso oferece Desfazer por 5 segundos,
  que traz o item com a foto e as coleções (`LocalRepository.restore`). O aviso ocupa o
  lugar do botão "Novo item" (`AppNotice`).
- O item pode ter um link (`ItemLink`), que abre pelos detalhes. Ao compartilhar um
  texto ou link de outro app, o `ShareReceiver` abre um item novo já preenchido; sem
  conta, o conteúdo espera a pessoa entrar. A atividade do Android é `singleTask`, e
  quem recebe o compartilhar é a `ShareActivity`, que só repassa: alguns apps, como a
  Netflix, abririam uma segunda cópia do Trovero, e duas estragariam os dados.
- Uma imagem compartilhada vira a foto do item novo, reduzida como as da galeria.
- Com um link compartilhado, o `LinkPreviewRepository` busca o título e a imagem que a
  página publica (`og:title` e `og:image`) e completa o item, sem mexer no que a
  pessoa já mudou. Nem todo site deixa; aí, ou se o título não tiver nada a ver com o
  nome recebido, fica o que o outro app mandou.
- O item guarda os ids das coleções (`collectionIds`); a coleção não guarda itens.
- Tirar um item sem categoria da última coleção pede uma categoria para ele ou a
  exclusão.
- Coleções são listadas em faixas inclinadas, como categorias e itens. A cor não é
  escolhida: vem dos itens (`CollectionSummary.mainColors`). O fundo é a cor com
  mais itens; a segunda e a terceira ficam lado a lado à direita. Com foto, ela ocupa
  esse lugar, e o segundo tom da segunda cor vira uma face estreita encostada nela, fora
  do texto. O topo da coleção aberta usa as mesmas cores.
- Na coleção, cada item usa a cor da sua categoria, e faixas vizinhas da mesma cor
  variam o tom (`CategoryColor.mainBandOf`).
- Tocar em uma coleção nos detalhes do item leva à área Coleções, sem empilhar telas.

## Princípios

- Simples > esperto. Código que um humano lê rápido.
- Reutilize o que já existe em `lib/shared` antes de criar algo novo.
- Nada de cores, tamanhos ou espaçamentos "mágicos" espalhados: use o tema.
- Antes de adicionar um package, confirme que vale o custo e avise o dono.
- Testes: um por regra ou erro que valha a pena evitar, sem repetir o que outro já cobre.
  Ao tirar ou trocar uma função, tire também os testes dela.
- Textos: o tema de joias (lapidar, brilhar) aparece com leveza, só em boas-vindas e
  telas vazias, e sem perder a informação. Botões, nomes (item, categoria), erros e
  avisos de exclusão ficam literais.

## Arquitetura

- Feature First com MVC (Model View Controller). Cada feature tem três pastas:
  - `models/`: dados, regras e repositórios da feature.
  - `views/`: telas e widgets usados só por ela.
  - `controllers/`: estado e ações das telas (`ChangeNotifier`).
- As views são burras: enxutas, só com chamadas de widgets e de outras classes,
  sem lógica solta.
- Gerência de estado com `ChangeNotifier` e Provider.
- Rotas nomeadas.

## Estrutura

```
lib/
├── main.dart              # Ponto de entrada; providers globais e MaterialApp
├── initializer.dart       # Inicialização antes do runApp e rota inicial
├── app_routes.dart        # Mapa central de rotas nomeadas
├── l10n/                  # Textos do app: um arquivo .arb por idioma
├── features/
│   └── <feature>/         # auth, home, categories, items...
│       ├── models/
│       ├── views/
│       └── controllers/
└── shared/
    ├── utils.dart         # Formatação, validação e helpers (Utils)
    ├── theme/             # AppColors, AppSizes, AppTypography, AppTheme e ThemeController
    ├── models/            # Base dos registros (SyncRecord, SyncInfo) e ImageRef
    ├── firebase/          # UsageLog, UsageController, CrashReports e FeatureFlags
    ├── storage/           # LocalStorage (Hive), ImageStorage (fotos), SettingsRepository e LocalRepository
    ├── widgets/           # Componentes reutilizáveis (prefixo App*)
    └── network/           # HttpClient (dio) e HttpClientException
```

## Convenções

### Cores e tema
- Toda cor vem de `AppColors.of(context)` (ver `lib/shared/theme/app_colors.dart`).
  Nunca use `Color(0x...)` solto dentro de um widget.
- O `ThemeData` é montado em `lib/shared/theme/app_theme.dart`. Cores que o Material
  conhece (primary, surface, error...) são mapeadas lá; as demais
  (`success`, `warning`, `textSecondary`) só existem em `AppColors`.
- Cores e ícones que uma categoria pode ter: `CategoryColor` e `CategoryIcon`. Os
  nomes dos valores são salvos nos dados: não renomeie nem remova. Um ícone que sai da
  escolha vai para `CategoryIcon._retired`, e só as categorias que já o usam o veem.
- O topo da categoria usa as mesmas duas cores da faixa dela na tela inicial. Os
  itens alternam entre duas combinações da mesma cor (`CategoryColor.tint`).
- Ícone do app: as camadas ficam em `assets/icon`. Depois de mudar uma, rode
  `dart run flutter_launcher_icons`.
- Ícones: `LucideIcons`, os mesmos das telas desenhadas.
- Light/dark: toda cor nova deve ter valor nas duas paletas.
- O tema é escolhido no Perfil (Sistema, Claro ou Escuro) e fica salvo no aparelho.
  O padrão é seguir o dispositivo (`ThemeMode.system`, no
  `ThemeController`).
- Espaçamentos e medidas vêm de `AppSizes`; textos, do `Theme.of(context).textTheme`
  (montado em `lib/shared/theme/app_typography.dart`).

### Textos e idiomas
- Todo texto que a pessoa lê, ou que o leitor de tela fala, fica em
  `lib/l10n/app_pt.arb`. Nunca escreva um texto direto em um widget. Na tela, use
  `context.l10n.save`.
- O Flutter gera o código em `lib/l10n/generated` ao compilar, ou com
  `flutter gen-l10n`. Não edite essa pasta.
- Models e controllers não guardam textos prontos: recebem `AppLocalizations` por
  parâmetro (`labelIn(l10n)`, `validateName(l10n, value)`) ou devolvem um valor que a
  view traduz, como `AuthFailure`.
- Cada chave é uma frase inteira. Não monte frases com pedaços: a ordem das palavras
  muda em outros idiomas. Quantidades usam `plural`.
- A chave diz o papel do texto, não as palavras. Textos iguais com sentidos diferentes
  têm chaves separadas ("Na lista" do status e "Na lista" da prévia da foto).
- Texto temático ou ambíguo leva uma `description`, para quem for traduzir.
- Idiomas: português, inglês e espanhol (neutro, da América Latina), um `.arb` para
  cada. Texto novo entra nos três; um teste confere. As traduções são adaptadas, não
  literais, e o dono aprova as frases com personalidade.
- O idioma é escolhido no Perfil (`LocaleController`) e fica salvo no aparelho. O padrão
  é seguir o celular; em um idioma que o app não tem, vale o inglês.
- Idioma novo entra também em `android/app/src/main/res/xml/locales_config.xml`.
- O que a pessoa escreveu nunca é traduzido. Mensagens de registro (log) ficam no
  código.

### Responsividade
- O app fica travado na vertical (`screenOrientation`, no `AndroidManifest.xml`).
- Toda tela deve funcionar de 320 px a tablet e com fonte grande, e com
  qualquer quantidade de dados: nenhum, poucos ou muitos.
- Formulários têm largura máxima (`AppSizes.maxContentWidth`); listas usam a
  largura toda.
- Tela sem campo de texto usa `resizeToAvoidBottomInset: false`: às vezes o Android
  avisa tarde que o teclado fechou, e a tela ficaria cortada.
- O corpo de toda tela fica em um `SafeArea(bottom: false)`: nada passa por baixo da
  hora e da bateria. Embaixo, cada tela soma o espaço da barra de navegação.

### Movimento
- Rápido: até uns 300 ms. Uma placa que abre ou recolhe leva 400 ms, para dar para
  acompanhar (`AppFacetPlate.foldDuration`). Quem desligou as animações no celular vê a troca direta
  (`MediaQuery.disableAnimationsOf`).
- Toda tela entra pelo `AppPageTransitions`. A faixa tocada cresce até virar o topo da
  tela e volta ao lugar dela (`AppBandHero`). Ao excluir ou fechar várias telas de uma
  vez, navegue dentro de `AppBandHero.skip`.
- Para o dono julgar uma animação, instale a versão otimizada
  (`flutter build apk --profile`): a de debug é mais lenta que o app real.
- Listas puxadas além do fim acompanham o dedo e voltam (`AppScrollBehavior`). Não use o
  efeito de esticar do Android: os recortes das fotos vazam nele.

### Componentes (`lib/shared/widgets`)
- Nome com prefixo `App` (ex.: `AppButton`, `AppCard`).
- Um componente por arquivo, em `snake_case` (`app_button.dart`).
- Parâmetros: **o mínimo obrigatório**, o resto opcional com valor padrão
  sensato. O dev deve conseguir usar o widget passando quase nada.

Para criar um novo:
1. Crie `lib/shared/widgets/app_<nome>.dart`.
2. Use `StatelessWidget` sempre que possível, desde que isso não aumente a
   complexidade à toa.
3. Pegue as cores com `AppColors.of(context)`.
4. Obrigatórios no construtor; opcionais com padrão.
5. Registre em "Componentes existentes", abaixo.

### Rotas
- Cada tela expõe sua própria `static const route` e é registrada em
  `AppRoutes.routes`.
- Navegue com `Navigator.pushNamed(context, MinhaPage.route)`; dados vão em
  `arguments` e são lidos no builder da rota.

### Controllers e providers
- Controllers globais ficam no `MultiProvider` de `lib/main.dart`; os de uma
  feature específica podem ser providos na própria rota.

### Inicialização
- O que precisa rodar antes da UI entra em `Initializer.init()`, não na `main`.
- Nas versões de teste (debug e profile), a tela do celular não apaga
  (`wakelock_plus`); no app publicado, sim.

### Dados e offline
- O backup do Android fica desligado: ao reinstalar, ele traria dados velhos, e quem guarda
  tudo é a conta.
- Tudo é gravado primeiro no celular, com Hive CE. Não use SQLite nem Drift.
- Views e controllers nunca acessam o Hive direto: a view fala com o controller,
  e o controller com o repositório.
- Preferências do aparelho (como o tema) ficam no `SettingsRepository`.
- Fotos: arquivos na pasta do app, pelo `ImageStorage`; o registro guarda só o
  `ImageRef`. A foto fica inteira, e o recorte (`PhotoCrop`) é salvo à parte, para
  poder ser refeito. Da galeria ou de outro app, ela é reduzida no
  Android (`ReducedPhoto`), para economizar a nuvem, e perde o que a câmera grava junto,
  como a data e o local. O `LocalPhotoRepository` apaga a foto trocada, removida ou de item
  excluído, em itens e coleções.
- Dados de exemplo (mocks) usam os mesmos modelos e repositórios do app real.
- Registros estendem `SyncRecord` e repositórios estendem `LocalRepository`, que
  já cuida de datas, pendência e exclusão (marca o registro, não apaga).
  Ao receber a marca, o banco apaga o conteúdo do registro (`keep_latest`). Coluna nova com
  algo que a pessoa escreve entra nessa lista.
- Todo registro tem `id` único (UUID) e o bloco `sync`: `createdAt`,
  `updatedAt`, `deletedAt` e `isPending`.
- Os registros vão para a nuvem sozinhos (ver abaixo). Views e controllers não
  precisam fazer nada: basta gravar pelo repositório.

### Conta e nuvem (Supabase)
- A conta passa pelo `AuthRepository`, o único que fala com o login do Supabase. As
  falhas chegam como `AuthFailure`, e a tela mostra `messageIn(l10n)`.
- Entrar com o Google usa o painel do Android (`google_sign_in`) e entrega a identidade ao
  Supabase. No Google Cloud há um cliente "Web", cujo ID vai no `.env`, e um "Android" para
  cada assinatura do app (SHA-1): a de testes e a da Google Play. Use sempre o
  painel completo (`authenticate`): o discreto só mostra uma conta.
- Quem cria a conta confirma o e-mail com um código (`ConfirmEmailPage`). Quem parou no meio
  cai na mesma tela ao tentar entrar. O modelo é o `supabase/email_confirmar_conta.html`.
- Excluir a conta, no fim do Perfil, apaga as fotos e depois a conta, pela função
  `delete_account` do banco; os registros vão junto. Se a nuvem falhar, nada muda no aparelho.
  O botão de confirmar fica travado por 5 segundos (`waitSeconds`), contra o toque por impulso.
- Recuperar a senha tem três etapas: e-mail, código e senha nova (`RecoverStep`). O código
  abre a conta no Supabase, mas a pessoa só entra no app depois da senha nova.
- O código é enviado por e-mail e digitado no app, em vez de um link: funciona
  mesmo com o e-mail aberto em outro aparelho. O texto do e-mail está em
  `supabase/email_recuperar_senha.html` e é colado no painel do Supabase.
- Os e-mails saem no idioma guardado na conta (`AccountLanguage` o mantém em dia); sem ele,
  em inglês. O texto dos três idiomas fica no mesmo modelo, e o assunto é um só.
- A sessão fica salva no aparelho: quem já entrou abre direto na Home, também sem
  internet.
- `SyncRepository` envia os registros pendentes (a foto antes) e baixa os que mudaram;
  se um mudou nos dois lados, vale a alteração mais recente. O `SyncController` faz
  isso ao abrir o app, ao voltar para ele e 2 segundos depois de cada alteração.
- Cada resposta da nuvem demora: peça tudo de uma vez, não em fila. As fotos são
  baixadas depois dos registros, e o `AppPhoto` mostra cada uma quando ela chega.
- Uma vez por semana, depois de sincronizar, `SyncRepository.cleanPhotos` apaga da nuvem as
  fotos que nenhum registro usa. As de menos de um dia ficam, porque o registro delas pode
  ainda estar a caminho. Um registro novo com foto precisa entrar nessa conta.
- Sem rede, ou se a nuvem falhar duas vezes seguidas, uma faixa fica no topo de todas
  as telas até sincronizar. Ao salvar na nuvem, aparece um selo rápido. Quem decide é
  o `SyncController`, pelo `SyncNoticeController`; a rede vem do `NetworkMonitor`.
- Campo novo em um registro precisa da coluna de mesmo nome no banco (`iconKey` vira
  `icon_key`): o `CloudRow` converte sozinho.
- Os dados do aparelho são de uma conta só (`AccountStorage`). Ao sair dela, tudo é
  apagado do aparelho, menos o tema e o idioma. Antes, o app tenta enviar o que falta e avisa se
  algo vai se perder.
- O banco está em `supabase/schema.sql`. Toda mudança nele vira também um arquivo
  SQL na pasta `supabase/`, para o dono rodar no SQL Editor **antes** de instalar a versão
  que a usa: sem a coluna, a sincronização falha. Depois de rodado, o arquivo sai, porque o
  `schema.sql` já tem tudo.
- A URL e a chave pública ficam no `.env`, fora do Git, e entram no app ao compilar
  (`SupabaseConfig`). Todo `flutter run` e `flutter build` precisa de
  `--dart-define-from-file=.env`; o botão do VS Code já usa. O modelo é o `.env.example`.
- Nunca use a chave secreta nem a `service_role`, nem no `.env`: tudo o que está nele vai
  dentro do app.
- Os testes usam conta e nuvem falsas (`test/fake_auth_repository.dart` e
  `test/fake_cloud_repository.dart`).

### Firebase e privacidade
- Fica em `lib/shared/firebase` e nunca é essencial: sem ele, o app funciona igual.
- **Nada é registrado sem permissão.** A `UsageConsentSheet` pergunta uma vez, antes do
  tutorial, com as duas respostas no mesmo destaque; o Perfil muda depois. A escolha é
  da conta: sair dela apaga a resposta (`UsageController`).
- Uso (`UsageLog`): só os eventos de `UsageEvent`, com opções do app, sim ou não e
  quantidades. Nunca um texto da pessoa, nem id, e-mail ou nome; a classe recusa
  textos. Evento novo entra também na política de privacidade.
- O treino do tutorial só registra os passos, não o que é criado nele: os controllers
  usam `NoUsageLog` por padrão.
- Falhas (`CrashReports`): vão só o tipo do erro e o lugar, sem a mensagem.
- `FeatureFlags` (Remote Config): cada função tem um padrão no código. Não protegem o que
  é pago ou limitado: isso é conferido também no banco.
- O identificador de publicidade fica desligado no `AndroidManifest.xml`.
- A política de privacidade abre pelo Perfil, pela pergunta sobre o uso e pela `PrivacyNote`, que
  também diz a idade mínima, onde uma conta pode ser criada. O endereço fica em `PrivacyPolicy`.
- O `google-services.json` fica em `android/app`, fora do Git; sem ele o app não compila.

### Rede
- Requisições passam pelo `HttpClient`; não use `Dio` direto. A exceção é o Supabase,
  que usa a própria biblioteca.
- Falhas de requisição chegam como `HttpClientException`. A `message` é para o
  registro do app, não para a tela.

### Formatação e validação
- Moeda, máscaras e validações (CPF, CNPJ, e-mail...): veja `Utils` antes de escrever
  uma função nova. Ele formata sempre em `pt_BR`; data que aparece na tela vai no
  `.arb`, com `format`, para seguir o idioma.

## Componentes existentes

- `AppButton`: botão em pílula, preenchido ou `outlined`.
- `AppTextField`: campo com o rótulo dentro da caixa, validação opcional e várias linhas (`maxLines`). Com `obscureText`, é um campo de senha, com o olho para mostrar.
- `AppHeader`: cabeçalho colorido com voltar, título e subtítulo; `style` muda a base (`slanted`, `flat`) ou deixa mais alto (`hero`); com `photo` ou `coverColors`, a foto ou as cores ficam no topo. `actions` são os ícones à vista; `menu`, a lista do botão "⋯".
- `AppFormPage`: estrutura das telas de formulário, com fechar, prévia e botão fixo.
- `AppSegmentedPicker`: escolha entre poucas opções, lado a lado.
- `AppSwitchTile`: opção de ligar e desligar, com uma explicação.
- `AppChoiceTile`: preferência em uma linha, com a escolha atual; tocar abre as opções.
- `AppLinkTile`: linha que abre outra tela, com ícone e valor opcional; a base do `AppChoiceTile`.
- `AppPhoto`: foto que preenche o espaço a partir do recorte escolhido, leve para listas.
- `PhotoPicker` (em `features/photos`): escolher, ajustar, trocar ou remover uma foto; abre a `PhotoCropPage`.
- `AppLogo`: símbolo do Trovero.
- `AppPageTitle`: título das áreas da barra de baixo, com ações.
- `AppFittedTitle`: título que diminui até caber, sem quebrar palavras.
- `AppBand`: faixa inclinada, a forma base das listas; com `photo` ou `coverColors`, a foto ou as cores viram uma faceta à direita.
- `AppBandHero`: liga uma faixa ao topo da tela que ela abre, pelo id do registro. O meio do caminho é desenhado pelo `AppBandFlight`.
- `AppBandContent`: ícone, nome e resumo dentro de uma faixa.
- `AppFacets`: cores lado a lado, com cortes inclinados.
- `AppBandList`: faixas encaixadas, para qualquer quantidade. A última sempre termina inclinada, com o fundo aparecendo embaixo. Uma linha sutil separa as faixas. Com `id`, a faixa desliza ao mudar de lugar e vira o topo da tela que abre.
- `AppGhostBands`: faixas apagadas para telas vazias.
- `AppInviteBand`: convite para uma ação em uma área vazia, como criar o primeiro registro.
- `AppLoadingBands`: esqueleto de uma lista enquanto ela carrega, com um brilho que passa (`skeletonizer`).
- `FirstLoadView` (em `features/sync`): o que uma área mostra até os dados da conta chegarem ao aparelho.
- `AppFloatingButton`: em volta de uma lista, o botão de adicionar acima da barra de baixo; ao descer a lista, fica só o "+".
- `AppNotice`: aviso rápido embaixo da tela, com ícone e uma ação opcional. Use sempre ele, nunca um `SnackBar` direto.
- `AppFacetPlate`: placa inclinada com o ícone em uma faceta, a forma do botão de adicionar e dos avisos.
- `AppFacetCircle`: círculo com um ícone e uma faceta no canto, para mostrar que uma faixa abre outra tela.
- `AppIconButton`: botão só com ícone.
- `AppConfirmDialog`: confirmação antes de excluir uma categoria ou coleção, ou sair da conta. Com `waitSeconds`, o botão começa travado.
- `AppOptionsSheet`: painel de baixo com uma lista de opções.
- `AppChip`: opção em pílula, para filtros e escolhas.
- `AppSearchField`: campo de busca em pílula, com botão de limpar.
- `PrivacyNote` (em `features/auth`): idade mínima e link da política, nas telas que criam conta.
- `UsageConsentSheet` (em `features/profile`): a pergunta sobre registrar o uso e as falhas.
- `SyncStatusTile` (em `features/sync`): diz se está tudo salvo na nuvem.
- `SyncNotices` (em `features/sync`): em volta do app, a faixa fixa de problema de conexão e o selo rápido "Salvo na nuvem".
- `HomeBottomBar` (em `features/home`): barra de baixo, com a faceta que desliza até a área escolhida. Fica parada entre as telas que a têm, por ser um `Hero`.
- `HomeTabMotion` (em `features/home`): em volta do app, a posição dessa faceta, igual em todas as telas.
- `HomeTabPages` (em `features/home`): as áreas lado a lado, que deslizam ao tocar na barra. Deslizar o dedo não troca de área: atrapalharia o gesto de voltar do Android.
- `HomeTabIcon` (em `features/home`): ícone de uma área, em linha ou lapidado.
- `ItemStatusIcon` e `ItemStatusPicker` (em `features/items`): pedra do status e a caixa de escolha, que em Na lista mostra também o Quero muito.
- `ItemStatusArea` (em `features/items`): em volta de um item da lista, abre a meia-lua ao segurar.
- `ItemStatusButton` (em `features/items`): pedra do status que abre a meia-lua com um toque, dentro da `ItemStatusArea`.
- `ItemStatusWheel` (em `features/items`): a meia-lua com os três status.
- `ItemWantedIcon` e `ItemWantedMark` (em `features/items`): o anel de Quero muito, sozinho e ao lado do nome.
- `ItemProgressSection` e `ItemProgressSheet` (em `features/items`): Onde parei nos detalhes e o painel para anotar.
- `ItemReactionIcon` (em `features/items`): desenho das cinco pedras; com `isVivid`, colorido, para tamanhos grandes.
- `ItemReactionStone` e `ItemReactionPicker` (em `features/items`): pedra grande que muda de forma e faixa de facetas para arrastar.
- `ItemReviewSheet` e `ItemReviewSection` (em `features/items`): painel "Como foi?" e o resumo dele nos detalhes.
- `ItemDrawReel` (em `features/items`): roleta de faixas que para no item sorteado.
- `ItemDrawWinner` (em `features/items`): o sorteado, uma faixa que se abre e mostra a foto grande, ou o ícone da categoria em uma pedra.
- `GemBurstPainter` (em `features/items`): raios e brilhos dos momentos especiais, como a Joia rara e o sorteio.
- `ItemCategoryPicker` (em `features/items`): escolha da categoria, com atalho para criar outra.
- `ItemTile` (em `features/items`): linha compacta de um item, na busca e na escolha de itens (`isSelected`).
- `ShareCardFrame` e `ShareCardSignature` (em `features/share`): moldura que transforma um cartão em imagem e o símbolo do app no pé dele.
- `ShareCardPhotos` e `ShareCardPhotoPicker` (em `features/share`): a foto do cartão, que troca ao arrastar, e as setas que contam isso fora dele.
- `ShareCardBandClipper` e `ShareCardSideClipper` (em `features/share`): os recortes inclinados dos cartões.
- `JournalBand` (em `features/journal`): resumo do ano no Perfil, que abre a tela Suas joias.
- `JournalItemList` (em `features/journal`): itens concluídos em faixas, com a pedra e o dia.
- `ItemCollectionsSection` (em `features/collections`): coleções de um item, com o botão de mudar.
- `TutorialIntro` (em `features/tutorial`): a explicação que abre o tutorial.
- `TutorialGuide` e `TutorialProgress` (em `features/tutorial`): o guia do tutorial e as facetas que contam as partes.
- `TutorialSpotlight` (em `features/tutorial`): escurece o app e deixa tocável só o alvo do passo, com o "Toque aqui"; nos formulários, só contorna o que falta.
- `TutorialSandbox` (em `features/tutorial`): troca os dados da conta por outros de treino.
- `TipPractice` e `TipExample` (em `features/tutorial`): lista de treino de um gesto e exemplo parado de um recurso, nas telas de Como usar.
- `TutorialLauncher` (em `features/tutorial`): em volta da Home, abre o tutorial para quem está começando.
