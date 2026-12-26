import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// O nome deste idioma, escrito nele mesmo.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get languageName;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No botão, enquanto ele está travado: conta de 5 até 1.
  ///
  /// In pt, this message translates to:
  /// **'Espere {seconds} s'**
  String confirmWait(int seconds);

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// Lido pelo leitor de tela enquanto uma lista carrega.
  ///
  /// In pt, this message translates to:
  /// **'Carregando'**
  String get loading;

  /// Lido pelo leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Símbolo do Trovero'**
  String get logoLabel;

  /// No description provided for @clearSearch.
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get clearSearch;

  /// No description provided for @searchYourItems.
  ///
  /// In pt, this message translates to:
  /// **'Buscar nos seus itens'**
  String get searchYourItems;

  /// Rótulo do campo de nome: de pessoa, categoria, coleção ou item.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get nameLabel;

  /// No description provided for @descriptionOptional.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get descriptionOptional;

  /// Título da confirmação. name é o nome da categoria, coleção ou item.
  ///
  /// In pt, this message translates to:
  /// **'Excluir {name}?'**
  String deleteTitle(String name);

  /// No description provided for @cannotUndo.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para desfazer.'**
  String get cannotUndo;

  /// No description provided for @itemCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum item} =1{1 item} other{{count} itens}}'**
  String itemCount(int count);

  /// Frase de boas-vindas da tela de entrar. Tom leve, com o tema de joias: adaptar, não traduzir ao pé da letra.
  ///
  /// In pt, this message translates to:
  /// **'Comece a lapidar seus interesses.'**
  String get loginTagline;

  /// No description provided for @emailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In pt, this message translates to:
  /// **'voce@email.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar senha'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar senha'**
  String get hidePassword;

  /// No description provided for @passwordHint.
  ///
  /// In pt, this message translates to:
  /// **'Sua senha'**
  String get passwordHint;

  /// No description provided for @newPasswordHint.
  ///
  /// In pt, this message translates to:
  /// **'Pelo menos {count} caracteres'**
  String newPasswordHint(int count);

  /// No description provided for @signIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get signIn;

  /// No description provided for @signingIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrando...'**
  String get signingIn;

  /// No description provided for @continueWithGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Google'**
  String get continueWithGoogle;

  /// No description provided for @signUp.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get signUp;

  /// No description provided for @signingUp.
  ///
  /// In pt, this message translates to:
  /// **'Criando conta...'**
  String get signingUp;

  /// No description provided for @forgotPassword.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci minha senha'**
  String get forgotPassword;

  /// No description provided for @signUpTagline.
  ///
  /// In pt, this message translates to:
  /// **'Tudo o que você quer, num lugar só'**
  String get signUpTagline;

  /// No description provided for @personNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Como quer ser chamado'**
  String get personNameHint;

  /// Joias são os itens da pessoa. Tom leve, mas a informação vem primeiro.
  ///
  /// In pt, this message translates to:
  /// **'Suas joias ficam salvas na nuvem e também abrem sem internet.'**
  String get signUpCloudNote;

  /// No description provided for @personNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu nome.'**
  String get personNameRequired;

  /// No description provided for @emailRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu e-mail.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Confira o e-mail digitado.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe sua senha.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Use pelo menos {count} caracteres.'**
  String passwordTooShort(int count);

  /// No description provided for @authInvalidCredentials.
  ///
  /// In pt, this message translates to:
  /// **'E-mail ou senha incorretos.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma conta com este e-mail.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In pt, this message translates to:
  /// **'Esta senha é fácil de descobrir. Escolha outra.'**
  String get authWeakPassword;

  /// No description provided for @authEmailNotAccepted.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível usar este e-mail.'**
  String get authEmailNotAccepted;

  /// No description provided for @authEmailDisabled.
  ///
  /// In pt, this message translates to:
  /// **'O acesso por e-mail está desligado no momento.'**
  String get authEmailDisabled;

  /// No description provided for @authEmailNotConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Confirme seu e-mail antes de entrar.'**
  String get authEmailNotConfirmed;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas seguidas. Espere um pouco e tente de novo.'**
  String get authTooManyAttempts;

  /// No description provided for @authUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente de novo.'**
  String get authUnknown;

  /// No description provided for @authOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão. Confira sua internet e tente de novo.'**
  String get authOffline;

  /// No description provided for @authServerError.
  ///
  /// In pt, this message translates to:
  /// **'Nosso servidor não conseguiu concluir. Tente de novo em alguns minutos.'**
  String get authServerError;

  /// No description provided for @authGoogleUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar com o Google. Tente de novo ou use seu e-mail.'**
  String get authGoogleUnavailable;

  /// No description provided for @confirmEmailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar e-mail'**
  String get confirmEmailTitle;

  /// No description provided for @confirmEmailNote.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um código para {email}. Confira também o spam.'**
  String confirmEmailNote(String email);

  /// No description provided for @recoverTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar senha'**
  String get recoverTitle;

  /// No description provided for @recoverEmailTagline.
  ///
  /// In pt, this message translates to:
  /// **'Receba um código no seu e-mail'**
  String get recoverEmailTagline;

  /// No description provided for @codeTagline.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código que você recebeu'**
  String get codeTagline;

  /// No description provided for @recoverPasswordTagline.
  ///
  /// In pt, this message translates to:
  /// **'Agora, crie uma senha nova'**
  String get recoverPasswordTagline;

  /// No description provided for @codeConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar código'**
  String get codeConfirm;

  /// No description provided for @codeConfirming.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo...'**
  String get codeConfirming;

  /// No description provided for @recoverSendCode.
  ///
  /// In pt, this message translates to:
  /// **'Enviar código'**
  String get recoverSendCode;

  /// No description provided for @recoverSendingCode.
  ///
  /// In pt, this message translates to:
  /// **'Enviando...'**
  String get recoverSendingCode;

  /// No description provided for @recoverCodeNote.
  ///
  /// In pt, this message translates to:
  /// **'Se existir uma conta com {email}, o código chega em instantes. Confira também o spam.'**
  String recoverCodeNote(String email);

  /// No description provided for @codeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código'**
  String get codeLabel;

  /// No description provided for @codeHint.
  ///
  /// In pt, this message translates to:
  /// **'O que chegou no e-mail'**
  String get codeHint;

  /// No description provided for @codeInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Digite só os números do código.'**
  String get codeInvalid;

  /// No description provided for @newPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha nova'**
  String get newPasswordLabel;

  /// No description provided for @recoverSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar senha nova'**
  String get recoverSave;

  /// No description provided for @recoverSaving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando...'**
  String get recoverSaving;

  /// No description provided for @codeResend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar outro código'**
  String get codeResend;

  /// No description provided for @codeResendIn.
  ///
  /// In pt, this message translates to:
  /// **'Enviar outro código em {seconds} s'**
  String codeResendIn(int seconds);

  /// No description provided for @codeChangeEmail.
  ///
  /// In pt, this message translates to:
  /// **'Usar outro e-mail'**
  String get codeChangeEmail;

  /// No description provided for @authInvalidCode.
  ///
  /// In pt, this message translates to:
  /// **'Código errado ou vencido. Confira ou peça outro.'**
  String get authInvalidCode;

  /// No description provided for @authSamePassword.
  ///
  /// In pt, this message translates to:
  /// **'A senha nova precisa ser diferente da atual.'**
  String get authSamePassword;

  /// No description provided for @categories.
  ///
  /// In pt, this message translates to:
  /// **'Categorias'**
  String get categories;

  /// No description provided for @newCategory.
  ///
  /// In pt, this message translates to:
  /// **'Nova categoria'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In pt, this message translates to:
  /// **'Editar categoria'**
  String get editCategory;

  /// No description provided for @createCategory.
  ///
  /// In pt, this message translates to:
  /// **'Criar categoria'**
  String get createCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In pt, this message translates to:
  /// **'Excluir categoria'**
  String get deleteCategory;

  /// No description provided for @searchEverything.
  ///
  /// In pt, this message translates to:
  /// **'Buscar em tudo'**
  String get searchEverything;

  /// No description provided for @categoriesEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Crie sua primeira categoria'**
  String get categoriesEmptyTitle;

  /// Tela vazia. Lapidar é cuidar dos interesses aos poucos, como uma pedra.
  ///
  /// In pt, this message translates to:
  /// **'Livros, filmes, lugares. Você escolhe o tema e lapida do seu jeito.'**
  String get categoriesEmptyMessage;

  /// Novo item é o botão: usar o mesmo nome de newItem.
  ///
  /// In pt, this message translates to:
  /// **'Nada por aqui ainda. Toque em Novo item para começar a lapidar.'**
  String get categoryEmpty;

  /// No description provided for @categoryNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome'**
  String get categoryNameHint;

  /// No description provided for @categoryNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome para a categoria.'**
  String get categoryNameRequired;

  /// Na prévia da faixa, enquanto a pessoa não digitou o nome.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get categoryNamePreview;

  /// No description provided for @categoryIcon.
  ///
  /// In pt, this message translates to:
  /// **'Ícone'**
  String get categoryIcon;

  /// No description provided for @categoryColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor'**
  String get categoryColor;

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Ela não tem itens. Não dá para desfazer.} =1{O item desta categoria também será excluído e vai sair das suas coleções. Não dá para desfazer.} other{Os {count} itens desta categoria também serão excluídos e vão sair das suas coleções. Não dá para desfazer.}}'**
  String deleteCategoryMessage(int count);

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Excluir categoria} =1{Excluir categoria e item} other{Excluir categoria e itens}}'**
  String deleteCategoryConfirm(int count);

  /// No description provided for @changeOrder.
  ///
  /// In pt, this message translates to:
  /// **'Mudar ordem'**
  String get changeOrder;

  /// No description provided for @orderBy.
  ///
  /// In pt, this message translates to:
  /// **'Ordenar por'**
  String get orderBy;

  /// No description provided for @orderByStatus.
  ///
  /// In pt, this message translates to:
  /// **'Status'**
  String get orderByStatus;

  /// No description provided for @orderByRecent.
  ///
  /// In pt, this message translates to:
  /// **'Mais recentes'**
  String get orderByRecent;

  /// No description provided for @orderByName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get orderByName;

  /// No description provided for @orderByReaction.
  ///
  /// In pt, this message translates to:
  /// **'Reação'**
  String get orderByReaction;

  /// Embaixo do nome da categoria: o item que a pessoa está curtindo agora.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 item, curtindo {item}} other{{count} itens, curtindo {item}}}'**
  String summaryEnjoying(int count, String item);

  /// No description provided for @summaryAllOnList.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 item, na lista} other{{count} itens, todos na lista}}'**
  String summaryAllOnList(int count);

  /// No description provided for @summaryAllDone.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 item, concluído} other{{count} itens, tudo concluído}}'**
  String summaryAllDone(int count);

  /// No description provided for @summarySomeOnList.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} itens, {onList} na lista}}'**
  String summarySomeOnList(int count, int onList);

  /// Com o nome de status criado pela pessoa, em minúsculas: 2 itens, lendo Duna.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 item, {status} {item}} other{{count} itens, {status} {item}}}'**
  String summaryCustomEnjoying(int count, String status, String item);

  /// Nome de status criado pela pessoa, em minúsculas: 1 item, quero ler.
  ///
  /// In pt, this message translates to:
  /// **'1 item, {status}'**
  String summaryCustomSingle(String status);

  /// No description provided for @summaryCustomAllOnList.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} itens, todos em \"{status}\"}}'**
  String summaryCustomAllOnList(int count, String status);

  /// No description provided for @summaryCustomAllDone.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} itens, tudo em \"{status}\"}}'**
  String summaryCustomAllDone(int count, String status);

  /// No description provided for @summaryCustomSomeOnList.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} itens, {onList} em \"{status}\"}}'**
  String summaryCustomSomeOnList(int count, int onList, String status);

  /// No description provided for @colorAqua.
  ///
  /// In pt, this message translates to:
  /// **'Água-marinha'**
  String get colorAqua;

  /// No description provided for @colorBlue.
  ///
  /// In pt, this message translates to:
  /// **'Safira'**
  String get colorBlue;

  /// No description provided for @colorIndigo.
  ///
  /// In pt, this message translates to:
  /// **'Tanzanita'**
  String get colorIndigo;

  /// No description provided for @colorPurple.
  ///
  /// In pt, this message translates to:
  /// **'Ametista'**
  String get colorPurple;

  /// No description provided for @colorPink.
  ///
  /// In pt, this message translates to:
  /// **'Quartzo-rosa'**
  String get colorPink;

  /// No description provided for @colorRed.
  ///
  /// In pt, this message translates to:
  /// **'Rubi'**
  String get colorRed;

  /// No description provided for @colorOrange.
  ///
  /// In pt, this message translates to:
  /// **'Coral'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In pt, this message translates to:
  /// **'Âmbar'**
  String get colorYellow;

  /// No description provided for @colorLime.
  ///
  /// In pt, this message translates to:
  /// **'Peridoto'**
  String get colorLime;

  /// No description provided for @colorGreen.
  ///
  /// In pt, this message translates to:
  /// **'Esmeralda'**
  String get colorGreen;

  /// No description provided for @iconBook.
  ///
  /// In pt, this message translates to:
  /// **'Livro'**
  String get iconBook;

  /// No description provided for @iconMovie.
  ///
  /// In pt, this message translates to:
  /// **'Filme'**
  String get iconMovie;

  /// No description provided for @iconTv.
  ///
  /// In pt, this message translates to:
  /// **'Série'**
  String get iconTv;

  /// No description provided for @iconPopcorn.
  ///
  /// In pt, this message translates to:
  /// **'Pipoca'**
  String get iconPopcorn;

  /// No description provided for @iconTheater.
  ///
  /// In pt, this message translates to:
  /// **'Teatro'**
  String get iconTheater;

  /// No description provided for @iconTicket.
  ///
  /// In pt, this message translates to:
  /// **'Ingresso'**
  String get iconTicket;

  /// No description provided for @iconMusic.
  ///
  /// In pt, this message translates to:
  /// **'Música'**
  String get iconMusic;

  /// No description provided for @iconGame.
  ///
  /// In pt, this message translates to:
  /// **'Jogo'**
  String get iconGame;

  /// No description provided for @iconRestaurant.
  ///
  /// In pt, this message translates to:
  /// **'Restaurante'**
  String get iconRestaurant;

  /// No description provided for @iconCoffee.
  ///
  /// In pt, this message translates to:
  /// **'Café'**
  String get iconCoffee;

  /// No description provided for @iconTravel.
  ///
  /// In pt, this message translates to:
  /// **'Viagem'**
  String get iconTravel;

  /// No description provided for @iconPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get iconPhoto;

  /// No description provided for @iconCourse.
  ///
  /// In pt, this message translates to:
  /// **'Curso'**
  String get iconCourse;

  /// No description provided for @iconWorkout.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get iconWorkout;

  /// No description provided for @iconShopping.
  ///
  /// In pt, this message translates to:
  /// **'Compras'**
  String get iconShopping;

  /// Status do item: a pessoa quer curtir, mas ainda não começou.
  ///
  /// In pt, this message translates to:
  /// **'Na lista'**
  String get statusOnList;

  /// Status do item em andamento: vendo, lendo, jogando. Não é a curtida das redes sociais.
  ///
  /// In pt, this message translates to:
  /// **'Curtindo'**
  String get statusEnjoying;

  /// No description provided for @statusDone.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get statusDone;

  /// No description provided for @statusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Status'**
  String get statusTitle;

  /// No description provided for @statusSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Status: {status}'**
  String statusSemantics(String status);

  /// O leitor de tela completa a frase: toque duas vezes para mudar o status.
  ///
  /// In pt, this message translates to:
  /// **'mudar o status'**
  String get changeStatusHint;

  /// No description provided for @tracksProgress.
  ///
  /// In pt, this message translates to:
  /// **'Guardar onde parei'**
  String get tracksProgress;

  /// No description provided for @tracksProgressHelp.
  ///
  /// In pt, this message translates to:
  /// **'Para séries, livros e jogos: anote o episódio, a página ou a fase.'**
  String get tracksProgressHelp;

  /// No description provided for @statusNamesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Status (opcional)'**
  String get statusNamesTitle;

  /// No description provided for @statusNamesHelp.
  ///
  /// In pt, this message translates to:
  /// **'Dê outros nomes aos status desta categoria. Por exemplo: Quero ler, Lendo e Lido.'**
  String get statusNamesHelp;

  /// No description provided for @statusNameBefore.
  ///
  /// In pt, this message translates to:
  /// **'Antes de começar'**
  String get statusNameBefore;

  /// No description provided for @statusNameDuring.
  ///
  /// In pt, this message translates to:
  /// **'Durante'**
  String get statusNameDuring;

  /// No description provided for @statusNameAfter.
  ///
  /// In pt, this message translates to:
  /// **'Depois de terminar'**
  String get statusNameAfter;

  /// No description provided for @statusNamesRepeated.
  ///
  /// In pt, this message translates to:
  /// **'Use um nome diferente para cada status.'**
  String get statusNamesRepeated;

  /// No description provided for @newItem.
  ///
  /// In pt, this message translates to:
  /// **'Novo item'**
  String get newItem;

  /// No description provided for @newItemIn.
  ///
  /// In pt, this message translates to:
  /// **'Novo item em {collection}'**
  String newItemIn(String collection);

  /// No description provided for @editItem.
  ///
  /// In pt, this message translates to:
  /// **'Editar item'**
  String get editItem;

  /// No description provided for @saveItem.
  ///
  /// In pt, this message translates to:
  /// **'Salvar item'**
  String get saveItem;

  /// No description provided for @deleteItem.
  ///
  /// In pt, this message translates to:
  /// **'Excluir item'**
  String get deleteItem;

  /// No description provided for @itemDeleted.
  ///
  /// In pt, this message translates to:
  /// **'“{name}” foi excluído.'**
  String itemDeleted(String name);

  /// No description provided for @undo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get undo;

  /// Botão que sorteia um item da lista para a pessoa curtir agora.
  ///
  /// In pt, this message translates to:
  /// **'Sortear'**
  String get draw;

  /// No description provided for @drawTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que eu curto agora?'**
  String get drawTitle;

  /// Pula a animação do sorteio e mostra logo o resultado.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get drawSkip;

  /// No description provided for @drawEnjoyNow.
  ///
  /// In pt, this message translates to:
  /// **'Curtir agora'**
  String get drawEnjoyNow;

  /// status é o nome que a pessoa deu, como Vendo.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como {status}'**
  String drawMarkAs(String status);

  /// No description provided for @drawAgain.
  ///
  /// In pt, this message translates to:
  /// **'Sortear outro'**
  String get drawAgain;

  /// No description provided for @drawEnjoying.
  ///
  /// In pt, this message translates to:
  /// **'“{name}” agora está em {status}.'**
  String drawEnjoying(String name, String status);

  /// No description provided for @itemNameHint.
  ///
  /// In pt, this message translates to:
  /// **'O que você quer descobrir?'**
  String get itemNameHint;

  /// No description provided for @itemNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome para o item.'**
  String get itemNameRequired;

  /// No description provided for @itemNamePreview.
  ///
  /// In pt, this message translates to:
  /// **'Nome do item'**
  String get itemNamePreview;

  /// No description provided for @itemDescriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Quem indicou, por que quer ver'**
  String get itemDescriptionHint;

  /// No description provided for @linkOptional.
  ///
  /// In pt, this message translates to:
  /// **'Link (opcional)'**
  String get linkOptional;

  /// No description provided for @linkHint.
  ///
  /// In pt, this message translates to:
  /// **'Trailer, loja, receita'**
  String get linkHint;

  /// No description provided for @linkInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Confira o link. Exemplo: youtube.com'**
  String get linkInvalid;

  /// No description provided for @fetchingLink.
  ///
  /// In pt, this message translates to:
  /// **'Buscando título e foto...'**
  String get fetchingLink;

  /// site é o endereço, como youtube.com.
  ///
  /// In pt, this message translates to:
  /// **'Abrir {site}'**
  String openLink(String site);

  /// No description provided for @openLinkFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir esse link.'**
  String get openLinkFailed;

  /// No description provided for @notesOptional.
  ///
  /// In pt, this message translates to:
  /// **'Observações (opcional)'**
  String get notesOptional;

  /// No description provided for @notesHint.
  ///
  /// In pt, this message translates to:
  /// **'O que você não quer esquecer'**
  String get notesHint;

  /// No description provided for @notes.
  ///
  /// In pt, this message translates to:
  /// **'Observações'**
  String get notes;

  /// No description provided for @addNotes.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar observações'**
  String get addNotes;

  /// No description provided for @description.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get description;

  /// No description provided for @category.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get category;

  /// Botão ao lado das categorias, para criar outra.
  ///
  /// In pt, this message translates to:
  /// **'Nova'**
  String get newCategoryShort;

  /// No description provided for @categoryRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma categoria.'**
  String get categoryRequired;

  /// No description provided for @withoutCategory.
  ///
  /// In pt, this message translates to:
  /// **'Sem categoria'**
  String get withoutCategory;

  /// No lugar da categoria, em item que não tem uma.
  ///
  /// In pt, this message translates to:
  /// **'Só em coleção'**
  String get onlyInCollection;

  /// No description provided for @onlyInCollections.
  ///
  /// In pt, this message translates to:
  /// **'Só em coleções'**
  String get onlyInCollections;

  /// No description provided for @onlyInThisCollection.
  ///
  /// In pt, this message translates to:
  /// **'Só nesta coleção'**
  String get onlyInThisCollection;

  /// No description provided for @onlyInNamedCollection.
  ///
  /// In pt, this message translates to:
  /// **'Só em {collection}'**
  String onlyInNamedCollection(String collection);

  /// No description provided for @statusShortcutTip.
  ///
  /// In pt, this message translates to:
  /// **'Dica: segure o item na lista para mudar mais rápido.'**
  String get statusShortcutTip;

  /// Marca do que a pessoa mais quer curtir, entre os itens que ainda não começou.
  ///
  /// In pt, this message translates to:
  /// **'Quero muito'**
  String get wanted;

  /// No description provided for @wantedShortcutTip.
  ///
  /// In pt, this message translates to:
  /// **'Dica: na lista, toque duas vezes no item para marcar Quero muito.'**
  String get wantedShortcutTip;

  /// O episódio, a página ou a fase em que a pessoa está.
  ///
  /// In pt, this message translates to:
  /// **'Onde parei'**
  String get progress;

  /// No description provided for @addProgress.
  ///
  /// In pt, this message translates to:
  /// **'Anotar onde parei'**
  String get addProgress;

  /// No description provided for @progressQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Onde você parou?'**
  String get progressQuestion;

  /// No description provided for @progressHint.
  ///
  /// In pt, this message translates to:
  /// **'T2 E5, página 120, fase 3'**
  String get progressHint;

  /// O que a pessoa achou do item que acabou de concluir.
  ///
  /// In pt, this message translates to:
  /// **'Como foi?'**
  String get reviewTitle;

  /// A pessoa arrasta por cinco pedras, da rocha bruta ao diamante.
  ///
  /// In pt, this message translates to:
  /// **'Arraste para lapidar'**
  String get reviewPrompt;

  /// Reação 1 de 5. O desenho é uma rocha rachada.
  ///
  /// In pt, this message translates to:
  /// **'Detestei'**
  String get reactionHated;

  /// Reação 2 de 5. O desenho é uma rocha com um cristal.
  ///
  /// In pt, this message translates to:
  /// **'Não curti'**
  String get reactionDisliked;

  /// Reação 3 de 5. O desenho é um cristal solto.
  ///
  /// In pt, this message translates to:
  /// **'Ok'**
  String get reactionOk;

  /// Reação 4 de 5. O desenho é uma gema lapidada.
  ///
  /// In pt, this message translates to:
  /// **'Gostei'**
  String get reactionLiked;

  /// Reação 5 de 5, a melhor. O desenho é um diamante com brilhos.
  ///
  /// In pt, this message translates to:
  /// **'Joia rara'**
  String get reactionLoved;

  /// No description provided for @commentOptional.
  ///
  /// In pt, this message translates to:
  /// **'Comentário (opcional)'**
  String get commentOptional;

  /// No description provided for @commentHint.
  ///
  /// In pt, this message translates to:
  /// **'O que você achou'**
  String get commentHint;

  /// status pode ser o nome criado pela pessoa: Assistido em 23/12/2026.
  ///
  /// In pt, this message translates to:
  /// **'{status} em {date}'**
  String doneOn(String status, DateTime date);

  /// No description provided for @doneOnQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Quando foi?'**
  String get doneOnQuestion;

  /// No description provided for @addDate.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar data'**
  String get addDate;

  /// No description provided for @removeDate.
  ///
  /// In pt, this message translates to:
  /// **'Tirar data'**
  String get removeDate;

  /// No description provided for @usePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Usar foto'**
  String get usePhoto;

  /// No description provided for @changePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Mudar foto'**
  String get changePhoto;

  /// No description provided for @adjustPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Ajustar foto'**
  String get adjustPhoto;

  /// No description provided for @replacePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get replacePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto'**
  String get removePhoto;

  /// No description provided for @photo.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get photo;

  /// No description provided for @photoFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir essa foto.'**
  String get photoFailed;

  /// No description provided for @photoCropHelp.
  ///
  /// In pt, this message translates to:
  /// **'Arraste a foto e use dois dedos para aproximar.'**
  String get photoCropHelp;

  /// Título da prévia: como a foto aparece na lista de itens. Não é o status.
  ///
  /// In pt, this message translates to:
  /// **'Na lista'**
  String get photoInList;

  /// Lido pelo leitor de tela.
  ///
  /// In pt, this message translates to:
  /// **'Zoom de {percent}%'**
  String zoomPercent(int percent);

  /// No description provided for @collections.
  ///
  /// In pt, this message translates to:
  /// **'Coleções'**
  String get collections;

  /// No description provided for @newCollection.
  ///
  /// In pt, this message translates to:
  /// **'Nova coleção'**
  String get newCollection;

  /// No description provided for @editCollection.
  ///
  /// In pt, this message translates to:
  /// **'Editar coleção'**
  String get editCollection;

  /// No description provided for @createCollection.
  ///
  /// In pt, this message translates to:
  /// **'Criar coleção'**
  String get createCollection;

  /// No description provided for @deleteCollection.
  ///
  /// In pt, this message translates to:
  /// **'Excluir coleção'**
  String get deleteCollection;

  /// No description provided for @collectionsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Crie sua primeira coleção'**
  String get collectionsEmptyTitle;

  /// Tela vazia. O brilho lembra o tema de joias, com leveza.
  ///
  /// In pt, this message translates to:
  /// **'Férias, noite com a galera. Itens de categorias diferentes também brilham juntos.'**
  String get collectionsEmptyMessage;

  /// Adicionar itens é o botão: usar o mesmo nome de addItems.
  ///
  /// In pt, this message translates to:
  /// **'Nada por aqui ainda. Toque em Adicionar itens para escolher os primeiros.'**
  String get collectionEmpty;

  /// No description provided for @searchCollections.
  ///
  /// In pt, this message translates to:
  /// **'Buscar coleção'**
  String get searchCollections;

  /// No description provided for @closeSearch.
  ///
  /// In pt, this message translates to:
  /// **'Fechar busca'**
  String get closeSearch;

  /// No description provided for @searchCollectionsHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar nas suas coleções'**
  String get searchCollectionsHint;

  /// No description provided for @noCollectionFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma coleção encontrada. Tente outra palavra.'**
  String get noCollectionFound;

  /// No description provided for @collectionNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Férias, noite com a galera'**
  String get collectionNameHint;

  /// No description provided for @collectionNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome para a coleção.'**
  String get collectionNameRequired;

  /// No description provided for @collectionNamePreview.
  ///
  /// In pt, this message translates to:
  /// **'Nome da coleção'**
  String get collectionNamePreview;

  /// No description provided for @collectionDescriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Para que serve esta coleção'**
  String get collectionDescriptionHint;

  /// No description provided for @useCover.
  ///
  /// In pt, this message translates to:
  /// **'Usar foto na capa'**
  String get useCover;

  /// No description provided for @changeCover.
  ///
  /// In pt, this message translates to:
  /// **'Mudar capa'**
  String get changeCover;

  /// No description provided for @addItems.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar itens'**
  String get addItems;

  /// No description provided for @addTo.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar a {collection}'**
  String addTo(String collection);

  /// No description provided for @addItemsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Escolha os itens} =1{Adicionar 1 item} other{Adicionar {count} itens}}'**
  String addItemsCount(int count);

  /// No description provided for @createNewItem.
  ///
  /// In pt, this message translates to:
  /// **'Criar um item novo'**
  String get createNewItem;

  /// No description provided for @nothingFound.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado. Tente outra palavra.'**
  String get nothingFound;

  /// No description provided for @noItemsToAdd.
  ///
  /// In pt, this message translates to:
  /// **'Não há outros itens para adicionar.'**
  String get noItemsToAdd;

  /// No description provided for @whichCollections.
  ///
  /// In pt, this message translates to:
  /// **'Em quais coleções?'**
  String get whichCollections;

  /// No description provided for @addToCollection.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar a uma coleção'**
  String get addToCollection;

  /// No description provided for @changeCollections.
  ///
  /// In pt, this message translates to:
  /// **'Mudar coleções'**
  String get changeCollections;

  /// No description provided for @onlyExistsIn.
  ///
  /// In pt, this message translates to:
  /// **'Ele só existe em {collection}'**
  String onlyExistsIn(String collection);

  /// No description provided for @whichCategory.
  ///
  /// In pt, this message translates to:
  /// **'Para qual categoria ele vai?'**
  String get whichCategory;

  /// No description provided for @collectionDeletesOne.
  ///
  /// In pt, this message translates to:
  /// **'“{item}” só existe aqui e será excluído junto.'**
  String collectionDeletesOne(String item);

  /// No description provided for @collectionDeletesMany.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} itens só existem aqui e serão excluídos junto.}}'**
  String collectionDeletesMany(int count);

  /// No description provided for @collectionKeepsInApp.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{O item dela continua no app.} other{Os {count} itens dela continuam no app.}}'**
  String collectionKeepsInApp(int count);

  /// No description provided for @collectionKeepsInCategories.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{O item dela continua na categoria dele.} other{Os {count} itens dela continuam nas categorias deles.}}'**
  String collectionKeepsInCategories(int count);

  /// No description provided for @collectionKeepsOthersInApp.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{O outro item continua no app.} other{Os outros {count} itens continuam no app.}}'**
  String collectionKeepsOthersInApp(int count);

  /// No description provided for @collectionKeepsOthersInCategories.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{O outro item continua na categoria dele.} other{Os outros {count} itens continuam nas categorias deles.}}'**
  String collectionKeepsOthersInCategories(int count);

  /// No description provided for @searchNothingFound.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado. Tente outra palavra ou tire um filtro.'**
  String get searchNothingFound;

  /// No description provided for @searchNoItems.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não tem itens para buscar.'**
  String get searchNoItems;

  /// Tela com o que a pessoa concluiu, ano a ano. Tema de joias, tom leve.
  ///
  /// In pt, this message translates to:
  /// **'Suas joias'**
  String get journalTitle;

  /// No description provided for @journalBandEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Conclua o primeiro item para começar'**
  String get journalBandEmpty;

  /// O número aparece grande, ao lado: 12 | concluídos em 2026.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nada concluído em {year} ainda} =1{concluído em {year}} other{concluídos em {year}}}'**
  String journalDoneInYear(int count, String year);

  /// No description provided for @journalTotal.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{{count} concluído ao todo} other{{count} concluídos ao todo}}'**
  String journalTotal(int count);

  /// Embaixo de um número: itens criados no ano.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{guardado} other{guardados}}'**
  String journalSaved(int count);

  /// Embaixo de um número: itens em andamento hoje.
  ///
  /// In pt, this message translates to:
  /// **'curtindo'**
  String get journalEnjoying;

  /// Embaixo de um número: itens concluídos no ano.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{concluído} other{concluídos}}'**
  String journalDone(int count);

  /// No description provided for @journalReactions.
  ///
  /// In pt, this message translates to:
  /// **'Suas reações'**
  String get journalReactions;

  /// No description provided for @journalByCategory.
  ///
  /// In pt, this message translates to:
  /// **'Por categoria'**
  String get journalByCategory;

  /// No description provided for @journalMonth.
  ///
  /// In pt, this message translates to:
  /// **'{month}'**
  String journalMonth(DateTime month);

  /// No description provided for @journalDay.
  ///
  /// In pt, this message translates to:
  /// **'{day}'**
  String journalDay(DateTime day);

  /// No description provided for @share.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get share;

  /// No description provided for @moreOptions.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções'**
  String get moreOptions;

  /// No description provided for @shareSwipePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Arraste a foto · {index} de {count}'**
  String shareSwipePhoto(int index, int count);

  /// No description provided for @previousPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto anterior'**
  String get previousPhoto;

  /// No description provided for @nextPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Próxima foto'**
  String get nextPhoto;

  /// No description provided for @shareSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get shareSend;

  /// No description provided for @shareFormatStory.
  ///
  /// In pt, this message translates to:
  /// **'Em pé'**
  String get shareFormatStory;

  /// No description provided for @shareFormatSquare.
  ///
  /// In pt, this message translates to:
  /// **'Quadrado'**
  String get shareFormatSquare;

  /// No description provided for @shareCardPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia do cartão'**
  String get shareCardPreview;

  /// No description provided for @shareCardFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para compartilhar. Tente de novo.'**
  String get shareCardFailed;

  /// No description provided for @shareShowComment.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar comentário'**
  String get shareShowComment;

  /// No description provided for @quoted.
  ///
  /// In pt, this message translates to:
  /// **'“{comment}”'**
  String quoted(String comment);

  /// No description provided for @collectionCardMore.
  ///
  /// In pt, this message translates to:
  /// **'e mais {count}'**
  String collectionCardMore(int count);

  /// No cartão que a pessoa manda para os amigos. Tema de joias, tom leve.
  ///
  /// In pt, this message translates to:
  /// **'Minhas joias de {year}'**
  String journalCardTitle(String year);

  /// No description provided for @journalUndated.
  ///
  /// In pt, this message translates to:
  /// **'Sem data'**
  String get journalUndated;

  /// No description provided for @journalUndatedHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para dizer quando foi.'**
  String get journalUndatedHint;

  /// No description provided for @journalNothingInYear.
  ///
  /// In pt, this message translates to:
  /// **'Nada concluído neste ano.'**
  String get journalNothingInYear;

  /// Ainda não há nada concluído. Tema de joias, tom leve.
  ///
  /// In pt, this message translates to:
  /// **'Sua primeira joia vem aí'**
  String get journalEmptyTitle;

  /// No description provided for @journalEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Quando você concluir um item, ele aparece aqui com o dia e a sua reação.'**
  String get journalEmptyMessage;

  /// No description provided for @previousYear.
  ///
  /// In pt, this message translates to:
  /// **'Ano anterior'**
  String get previousYear;

  /// No description provided for @nextYear.
  ///
  /// In pt, this message translates to:
  /// **'Próximo ano'**
  String get nextYear;

  /// No description provided for @profile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @account.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get account;

  /// No description provided for @howToUse.
  ///
  /// In pt, this message translates to:
  /// **'Como usar o Trovero'**
  String get howToUse;

  /// No description provided for @tutorial.
  ///
  /// In pt, this message translates to:
  /// **'Tutorial'**
  String get tutorial;

  /// No description provided for @howToUseHelp.
  ///
  /// In pt, this message translates to:
  /// **'Aprenda o básico ou veja um recurso'**
  String get howToUseHelp;

  /// No description provided for @tutorialSummary.
  ///
  /// In pt, this message translates to:
  /// **'O básico, passo a passo'**
  String get tutorialSummary;

  /// No description provided for @tutorialKeep.
  ///
  /// In pt, this message translates to:
  /// **'Guardar o que criei'**
  String get tutorialKeep;

  /// No description provided for @tutorialDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Sair sem guardar'**
  String get tutorialDiscard;

  /// No description provided for @tutorialKept.
  ///
  /// In pt, this message translates to:
  /// **'Tudo guardado na sua conta.'**
  String get tutorialKept;

  /// No description provided for @tipPractice.
  ///
  /// In pt, this message translates to:
  /// **'Experimente aqui'**
  String get tipPractice;

  /// No description provided for @tipExampleCategory.
  ///
  /// In pt, this message translates to:
  /// **'Filmes'**
  String get tipExampleCategory;

  /// Filme antigo usado de exemplo, com o nome que tem em cada país.
  ///
  /// In pt, this message translates to:
  /// **'Viagem à Lua'**
  String get tipExampleItem;

  /// No description provided for @tipExampleOtherItem.
  ///
  /// In pt, this message translates to:
  /// **'Metrópolis'**
  String get tipExampleOtherItem;

  /// No description provided for @tipStatusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mudar o status'**
  String get tipStatusTitle;

  /// No description provided for @tipStatusSummary.
  ///
  /// In pt, this message translates to:
  /// **'Segure o item na lista'**
  String get tipStatusSummary;

  /// Um passo por linha, separados por \n. A tela numera os passos.
  ///
  /// In pt, this message translates to:
  /// **'Na lista, segure um item. Os três status aparecem em volta do dedo.\nArraste até o status que você quer e solte.\nSe preferir, toque na pedra do item e escolha.'**
  String get tipStatusSteps;

  /// No description provided for @tipWantedSummary.
  ///
  /// In pt, this message translates to:
  /// **'Dois toques no item'**
  String get tipWantedSummary;

  /// No description provided for @tipWantedSteps.
  ///
  /// In pt, this message translates to:
  /// **'Na lista, toque duas vezes em um item que você ainda não começou.\nEle ganha o anel e sobe para o começo.\nPara tirar a marca, toque duas vezes de novo.'**
  String get tipWantedSteps;

  /// No description provided for @tipProgressSummary.
  ///
  /// In pt, this message translates to:
  /// **'Episódio, página ou fase'**
  String get tipProgressSummary;

  /// No description provided for @tipProgressSteps.
  ///
  /// In pt, this message translates to:
  /// **'Ao criar ou editar uma categoria, ligue Guardar onde parei.\nAbra um item que você está curtindo e toque em Anotar onde parei.\nA anotação aparece na lista, embaixo do nome.'**
  String get tipProgressSteps;

  /// Livro clássico conhecido por quem fala o idioma.
  ///
  /// In pt, this message translates to:
  /// **'Dom Casmurro'**
  String get tipProgressItem;

  /// No description provided for @tipProgressExample.
  ///
  /// In pt, this message translates to:
  /// **'página 120'**
  String get tipProgressExample;

  /// No description provided for @tipDrawTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sorteio'**
  String get tipDrawTitle;

  /// No description provided for @tipDrawSummary.
  ///
  /// In pt, this message translates to:
  /// **'O app escolhe por você'**
  String get tipDrawSummary;

  /// No description provided for @tipDrawSteps.
  ///
  /// In pt, this message translates to:
  /// **'Toque no dado, no topo da tela Categorias, de uma categoria ou de uma coleção.\nO app sorteia algo que você ainda não começou. Comece a curtir ou sorteie outro.\nO dado só aparece com dois ou mais itens para sortear.'**
  String get tipDrawSteps;

  /// No description provided for @tipReceiveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Receber de outros apps'**
  String get tipReceiveTitle;

  /// No description provided for @tipReceiveSummary.
  ///
  /// In pt, this message translates to:
  /// **'Um item novo, já preenchido'**
  String get tipReceiveSummary;

  /// No description provided for @tipReceiveSteps.
  ///
  /// In pt, this message translates to:
  /// **'Em outro app, como a Netflix ou o Google Maps, toque em Compartilhar.\nEscolha o Trovero na lista de apps.\nConfira o item, que já vem preenchido, e salve. Fotos e prints também funcionam.'**
  String get tipReceiveSteps;

  /// No description provided for @tipCardsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cartões'**
  String get tipCardsTitle;

  /// No description provided for @tipCardsSummary.
  ///
  /// In pt, this message translates to:
  /// **'Imagens para mandar aos amigos'**
  String get tipCardsSummary;

  /// No description provided for @tipCardsSteps.
  ///
  /// In pt, this message translates to:
  /// **'Abra um item ou uma coleção, toque em ⋯ e depois em Compartilhar.\nEscolha o formato e toque em Enviar. Suas observações nunca aparecem.\nO seu ano também vira cartão: abra Suas joias, no Perfil.'**
  String get tipCardsSteps;

  /// No description provided for @tutorialSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get tutorialSkip;

  /// No description provided for @tutorialProgress.
  ///
  /// In pt, this message translates to:
  /// **'Passo {step} de {count}'**
  String tutorialProgress(int step, int count);

  /// No description provided for @introTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como o Trovero funciona'**
  String get introTitle;

  /// No description provided for @introSummary.
  ///
  /// In pt, this message translates to:
  /// **'É um lugar para organizar tudo o que você quer ver, ler, jogar, visitar ou experimentar.'**
  String get introSummary;

  /// No description provided for @introCategories.
  ///
  /// In pt, this message translates to:
  /// **'Categorias'**
  String get introCategories;

  /// No description provided for @introCategoriesText.
  ///
  /// In pt, this message translates to:
  /// **'São os assuntos. Você cria os seus, como Filmes, Livros ou Lugares.'**
  String get introCategoriesText;

  /// No description provided for @introItems.
  ///
  /// In pt, this message translates to:
  /// **'Itens'**
  String get introItems;

  /// No description provided for @introItemsText.
  ///
  /// In pt, this message translates to:
  /// **'Ficam dentro das categorias. Em Filmes, cada filme é um item.'**
  String get introItemsText;

  /// No description provided for @introStatus.
  ///
  /// In pt, this message translates to:
  /// **'Status'**
  String get introStatus;

  /// No description provided for @introStatusText.
  ///
  /// In pt, this message translates to:
  /// **'Mostra em que ponto o item está. O Perfil conta quantos você já concluiu.'**
  String get introStatusText;

  /// No description provided for @introCollections.
  ///
  /// In pt, this message translates to:
  /// **'Coleções'**
  String get introCollections;

  /// No description provided for @introCollectionsText.
  ///
  /// In pt, this message translates to:
  /// **'Juntam itens de categorias diferentes, como um livro e um lugar para as Férias.'**
  String get introCollectionsText;

  /// No description provided for @introStart.
  ///
  /// In pt, this message translates to:
  /// **'Vamos treinar'**
  String get introStart;

  /// No description provided for @tutorialTapHere.
  ///
  /// In pt, this message translates to:
  /// **'Toque aqui'**
  String get tutorialTapHere;

  /// No description provided for @tutorialTapBand.
  ///
  /// In pt, this message translates to:
  /// **'Toque na faixa acesa'**
  String get tutorialTapBand;

  /// No description provided for @tutorialTapName.
  ///
  /// In pt, this message translates to:
  /// **'Toque em {name}'**
  String tutorialTapName(String name);

  /// No description provided for @tutorialCreateCategoryDetail.
  ///
  /// In pt, this message translates to:
  /// **'Vamos criar sua primeira categoria. No fim, você decide se guarda o que fez.'**
  String get tutorialCreateCategoryDetail;

  /// No description provided for @tutorialFillCategory.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome da categoria'**
  String get tutorialFillCategory;

  /// No description provided for @tutorialFillCategoryDetail.
  ///
  /// In pt, this message translates to:
  /// **'Por exemplo, Filmes. Escolha também o ícone e a cor e toque em Criar categoria.'**
  String get tutorialFillCategoryDetail;

  /// No description provided for @tutorialOpenCategoryDetail.
  ///
  /// In pt, this message translates to:
  /// **'Sua categoria está pronta! As outras são só exemplos, para você ver como fica.'**
  String get tutorialOpenCategoryDetail;

  /// No description provided for @tutorialAddItem.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Novo item'**
  String get tutorialAddItem;

  /// No description provided for @tutorialAddItemDetail.
  ///
  /// In pt, this message translates to:
  /// **'É aqui dentro que ficam as coisas que você quer curtir.'**
  String get tutorialAddItemDetail;

  /// No description provided for @tutorialFillItem.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome do item'**
  String get tutorialFillItem;

  /// No description provided for @tutorialFillItemDetail.
  ///
  /// In pt, this message translates to:
  /// **'Algo que você quer curtir. O resto é opcional. Depois, toque em Salvar item.'**
  String get tutorialFillItemDetail;

  /// No description provided for @tutorialChooseStatus.
  ///
  /// In pt, this message translates to:
  /// **'Toque na pedra'**
  String get tutorialChooseStatus;

  /// No description provided for @tutorialChooseStatusDetail.
  ///
  /// In pt, this message translates to:
  /// **'Ela mostra o status do item: na lista, curtindo ou concluído. Escolha outro.'**
  String get tutorialChooseStatusDetail;

  /// No description provided for @tutorialOpenCollections.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Coleções'**
  String get tutorialOpenCollections;

  /// No description provided for @tutorialOpenCollectionsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Fica na barra de baixo. As coleções juntam itens de categorias diferentes.'**
  String get tutorialOpenCollectionsDetail;

  /// No description provided for @tutorialCreateCollectionDetail.
  ///
  /// In pt, this message translates to:
  /// **'Vamos criar uma coleção.'**
  String get tutorialCreateCollectionDetail;

  /// No description provided for @tutorialFillCollection.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome da coleção'**
  String get tutorialFillCollection;

  /// No description provided for @tutorialFillCollectionDetail.
  ///
  /// In pt, this message translates to:
  /// **'Por exemplo, Férias. Depois, toque em Criar coleção.'**
  String get tutorialFillCollectionDetail;

  /// No description provided for @tutorialOpenCollectionDetail.
  ///
  /// In pt, this message translates to:
  /// **'A coleção ainda está vazia. Vamos colocar itens nela.'**
  String get tutorialOpenCollectionDetail;

  /// No description provided for @tutorialAddToCollection.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Adicionar itens'**
  String get tutorialAddToCollection;

  /// No description provided for @tutorialAddToCollectionDetail.
  ///
  /// In pt, this message translates to:
  /// **'Uma coleção pode ter itens de qualquer categoria.'**
  String get tutorialAddToCollectionDetail;

  /// No description provided for @tutorialAddAnotherDetail.
  ///
  /// In pt, this message translates to:
  /// **'Falta mais um, de outra categoria, para você ver os dois juntos.'**
  String get tutorialAddAnotherDetail;

  /// No description provided for @tutorialPickItem.
  ///
  /// In pt, this message translates to:
  /// **'Marque dois itens'**
  String get tutorialPickItem;

  /// No description provided for @tutorialPickAnother.
  ///
  /// In pt, this message translates to:
  /// **'Marque mais um item'**
  String get tutorialPickAnother;

  /// No description provided for @tutorialPickItemDetail.
  ///
  /// In pt, this message translates to:
  /// **'Escolha itens de categorias diferentes. Depois, confirme no botão de baixo.'**
  String get tutorialPickItemDetail;

  /// No description provided for @tutorialBackToCategories.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Categorias'**
  String get tutorialBackToCategories;

  /// No description provided for @tutorialBackToCategoriesDetail.
  ///
  /// In pt, this message translates to:
  /// **'Você colocou o item em outra categoria. Vamos até ela.'**
  String get tutorialBackToCategoriesDetail;

  /// No description provided for @tutorialOpenItemCategoryDetail.
  ///
  /// In pt, this message translates to:
  /// **'É nela que está o item que você criou.'**
  String get tutorialOpenItemCategoryDetail;

  /// No description provided for @tutorialLeaveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair do tutorial?'**
  String get tutorialLeaveTitle;

  /// No description provided for @tutorialLeaveMessage.
  ///
  /// In pt, this message translates to:
  /// **'O que você criou aqui não será guardado. Você pode refazer o tutorial pelo Perfil.'**
  String get tutorialLeaveMessage;

  /// No description provided for @tutorialLeave.
  ///
  /// In pt, this message translates to:
  /// **'Sair do tutorial'**
  String get tutorialLeave;

  /// No description provided for @tutorialDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto!'**
  String get tutorialDone;

  /// No description provided for @tutorialDoneDetail.
  ///
  /// In pt, this message translates to:
  /// **'Os itens estão juntos na coleção e continuam nas categorias deles. Quer guardar na sua conta o que você criou? Os exemplos não vão junto.'**
  String get tutorialDoneDetail;

  /// No description provided for @tutorialExampleBooks.
  ///
  /// In pt, this message translates to:
  /// **'Livros'**
  String get tutorialExampleBooks;

  /// Dois livros muito conhecidos por quem fala o idioma, um por linha.
  ///
  /// In pt, this message translates to:
  /// **'O Pequeno Príncipe\nDom Casmurro'**
  String get tutorialExampleBooksItems;

  /// No description provided for @tutorialExamplePlaces.
  ///
  /// In pt, this message translates to:
  /// **'Lugares'**
  String get tutorialExamplePlaces;

  /// No description provided for @tutorialExamplePlacesItems.
  ///
  /// In pt, this message translates to:
  /// **'Fernando de Noronha\nLisboa'**
  String get tutorialExamplePlacesItems;

  /// No description provided for @tutorialExampleGames.
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get tutorialExampleGames;

  /// No description provided for @tutorialExampleGamesItems.
  ///
  /// In pt, this message translates to:
  /// **'Minecraft\nXadrez'**
  String get tutorialExampleGamesItems;

  /// No description provided for @privacyPolicy.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get privacyPolicy;

  /// No description provided for @privacyNote.
  ///
  /// In pt, this message translates to:
  /// **'Ao criar uma conta, com e-mail ou com o Google, você confirma que tem 13 anos ou mais e leu a Política de privacidade. Toque para ler.'**
  String get privacyNote;

  /// No description provided for @usageData.
  ///
  /// In pt, this message translates to:
  /// **'Enviar dados de uso'**
  String get usageData;

  /// No description provided for @usageDataHelp.
  ///
  /// In pt, this message translates to:
  /// **'Funções usadas e falhas do app. Nunca o que você escreve.'**
  String get usageDataHelp;

  /// No description provided for @usageConsentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajude a melhorar o Trovero'**
  String get usageConsentTitle;

  /// No description provided for @usageConsentMessage.
  ///
  /// In pt, this message translates to:
  /// **'Com a sua permissão, o app envia ao Google Firebase quais funções você usa e as falhas que acontecem. Vão também dados do aparelho, como o modelo e a região aproximada.\n\nO que você escreve, suas fotos e seus links nunca são enviados. Você pode mudar de ideia quando quiser, no Perfil.'**
  String get usageConsentMessage;

  /// No description provided for @usageAllow.
  ///
  /// In pt, this message translates to:
  /// **'Permitir'**
  String get usageAllow;

  /// No description provided for @usageDeny.
  ///
  /// In pt, this message translates to:
  /// **'Não permitir'**
  String get usageDeny;

  /// No description provided for @preferences.
  ///
  /// In pt, this message translates to:
  /// **'Preferências'**
  String get preferences;

  /// No description provided for @theme.
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get theme;

  /// O app segue o tema do celular.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// O app segue o idioma do celular.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @signOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta?'**
  String get signOutTitle;

  /// No description provided for @signOutMessage.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados saem deste celular e voltam quando você entrar de novo.'**
  String get signOutMessage;

  /// No description provided for @signOutPendingMessage.
  ///
  /// In pt, this message translates to:
  /// **'O que você mudou por último ainda não foi para a nuvem e vai se perder. Para não perder, confira sua internet antes de sair.'**
  String get signOutPendingMessage;

  /// No description provided for @signOutConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get signOutConfirm;

  /// No description provided for @signOutAnyway.
  ///
  /// In pt, this message translates to:
  /// **'Sair mesmo assim'**
  String get signOutAnyway;

  /// No description provided for @deleteAccount.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get deleteAccount;

  /// No description provided for @deletingAccount.
  ///
  /// In pt, this message translates to:
  /// **'Excluindo a conta...'**
  String get deletingAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a conta?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In pt, this message translates to:
  /// **'Suas categorias, itens, coleções e fotos serão apagados do celular e da nuvem para sempre. Não dá para desfazer.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir para sempre'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível excluir a conta. Confira sua internet e tente de novo.'**
  String get deleteAccountFailed;

  /// No description provided for @syncing.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizando...'**
  String get syncing;

  /// No description provided for @allSynced.
  ///
  /// In pt, this message translates to:
  /// **'Tudo salvo na nuvem'**
  String get allSynced;

  /// No description provided for @savedToCloud.
  ///
  /// In pt, this message translates to:
  /// **'Salvo na nuvem'**
  String get savedToCloud;

  /// No description provided for @syncRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar agora'**
  String get syncRetry;

  /// No description provided for @cloudOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a nuvem'**
  String get cloudOffline;

  /// No description provided for @pendingChanges.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 alteração ainda não foi para a nuvem} other{{count} alterações ainda não foram para a nuvem}}'**
  String pendingChanges(int count);

  /// No description provided for @offlineNotice.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão. Reconecte para sincronizar.'**
  String get offlineNotice;

  /// No description provided for @cloudUnreachableNotice.
  ///
  /// In pt, this message translates to:
  /// **'A nuvem não respondeu. Vamos tentar de novo.'**
  String get cloudUnreachableNotice;

  /// No description provided for @firstLoadFailedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para buscar suas coisas'**
  String get firstLoadFailedTitle;

  /// No description provided for @firstLoadFailedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Confira sua internet e toque para tentar de novo.'**
  String get firstLoadFailedMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
