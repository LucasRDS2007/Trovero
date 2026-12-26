// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get languageName => 'Português';

  @override
  String get cancel => 'Cancelar';

  @override
  String confirmWait(int seconds) {
    return 'Espere $seconds s';
  }

  @override
  String get close => 'Fechar';

  @override
  String get back => 'Voltar';

  @override
  String get save => 'Salvar';

  @override
  String get loading => 'Carregando';

  @override
  String get logoLabel => 'Símbolo do Trovero';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String get searchYourItems => 'Buscar nos seus itens';

  @override
  String get nameLabel => 'Nome';

  @override
  String get descriptionOptional => 'Descrição (opcional)';

  @override
  String deleteTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get cannotUndo => 'Não dá para desfazer.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
      zero: 'Nenhum item',
    );
    return '$_temp0';
  }

  @override
  String get loginTagline => 'Comece a lapidar seus interesses.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'voce@email.com';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String get passwordHint => 'Sua senha';

  @override
  String newPasswordHint(int count) {
    return 'Pelo menos $count caracteres';
  }

  @override
  String get signIn => 'Entrar';

  @override
  String get signingIn => 'Entrando...';

  @override
  String get continueWithGoogle => 'Continuar com Google';

  @override
  String get signUp => 'Criar conta';

  @override
  String get signingUp => 'Criando conta...';

  @override
  String get forgotPassword => 'Esqueci minha senha';

  @override
  String get signUpTagline => 'Tudo o que você quer, num lugar só';

  @override
  String get personNameHint => 'Como quer ser chamado';

  @override
  String get signUpCloudNote =>
      'Suas joias ficam salvas na nuvem e também abrem sem internet.';

  @override
  String get personNameRequired => 'Informe seu nome.';

  @override
  String get emailRequired => 'Informe seu e-mail.';

  @override
  String get emailInvalid => 'Confira o e-mail digitado.';

  @override
  String get passwordRequired => 'Informe sua senha.';

  @override
  String passwordTooShort(int count) {
    return 'Use pelo menos $count caracteres.';
  }

  @override
  String get authInvalidCredentials => 'E-mail ou senha incorretos.';

  @override
  String get authEmailInUse => 'Já existe uma conta com este e-mail.';

  @override
  String get authWeakPassword =>
      'Esta senha é fácil de descobrir. Escolha outra.';

  @override
  String get authEmailNotAccepted => 'Não foi possível usar este e-mail.';

  @override
  String get authEmailDisabled =>
      'O acesso por e-mail está desligado no momento.';

  @override
  String get authEmailNotConfirmed => 'Confirme seu e-mail antes de entrar.';

  @override
  String get authTooManyAttempts =>
      'Muitas tentativas seguidas. Espere um pouco e tente de novo.';

  @override
  String get authUnknown => 'Algo deu errado. Tente de novo.';

  @override
  String get authOffline =>
      'Sem conexão. Confira sua internet e tente de novo.';

  @override
  String get authServerError =>
      'Nosso servidor não conseguiu concluir. Tente de novo em alguns minutos.';

  @override
  String get authGoogleUnavailable =>
      'Não foi possível entrar com o Google. Tente de novo ou use seu e-mail.';

  @override
  String get confirmEmailTitle => 'Confirmar e-mail';

  @override
  String confirmEmailNote(String email) {
    return 'Enviamos um código para $email. Confira também o spam.';
  }

  @override
  String get recoverTitle => 'Recuperar senha';

  @override
  String get recoverEmailTagline => 'Receba um código no seu e-mail';

  @override
  String get codeTagline => 'Digite o código que você recebeu';

  @override
  String get recoverPasswordTagline => 'Agora, crie uma senha nova';

  @override
  String get codeConfirm => 'Confirmar código';

  @override
  String get codeConfirming => 'Conferindo...';

  @override
  String get recoverSendCode => 'Enviar código';

  @override
  String get recoverSendingCode => 'Enviando...';

  @override
  String recoverCodeNote(String email) {
    return 'Se existir uma conta com $email, o código chega em instantes. Confira também o spam.';
  }

  @override
  String get codeLabel => 'Código';

  @override
  String get codeHint => 'O que chegou no e-mail';

  @override
  String get codeInvalid => 'Digite só os números do código.';

  @override
  String get newPasswordLabel => 'Senha nova';

  @override
  String get recoverSave => 'Salvar senha nova';

  @override
  String get recoverSaving => 'Salvando...';

  @override
  String get codeResend => 'Enviar outro código';

  @override
  String codeResendIn(int seconds) {
    return 'Enviar outro código em $seconds s';
  }

  @override
  String get codeChangeEmail => 'Usar outro e-mail';

  @override
  String get authInvalidCode =>
      'Código errado ou vencido. Confira ou peça outro.';

  @override
  String get authSamePassword => 'A senha nova precisa ser diferente da atual.';

  @override
  String get categories => 'Categorias';

  @override
  String get newCategory => 'Nova categoria';

  @override
  String get editCategory => 'Editar categoria';

  @override
  String get createCategory => 'Criar categoria';

  @override
  String get deleteCategory => 'Excluir categoria';

  @override
  String get searchEverything => 'Buscar em tudo';

  @override
  String get categoriesEmptyTitle => 'Crie sua primeira categoria';

  @override
  String get categoriesEmptyMessage =>
      'Livros, filmes, lugares. Você escolhe o tema e lapida do seu jeito.';

  @override
  String get categoryEmpty =>
      'Nada por aqui ainda. Toque em Novo item para começar a lapidar.';

  @override
  String get categoryNameHint => 'Dê um nome';

  @override
  String get categoryNameRequired => 'Dê um nome para a categoria.';

  @override
  String get categoryNamePreview => 'Nome';

  @override
  String get categoryIcon => 'Ícone';

  @override
  String get categoryColor => 'Cor';

  @override
  String deleteCategoryMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Os $count itens desta categoria também serão excluídos e vão sair das suas coleções. Não dá para desfazer.',
      one:
          'O item desta categoria também será excluído e vai sair das suas coleções. Não dá para desfazer.',
      zero: 'Ela não tem itens. Não dá para desfazer.',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Excluir categoria e itens',
      one: 'Excluir categoria e item',
      zero: 'Excluir categoria',
    );
    return '$_temp0';
  }

  @override
  String get changeOrder => 'Mudar ordem';

  @override
  String get orderBy => 'Ordenar por';

  @override
  String get orderByStatus => 'Status';

  @override
  String get orderByRecent => 'Mais recentes';

  @override
  String get orderByName => 'Nome';

  @override
  String get orderByReaction => 'Reação';

  @override
  String summaryEnjoying(int count, String item) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, curtindo $item',
      one: '1 item, curtindo $item',
    );
    return '$_temp0';
  }

  @override
  String summaryAllOnList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, todos na lista',
      one: '1 item, na lista',
    );
    return '$_temp0';
  }

  @override
  String summaryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, tudo concluído',
      one: '1 item, concluído',
    );
    return '$_temp0';
  }

  @override
  String summarySomeOnList(int count, int onList) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, $onList na lista',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomEnjoying(int count, String status, String item) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, $status $item',
      one: '1 item, $status $item',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomSingle(String status) {
    return '1 item, $status';
  }

  @override
  String summaryCustomAllOnList(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, todos em \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomAllDone(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, tudo em \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomSomeOnList(int count, int onList, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, $onList em \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String get colorAqua => 'Água-marinha';

  @override
  String get colorBlue => 'Safira';

  @override
  String get colorIndigo => 'Tanzanita';

  @override
  String get colorPurple => 'Ametista';

  @override
  String get colorPink => 'Quartzo-rosa';

  @override
  String get colorRed => 'Rubi';

  @override
  String get colorOrange => 'Coral';

  @override
  String get colorYellow => 'Âmbar';

  @override
  String get colorLime => 'Peridoto';

  @override
  String get colorGreen => 'Esmeralda';

  @override
  String get iconBook => 'Livro';

  @override
  String get iconMovie => 'Filme';

  @override
  String get iconTv => 'Série';

  @override
  String get iconPopcorn => 'Pipoca';

  @override
  String get iconTheater => 'Teatro';

  @override
  String get iconTicket => 'Ingresso';

  @override
  String get iconMusic => 'Música';

  @override
  String get iconGame => 'Jogo';

  @override
  String get iconRestaurant => 'Restaurante';

  @override
  String get iconCoffee => 'Café';

  @override
  String get iconTravel => 'Viagem';

  @override
  String get iconPhoto => 'Foto';

  @override
  String get iconCourse => 'Curso';

  @override
  String get iconWorkout => 'Treino';

  @override
  String get iconShopping => 'Compras';

  @override
  String get statusOnList => 'Na lista';

  @override
  String get statusEnjoying => 'Curtindo';

  @override
  String get statusDone => 'Concluído';

  @override
  String get statusTitle => 'Status';

  @override
  String statusSemantics(String status) {
    return 'Status: $status';
  }

  @override
  String get changeStatusHint => 'mudar o status';

  @override
  String get tracksProgress => 'Guardar onde parei';

  @override
  String get tracksProgressHelp =>
      'Para séries, livros e jogos: anote o episódio, a página ou a fase.';

  @override
  String get statusNamesTitle => 'Status (opcional)';

  @override
  String get statusNamesHelp =>
      'Dê outros nomes aos status desta categoria. Por exemplo: Quero ler, Lendo e Lido.';

  @override
  String get statusNameBefore => 'Antes de começar';

  @override
  String get statusNameDuring => 'Durante';

  @override
  String get statusNameAfter => 'Depois de terminar';

  @override
  String get statusNamesRepeated => 'Use um nome diferente para cada status.';

  @override
  String get newItem => 'Novo item';

  @override
  String newItemIn(String collection) {
    return 'Novo item em $collection';
  }

  @override
  String get editItem => 'Editar item';

  @override
  String get saveItem => 'Salvar item';

  @override
  String get deleteItem => 'Excluir item';

  @override
  String itemDeleted(String name) {
    return '“$name” foi excluído.';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String get draw => 'Sortear';

  @override
  String get drawTitle => 'O que eu curto agora?';

  @override
  String get drawSkip => 'Pular';

  @override
  String get drawEnjoyNow => 'Curtir agora';

  @override
  String drawMarkAs(String status) {
    return 'Marcar como $status';
  }

  @override
  String get drawAgain => 'Sortear outro';

  @override
  String drawEnjoying(String name, String status) {
    return '“$name” agora está em $status.';
  }

  @override
  String get itemNameHint => 'O que você quer descobrir?';

  @override
  String get itemNameRequired => 'Dê um nome para o item.';

  @override
  String get itemNamePreview => 'Nome do item';

  @override
  String get itemDescriptionHint => 'Quem indicou, por que quer ver';

  @override
  String get linkOptional => 'Link (opcional)';

  @override
  String get linkHint => 'Trailer, loja, receita';

  @override
  String get linkInvalid => 'Confira o link. Exemplo: youtube.com';

  @override
  String get fetchingLink => 'Buscando título e foto...';

  @override
  String openLink(String site) {
    return 'Abrir $site';
  }

  @override
  String get openLinkFailed => 'Não foi possível abrir esse link.';

  @override
  String get notesOptional => 'Observações (opcional)';

  @override
  String get notesHint => 'O que você não quer esquecer';

  @override
  String get notes => 'Observações';

  @override
  String get addNotes => 'Adicionar observações';

  @override
  String get description => 'Descrição';

  @override
  String get category => 'Categoria';

  @override
  String get newCategoryShort => 'Nova';

  @override
  String get categoryRequired => 'Escolha uma categoria.';

  @override
  String get withoutCategory => 'Sem categoria';

  @override
  String get onlyInCollection => 'Só em coleção';

  @override
  String get onlyInCollections => 'Só em coleções';

  @override
  String get onlyInThisCollection => 'Só nesta coleção';

  @override
  String onlyInNamedCollection(String collection) {
    return 'Só em $collection';
  }

  @override
  String get statusShortcutTip =>
      'Dica: segure o item na lista para mudar mais rápido.';

  @override
  String get wanted => 'Quero muito';

  @override
  String get wantedShortcutTip =>
      'Dica: na lista, toque duas vezes no item para marcar Quero muito.';

  @override
  String get progress => 'Onde parei';

  @override
  String get addProgress => 'Anotar onde parei';

  @override
  String get progressQuestion => 'Onde você parou?';

  @override
  String get progressHint => 'T2 E5, página 120, fase 3';

  @override
  String get reviewTitle => 'Como foi?';

  @override
  String get reviewPrompt => 'Arraste para lapidar';

  @override
  String get reactionHated => 'Detestei';

  @override
  String get reactionDisliked => 'Não curti';

  @override
  String get reactionOk => 'Ok';

  @override
  String get reactionLiked => 'Gostei';

  @override
  String get reactionLoved => 'Joia rara';

  @override
  String get commentOptional => 'Comentário (opcional)';

  @override
  String get commentHint => 'O que você achou';

  @override
  String doneOn(String status, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$status em $dateString';
  }

  @override
  String get doneOnQuestion => 'Quando foi?';

  @override
  String get addDate => 'Adicionar data';

  @override
  String get removeDate => 'Tirar data';

  @override
  String get usePhoto => 'Usar foto';

  @override
  String get changePhoto => 'Mudar foto';

  @override
  String get adjustPhoto => 'Ajustar foto';

  @override
  String get replacePhoto => 'Trocar foto';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get photo => 'Foto';

  @override
  String get photoFailed => 'Não foi possível abrir essa foto.';

  @override
  String get photoCropHelp => 'Arraste a foto e use dois dedos para aproximar.';

  @override
  String get photoInList => 'Na lista';

  @override
  String zoomPercent(int percent) {
    return 'Zoom de $percent%';
  }

  @override
  String get collections => 'Coleções';

  @override
  String get newCollection => 'Nova coleção';

  @override
  String get editCollection => 'Editar coleção';

  @override
  String get createCollection => 'Criar coleção';

  @override
  String get deleteCollection => 'Excluir coleção';

  @override
  String get collectionsEmptyTitle => 'Crie sua primeira coleção';

  @override
  String get collectionsEmptyMessage =>
      'Férias, noite com a galera. Itens de categorias diferentes também brilham juntos.';

  @override
  String get collectionEmpty =>
      'Nada por aqui ainda. Toque em Adicionar itens para escolher os primeiros.';

  @override
  String get searchCollections => 'Buscar coleção';

  @override
  String get closeSearch => 'Fechar busca';

  @override
  String get searchCollectionsHint => 'Buscar nas suas coleções';

  @override
  String get noCollectionFound =>
      'Nenhuma coleção encontrada. Tente outra palavra.';

  @override
  String get collectionNameHint => 'Férias, noite com a galera';

  @override
  String get collectionNameRequired => 'Dê um nome para a coleção.';

  @override
  String get collectionNamePreview => 'Nome da coleção';

  @override
  String get collectionDescriptionHint => 'Para que serve esta coleção';

  @override
  String get useCover => 'Usar foto na capa';

  @override
  String get changeCover => 'Mudar capa';

  @override
  String get addItems => 'Adicionar itens';

  @override
  String addTo(String collection) {
    return 'Adicionar a $collection';
  }

  @override
  String addItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count itens',
      one: 'Adicionar 1 item',
      zero: 'Escolha os itens',
    );
    return '$_temp0';
  }

  @override
  String get createNewItem => 'Criar um item novo';

  @override
  String get nothingFound => 'Nada encontrado. Tente outra palavra.';

  @override
  String get noItemsToAdd => 'Não há outros itens para adicionar.';

  @override
  String get whichCollections => 'Em quais coleções?';

  @override
  String get addToCollection => 'Adicionar a uma coleção';

  @override
  String get changeCollections => 'Mudar coleções';

  @override
  String onlyExistsIn(String collection) {
    return 'Ele só existe em $collection';
  }

  @override
  String get whichCategory => 'Para qual categoria ele vai?';

  @override
  String collectionDeletesOne(String item) {
    return '“$item” só existe aqui e será excluído junto.';
  }

  @override
  String collectionDeletesMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens só existem aqui e serão excluídos junto.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsInApp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os $count itens dela continuam no app.',
      one: 'O item dela continua no app.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsInCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os $count itens dela continuam nas categorias deles.',
      one: 'O item dela continua na categoria dele.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsOthersInApp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os outros $count itens continuam no app.',
      one: 'O outro item continua no app.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsOthersInCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os outros $count itens continuam nas categorias deles.',
      one: 'O outro item continua na categoria dele.',
    );
    return '$_temp0';
  }

  @override
  String get searchNothingFound =>
      'Nada encontrado. Tente outra palavra ou tire um filtro.';

  @override
  String get searchNoItems => 'Você ainda não tem itens para buscar.';

  @override
  String get journalTitle => 'Suas joias';

  @override
  String get journalBandEmpty => 'Conclua o primeiro item para começar';

  @override
  String journalDoneInYear(int count, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'concluídos em $year',
      one: 'concluído em $year',
      zero: 'Nada concluído em $year ainda',
    );
    return '$_temp0';
  }

  @override
  String journalTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concluídos ao todo',
      one: '$count concluído ao todo',
    );
    return '$_temp0';
  }

  @override
  String journalSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'guardados',
      one: 'guardado',
    );
    return '$_temp0';
  }

  @override
  String get journalEnjoying => 'curtindo';

  @override
  String journalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'concluídos',
      one: 'concluído',
    );
    return '$_temp0';
  }

  @override
  String get journalReactions => 'Suas reações';

  @override
  String get journalByCategory => 'Por categoria';

  @override
  String journalMonth(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthString';
  }

  @override
  String journalDay(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String get share => 'Compartilhar';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String shareSwipePhoto(int index, int count) {
    return 'Arraste a foto · $index de $count';
  }

  @override
  String get previousPhoto => 'Foto anterior';

  @override
  String get nextPhoto => 'Próxima foto';

  @override
  String get shareSend => 'Enviar';

  @override
  String get shareFormatStory => 'Em pé';

  @override
  String get shareFormatSquare => 'Quadrado';

  @override
  String get shareCardPreview => 'Prévia do cartão';

  @override
  String get shareCardFailed => 'Não deu para compartilhar. Tente de novo.';

  @override
  String get shareShowComment => 'Mostrar comentário';

  @override
  String quoted(String comment) {
    return '“$comment”';
  }

  @override
  String collectionCardMore(int count) {
    return 'e mais $count';
  }

  @override
  String journalCardTitle(String year) {
    return 'Minhas joias de $year';
  }

  @override
  String get journalUndated => 'Sem data';

  @override
  String get journalUndatedHint => 'Toque para dizer quando foi.';

  @override
  String get journalNothingInYear => 'Nada concluído neste ano.';

  @override
  String get journalEmptyTitle => 'Sua primeira joia vem aí';

  @override
  String get journalEmptyMessage =>
      'Quando você concluir um item, ele aparece aqui com o dia e a sua reação.';

  @override
  String get previousYear => 'Ano anterior';

  @override
  String get nextYear => 'Próximo ano';

  @override
  String get profile => 'Perfil';

  @override
  String get account => 'Conta';

  @override
  String get howToUse => 'Como usar o Trovero';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get howToUseHelp => 'Aprenda o básico ou veja um recurso';

  @override
  String get tutorialSummary => 'O básico, passo a passo';

  @override
  String get tutorialKeep => 'Guardar o que criei';

  @override
  String get tutorialDiscard => 'Sair sem guardar';

  @override
  String get tutorialKept => 'Tudo guardado na sua conta.';

  @override
  String get tipPractice => 'Experimente aqui';

  @override
  String get tipExampleCategory => 'Filmes';

  @override
  String get tipExampleItem => 'Viagem à Lua';

  @override
  String get tipExampleOtherItem => 'Metrópolis';

  @override
  String get tipStatusTitle => 'Mudar o status';

  @override
  String get tipStatusSummary => 'Segure o item na lista';

  @override
  String get tipStatusSteps =>
      'Na lista, segure um item. Os três status aparecem em volta do dedo.\nArraste até o status que você quer e solte.\nSe preferir, toque na pedra do item e escolha.';

  @override
  String get tipWantedSummary => 'Dois toques no item';

  @override
  String get tipWantedSteps =>
      'Na lista, toque duas vezes em um item que você ainda não começou.\nEle ganha o anel e sobe para o começo.\nPara tirar a marca, toque duas vezes de novo.';

  @override
  String get tipProgressSummary => 'Episódio, página ou fase';

  @override
  String get tipProgressSteps =>
      'Ao criar ou editar uma categoria, ligue Guardar onde parei.\nAbra um item que você está curtindo e toque em Anotar onde parei.\nA anotação aparece na lista, embaixo do nome.';

  @override
  String get tipProgressItem => 'Dom Casmurro';

  @override
  String get tipProgressExample => 'página 120';

  @override
  String get tipDrawTitle => 'Sorteio';

  @override
  String get tipDrawSummary => 'O app escolhe por você';

  @override
  String get tipDrawSteps =>
      'Toque no dado, no topo da tela Categorias, de uma categoria ou de uma coleção.\nO app sorteia algo que você ainda não começou. Comece a curtir ou sorteie outro.\nO dado só aparece com dois ou mais itens para sortear.';

  @override
  String get tipReceiveTitle => 'Receber de outros apps';

  @override
  String get tipReceiveSummary => 'Um item novo, já preenchido';

  @override
  String get tipReceiveSteps =>
      'Em outro app, como a Netflix ou o Google Maps, toque em Compartilhar.\nEscolha o Trovero na lista de apps.\nConfira o item, que já vem preenchido, e salve. Fotos e prints também funcionam.';

  @override
  String get tipCardsTitle => 'Cartões';

  @override
  String get tipCardsSummary => 'Imagens para mandar aos amigos';

  @override
  String get tipCardsSteps =>
      'Abra um item ou uma coleção, toque em ⋯ e depois em Compartilhar.\nEscolha o formato e toque em Enviar. Suas observações nunca aparecem.\nO seu ano também vira cartão: abra Suas joias, no Perfil.';

  @override
  String get tutorialSkip => 'Pular';

  @override
  String tutorialProgress(int step, int count) {
    return 'Passo $step de $count';
  }

  @override
  String get introTitle => 'Como o Trovero funciona';

  @override
  String get introSummary =>
      'É um lugar para organizar tudo o que você quer ver, ler, jogar, visitar ou experimentar.';

  @override
  String get introCategories => 'Categorias';

  @override
  String get introCategoriesText =>
      'São os assuntos. Você cria os seus, como Filmes, Livros ou Lugares.';

  @override
  String get introItems => 'Itens';

  @override
  String get introItemsText =>
      'Ficam dentro das categorias. Em Filmes, cada filme é um item.';

  @override
  String get introStatus => 'Status';

  @override
  String get introStatusText =>
      'Mostra em que ponto o item está. O Perfil conta quantos você já concluiu.';

  @override
  String get introCollections => 'Coleções';

  @override
  String get introCollectionsText =>
      'Juntam itens de categorias diferentes, como um livro e um lugar para as Férias.';

  @override
  String get introStart => 'Vamos treinar';

  @override
  String get tutorialTapHere => 'Toque aqui';

  @override
  String get tutorialTapBand => 'Toque na faixa acesa';

  @override
  String tutorialTapName(String name) {
    return 'Toque em $name';
  }

  @override
  String get tutorialCreateCategoryDetail =>
      'Vamos criar sua primeira categoria. No fim, você decide se guarda o que fez.';

  @override
  String get tutorialFillCategory => 'Escreva o nome da categoria';

  @override
  String get tutorialFillCategoryDetail =>
      'Por exemplo, Filmes. Escolha também o ícone e a cor e toque em Criar categoria.';

  @override
  String get tutorialOpenCategoryDetail =>
      'Sua categoria está pronta! As outras são só exemplos, para você ver como fica.';

  @override
  String get tutorialAddItem => 'Toque em Novo item';

  @override
  String get tutorialAddItemDetail =>
      'É aqui dentro que ficam as coisas que você quer curtir.';

  @override
  String get tutorialFillItem => 'Escreva o nome do item';

  @override
  String get tutorialFillItemDetail =>
      'Algo que você quer curtir. O resto é opcional. Depois, toque em Salvar item.';

  @override
  String get tutorialChooseStatus => 'Toque na pedra';

  @override
  String get tutorialChooseStatusDetail =>
      'Ela mostra o status do item: na lista, curtindo ou concluído. Escolha outro.';

  @override
  String get tutorialOpenCollections => 'Toque em Coleções';

  @override
  String get tutorialOpenCollectionsDetail =>
      'Fica na barra de baixo. As coleções juntam itens de categorias diferentes.';

  @override
  String get tutorialCreateCollectionDetail => 'Vamos criar uma coleção.';

  @override
  String get tutorialFillCollection => 'Escreva o nome da coleção';

  @override
  String get tutorialFillCollectionDetail =>
      'Por exemplo, Férias. Depois, toque em Criar coleção.';

  @override
  String get tutorialOpenCollectionDetail =>
      'A coleção ainda está vazia. Vamos colocar itens nela.';

  @override
  String get tutorialAddToCollection => 'Toque em Adicionar itens';

  @override
  String get tutorialAddToCollectionDetail =>
      'Uma coleção pode ter itens de qualquer categoria.';

  @override
  String get tutorialAddAnotherDetail =>
      'Falta mais um, de outra categoria, para você ver os dois juntos.';

  @override
  String get tutorialPickItem => 'Marque dois itens';

  @override
  String get tutorialPickAnother => 'Marque mais um item';

  @override
  String get tutorialPickItemDetail =>
      'Escolha itens de categorias diferentes. Depois, confirme no botão de baixo.';

  @override
  String get tutorialBackToCategories => 'Toque em Categorias';

  @override
  String get tutorialBackToCategoriesDetail =>
      'Você colocou o item em outra categoria. Vamos até ela.';

  @override
  String get tutorialOpenItemCategoryDetail =>
      'É nela que está o item que você criou.';

  @override
  String get tutorialLeaveTitle => 'Sair do tutorial?';

  @override
  String get tutorialLeaveMessage =>
      'O que você criou aqui não será guardado. Você pode refazer o tutorial pelo Perfil.';

  @override
  String get tutorialLeave => 'Sair do tutorial';

  @override
  String get tutorialDone => 'Pronto!';

  @override
  String get tutorialDoneDetail =>
      'Os itens estão juntos na coleção e continuam nas categorias deles. Quer guardar na sua conta o que você criou? Os exemplos não vão junto.';

  @override
  String get tutorialExampleBooks => 'Livros';

  @override
  String get tutorialExampleBooksItems => 'O Pequeno Príncipe\nDom Casmurro';

  @override
  String get tutorialExamplePlaces => 'Lugares';

  @override
  String get tutorialExamplePlacesItems => 'Fernando de Noronha\nLisboa';

  @override
  String get tutorialExampleGames => 'Jogos';

  @override
  String get tutorialExampleGamesItems => 'Minecraft\nXadrez';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyNote =>
      'Ao criar uma conta, com e-mail ou com o Google, você confirma que tem 13 anos ou mais e leu a Política de privacidade. Toque para ler.';

  @override
  String get usageData => 'Enviar dados de uso';

  @override
  String get usageDataHelp =>
      'Funções usadas e falhas do app. Nunca o que você escreve.';

  @override
  String get usageConsentTitle => 'Ajude a melhorar o Trovero';

  @override
  String get usageConsentMessage =>
      'Com a sua permissão, o app envia ao Google Firebase quais funções você usa e as falhas que acontecem. Vão também dados do aparelho, como o modelo e a região aproximada.\n\nO que você escreve, suas fotos e seus links nunca são enviados. Você pode mudar de ideia quando quiser, no Perfil.';

  @override
  String get usageAllow => 'Permitir';

  @override
  String get usageDeny => 'Não permitir';

  @override
  String get preferences => 'Preferências';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get signOut => 'Sair da conta';

  @override
  String get signOutTitle => 'Sair da conta?';

  @override
  String get signOutMessage =>
      'Seus dados saem deste celular e voltam quando você entrar de novo.';

  @override
  String get signOutPendingMessage =>
      'O que você mudou por último ainda não foi para a nuvem e vai se perder. Para não perder, confira sua internet antes de sair.';

  @override
  String get signOutConfirm => 'Sair';

  @override
  String get signOutAnyway => 'Sair mesmo assim';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deletingAccount => 'Excluindo a conta...';

  @override
  String get deleteAccountTitle => 'Excluir a conta?';

  @override
  String get deleteAccountMessage =>
      'Suas categorias, itens, coleções e fotos serão apagados do celular e da nuvem para sempre. Não dá para desfazer.';

  @override
  String get deleteAccountConfirm => 'Excluir para sempre';

  @override
  String get deleteAccountFailed =>
      'Não foi possível excluir a conta. Confira sua internet e tente de novo.';

  @override
  String get syncing => 'Sincronizando...';

  @override
  String get allSynced => 'Tudo salvo na nuvem';

  @override
  String get savedToCloud => 'Salvo na nuvem';

  @override
  String get syncRetry => 'Tentar agora';

  @override
  String get cloudOffline => 'Sem conexão com a nuvem';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações ainda não foram para a nuvem',
      one: '1 alteração ainda não foi para a nuvem',
    );
    return '$_temp0';
  }

  @override
  String get offlineNotice => 'Sem conexão. Reconecte para sincronizar.';

  @override
  String get cloudUnreachableNotice =>
      'A nuvem não respondeu. Vamos tentar de novo.';

  @override
  String get firstLoadFailedTitle => 'Não deu para buscar suas coisas';

  @override
  String get firstLoadFailedMessage =>
      'Confira sua internet e toque para tentar de novo.';
}
