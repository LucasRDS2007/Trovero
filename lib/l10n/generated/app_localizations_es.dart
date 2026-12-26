// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageName => 'Español';

  @override
  String get cancel => 'Cancelar';

  @override
  String confirmWait(int seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Volver';

  @override
  String get save => 'Guardar';

  @override
  String get loading => 'Cargando';

  @override
  String get logoLabel => 'Símbolo de Trovero';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get searchYourItems => 'Buscar en tus ítems';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get descriptionOptional => 'Descripción (opcional)';

  @override
  String deleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get cannotUndo => 'No se puede deshacer.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems',
      one: '1 ítem',
      zero: 'Ningún ítem',
    );
    return '$_temp0';
  }

  @override
  String get loginTagline => 'Dale brillo a lo que te interesa.';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailHint => 'tu@correo.com';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get passwordHint => 'Tu contraseña';

  @override
  String newPasswordHint(int count) {
    return 'Al menos $count caracteres';
  }

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signingIn => 'Iniciando sesión...';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get signUp => 'Crear cuenta';

  @override
  String get signingUp => 'Creando cuenta...';

  @override
  String get forgotPassword => 'Olvidé mi contraseña';

  @override
  String get signUpTagline => 'Todo lo que te gusta, en un solo lugar';

  @override
  String get personNameHint => 'Cómo quieres que te llamemos';

  @override
  String get signUpCloudNote =>
      'Tus joyas se guardan en la nube y también se abren sin internet.';

  @override
  String get personNameRequired => 'Escribe tu nombre.';

  @override
  String get emailRequired => 'Escribe tu correo.';

  @override
  String get emailInvalid => 'Revisa el correo que escribiste.';

  @override
  String get passwordRequired => 'Escribe tu contraseña.';

  @override
  String passwordTooShort(int count) {
    return 'Usa al menos $count caracteres.';
  }

  @override
  String get authInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get authEmailInUse => 'Ya existe una cuenta con este correo.';

  @override
  String get authWeakPassword =>
      'Esta contraseña es fácil de adivinar. Elige otra.';

  @override
  String get authEmailNotAccepted => 'No se pudo usar este correo.';

  @override
  String get authEmailDisabled =>
      'El acceso por correo está desactivado por ahora.';

  @override
  String get authEmailNotConfirmed =>
      'Confirma tu correo antes de iniciar sesión.';

  @override
  String get authTooManyAttempts =>
      'Demasiados intentos seguidos. Espera un poco y vuelve a intentarlo.';

  @override
  String get authUnknown => 'Algo salió mal. Vuelve a intentarlo.';

  @override
  String get authOffline =>
      'Sin conexión. Revisa tu internet y vuelve a intentarlo.';

  @override
  String get authServerError =>
      'Nuestro servidor no pudo completar la acción. Inténtalo de nuevo en unos minutos.';

  @override
  String get authGoogleUnavailable =>
      'No se pudo iniciar sesión con Google. Vuelve a intentarlo o usa tu correo.';

  @override
  String get confirmEmailTitle => 'Confirmar correo';

  @override
  String confirmEmailNote(String email) {
    return 'Enviamos un código a $email. Revisa también el spam.';
  }

  @override
  String get recoverTitle => 'Recuperar contraseña';

  @override
  String get recoverEmailTagline => 'Te enviaremos un código por correo';

  @override
  String get codeTagline => 'Escribe el código que recibiste';

  @override
  String get recoverPasswordTagline => 'Ahora crea una contraseña nueva';

  @override
  String get codeConfirm => 'Confirmar código';

  @override
  String get codeConfirming => 'Verificando...';

  @override
  String get recoverSendCode => 'Enviar código';

  @override
  String get recoverSendingCode => 'Enviando...';

  @override
  String recoverCodeNote(String email) {
    return 'Si existe una cuenta con $email, el código llegará en unos instantes. Revisa también el spam.';
  }

  @override
  String get codeLabel => 'Código';

  @override
  String get codeHint => 'El que llegó a tu correo';

  @override
  String get codeInvalid => 'Escribe solo los números del código.';

  @override
  String get newPasswordLabel => 'Contraseña nueva';

  @override
  String get recoverSave => 'Guardar contraseña nueva';

  @override
  String get recoverSaving => 'Guardando...';

  @override
  String get codeResend => 'Enviar otro código';

  @override
  String codeResendIn(int seconds) {
    return 'Enviar otro código en $seconds s';
  }

  @override
  String get codeChangeEmail => 'Usar otro correo';

  @override
  String get authInvalidCode =>
      'Código incorrecto o vencido. Revísalo o pide otro.';

  @override
  String get authSamePassword =>
      'La contraseña nueva debe ser diferente de la actual.';

  @override
  String get categories => 'Categorías';

  @override
  String get newCategory => 'Nueva categoría';

  @override
  String get editCategory => 'Editar categoría';

  @override
  String get createCategory => 'Crear categoría';

  @override
  String get deleteCategory => 'Eliminar categoría';

  @override
  String get searchEverything => 'Buscar en todo';

  @override
  String get categoriesEmptyTitle => 'Crea tu primera categoría';

  @override
  String get categoriesEmptyMessage =>
      'Libros, películas, lugares. Tú eliges el tema y lo pules a tu manera.';

  @override
  String get categoryEmpty =>
      'Todavía no hay nada. Toca Nuevo ítem para empezar a pulir.';

  @override
  String get categoryNameHint => 'Ponle un nombre';

  @override
  String get categoryNameRequired => 'Ponle un nombre a la categoría.';

  @override
  String get categoryNamePreview => 'Nombre';

  @override
  String get categoryIcon => 'Ícono';

  @override
  String get categoryColor => 'Color';

  @override
  String deleteCategoryMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Los $count ítems de esta categoría también se eliminarán y saldrán de tus colecciones. No se puede deshacer.',
      one:
          'El ítem de esta categoría también se eliminará y saldrá de tus colecciones. No se puede deshacer.',
      zero: 'No tiene ítems. No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminar categoría e ítems',
      one: 'Eliminar categoría e ítem',
      zero: 'Eliminar categoría',
    );
    return '$_temp0';
  }

  @override
  String get changeOrder => 'Cambiar orden';

  @override
  String get orderBy => 'Ordenar por';

  @override
  String get orderByStatus => 'Estado';

  @override
  String get orderByRecent => 'Más recientes';

  @override
  String get orderByName => 'Nombre';

  @override
  String get orderByReaction => 'Reacción';

  @override
  String summaryEnjoying(int count, String item) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, disfrutando $item',
      one: '1 ítem, disfrutando $item',
    );
    return '$_temp0';
  }

  @override
  String summaryAllOnList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, todos en mi lista',
      one: '1 ítem, en mi lista',
    );
    return '$_temp0';
  }

  @override
  String summaryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, todo terminado',
      one: '1 ítem, terminado',
    );
    return '$_temp0';
  }

  @override
  String summarySomeOnList(int count, int onList) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, $onList en mi lista',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomEnjoying(int count, String status, String item) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, $status $item',
      one: '1 ítem, $status $item',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomSingle(String status) {
    return '1 ítem, $status';
  }

  @override
  String summaryCustomAllOnList(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, todos en \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomAllDone(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, todo en \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomSomeOnList(int count, int onList, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems, $onList en \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String get colorAqua => 'Aguamarina';

  @override
  String get colorBlue => 'Zafiro';

  @override
  String get colorIndigo => 'Tanzanita';

  @override
  String get colorPurple => 'Amatista';

  @override
  String get colorPink => 'Cuarzo rosa';

  @override
  String get colorRed => 'Rubí';

  @override
  String get colorOrange => 'Coral';

  @override
  String get colorYellow => 'Ámbar';

  @override
  String get colorLime => 'Peridoto';

  @override
  String get colorGreen => 'Esmeralda';

  @override
  String get iconBook => 'Libro';

  @override
  String get iconMovie => 'Película';

  @override
  String get iconTv => 'Serie';

  @override
  String get iconPopcorn => 'Palomitas';

  @override
  String get iconTheater => 'Teatro';

  @override
  String get iconTicket => 'Entrada';

  @override
  String get iconMusic => 'Música';

  @override
  String get iconGame => 'Juego';

  @override
  String get iconRestaurant => 'Restaurante';

  @override
  String get iconCoffee => 'Café';

  @override
  String get iconTravel => 'Viaje';

  @override
  String get iconPhoto => 'Foto';

  @override
  String get iconCourse => 'Curso';

  @override
  String get iconWorkout => 'Entrenamiento';

  @override
  String get iconShopping => 'Compras';

  @override
  String get statusOnList => 'En mi lista';

  @override
  String get statusEnjoying => 'Disfrutando';

  @override
  String get statusDone => 'Terminado';

  @override
  String get statusTitle => 'Estado';

  @override
  String statusSemantics(String status) {
    return 'Estado: $status';
  }

  @override
  String get changeStatusHint => 'cambiar el estado';

  @override
  String get tracksProgress => 'Guardar dónde me quedé';

  @override
  String get tracksProgressHelp =>
      'Para series, libros y juegos: anota el episodio, la página o el nivel.';

  @override
  String get statusNamesTitle => 'Estados (opcional)';

  @override
  String get statusNamesHelp =>
      'Ponles otros nombres a los estados de esta categoría. Por ejemplo: Quiero leer, Leyendo y Leído.';

  @override
  String get statusNameBefore => 'Antes de empezar';

  @override
  String get statusNameDuring => 'Durante';

  @override
  String get statusNameAfter => 'Después de terminar';

  @override
  String get statusNamesRepeated => 'Usa un nombre diferente para cada estado.';

  @override
  String get newItem => 'Nuevo ítem';

  @override
  String newItemIn(String collection) {
    return 'Nuevo ítem en $collection';
  }

  @override
  String get editItem => 'Editar ítem';

  @override
  String get saveItem => 'Guardar ítem';

  @override
  String get deleteItem => 'Eliminar ítem';

  @override
  String itemDeleted(String name) {
    return '“$name” se eliminó.';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get draw => 'Sortear';

  @override
  String get drawTitle => '¿Qué disfruto ahora?';

  @override
  String get drawSkip => 'Saltar';

  @override
  String get drawEnjoyNow => 'Disfrutarlo ahora';

  @override
  String drawMarkAs(String status) {
    return 'Marcar como $status';
  }

  @override
  String get drawAgain => 'Sortear otro';

  @override
  String drawEnjoying(String name, String status) {
    return '“$name” ahora está en $status.';
  }

  @override
  String get itemNameHint => '¿Qué quieres descubrir?';

  @override
  String get itemNameRequired => 'Ponle un nombre al ítem.';

  @override
  String get itemNamePreview => 'Nombre del ítem';

  @override
  String get itemDescriptionHint => 'Quién lo recomendó, por qué te interesa';

  @override
  String get linkOptional => 'Enlace (opcional)';

  @override
  String get linkHint => 'Tráiler, tienda, receta';

  @override
  String get linkInvalid => 'Revisa el enlace. Ejemplo: youtube.com';

  @override
  String get fetchingLink => 'Buscando título y foto...';

  @override
  String openLink(String site) {
    return 'Abrir $site';
  }

  @override
  String get openLinkFailed => 'No se pudo abrir este enlace.';

  @override
  String get notesOptional => 'Notas (opcional)';

  @override
  String get notesHint => 'Lo que no quieres olvidar';

  @override
  String get notes => 'Notas';

  @override
  String get addNotes => 'Agregar notas';

  @override
  String get description => 'Descripción';

  @override
  String get category => 'Categoría';

  @override
  String get newCategoryShort => 'Nueva';

  @override
  String get categoryRequired => 'Elige una categoría.';

  @override
  String get withoutCategory => 'Sin categoría';

  @override
  String get onlyInCollection => 'Solo en una colección';

  @override
  String get onlyInCollections => 'Solo en colecciones';

  @override
  String get onlyInThisCollection => 'Solo en esta colección';

  @override
  String onlyInNamedCollection(String collection) {
    return 'Solo en $collection';
  }

  @override
  String get statusShortcutTip =>
      'Consejo: mantén presionado un ítem en la lista para cambiar su estado más rápido.';

  @override
  String get wanted => 'Lo quiero ya';

  @override
  String get wantedShortcutTip =>
      'Consejo: toca dos veces un ítem en la lista para marcarlo como Lo quiero ya.';

  @override
  String get progress => 'Dónde me quedé';

  @override
  String get addProgress => 'Anotar dónde me quedé';

  @override
  String get progressQuestion => '¿Dónde te quedaste?';

  @override
  String get progressHint => 'T2 E5, página 120, nivel 3';

  @override
  String get reviewTitle => '¿Qué tal estuvo?';

  @override
  String get reviewPrompt => 'Desliza para pulir';

  @override
  String get reactionHated => 'Lo odié';

  @override
  String get reactionDisliked => 'No me gustó';

  @override
  String get reactionOk => 'Está bien';

  @override
  String get reactionLiked => 'Me gustó';

  @override
  String get reactionLoved => 'Una joya';

  @override
  String get commentOptional => 'Comentario (opcional)';

  @override
  String get commentHint => 'Qué te pareció';

  @override
  String doneOn(String status, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$status el $dateString';
  }

  @override
  String get doneOnQuestion => '¿Cuándo fue?';

  @override
  String get addDate => 'Agregar fecha';

  @override
  String get removeDate => 'Quitar fecha';

  @override
  String get usePhoto => 'Usar foto';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get adjustPhoto => 'Ajustar foto';

  @override
  String get replacePhoto => 'Reemplazar foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get photo => 'Foto';

  @override
  String get photoFailed => 'No se pudo abrir esta foto.';

  @override
  String get photoCropHelp =>
      'Arrastra la foto y usa dos dedos para acercarla.';

  @override
  String get photoInList => 'En la lista';

  @override
  String zoomPercent(int percent) {
    return 'Zoom del $percent%';
  }

  @override
  String get collections => 'Colecciones';

  @override
  String get newCollection => 'Nueva colección';

  @override
  String get editCollection => 'Editar colección';

  @override
  String get createCollection => 'Crear colección';

  @override
  String get deleteCollection => 'Eliminar colección';

  @override
  String get collectionsEmptyTitle => 'Crea tu primera colección';

  @override
  String get collectionsEmptyMessage =>
      'Vacaciones, noche con amigos. Ítems de categorías diferentes también brillan juntos.';

  @override
  String get collectionEmpty =>
      'Todavía no hay nada. Toca Agregar ítems para elegir los primeros.';

  @override
  String get searchCollections => 'Buscar colección';

  @override
  String get closeSearch => 'Cerrar búsqueda';

  @override
  String get searchCollectionsHint => 'Buscar en tus colecciones';

  @override
  String get noCollectionFound =>
      'No se encontró ninguna colección. Prueba con otra palabra.';

  @override
  String get collectionNameHint => 'Vacaciones, noche con amigos';

  @override
  String get collectionNameRequired => 'Ponle un nombre a la colección.';

  @override
  String get collectionNamePreview => 'Nombre de la colección';

  @override
  String get collectionDescriptionHint => 'Para qué sirve esta colección';

  @override
  String get useCover => 'Usar foto de portada';

  @override
  String get changeCover => 'Cambiar portada';

  @override
  String get addItems => 'Agregar ítems';

  @override
  String addTo(String collection) {
    return 'Agregar a $collection';
  }

  @override
  String addItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregar $count ítems',
      one: 'Agregar 1 ítem',
      zero: 'Elige los ítems',
    );
    return '$_temp0';
  }

  @override
  String get createNewItem => 'Crear un ítem nuevo';

  @override
  String get nothingFound => 'No se encontró nada. Prueba con otra palabra.';

  @override
  String get noItemsToAdd => 'No hay otros ítems para agregar.';

  @override
  String get whichCollections => '¿En qué colecciones?';

  @override
  String get addToCollection => 'Agregar a una colección';

  @override
  String get changeCollections => 'Cambiar colecciones';

  @override
  String onlyExistsIn(String collection) {
    return 'Solo existe en $collection';
  }

  @override
  String get whichCategory => '¿A qué categoría va?';

  @override
  String collectionDeletesOne(String item) {
    return '“$item” solo existe aquí y también se eliminará.';
  }

  @override
  String collectionDeletesMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ítems solo existen aquí y también se eliminarán.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsInApp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sus $count ítems siguen en la app.',
      one: 'Su ítem sigue en la app.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsInCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sus $count ítems siguen en sus categorías.',
      one: 'Su ítem sigue en su categoría.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsOthersInApp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los otros $count ítems siguen en la app.',
      one: 'El otro ítem sigue en la app.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsOthersInCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los otros $count ítems siguen en sus categorías.',
      one: 'El otro ítem sigue en su categoría.',
    );
    return '$_temp0';
  }

  @override
  String get searchNothingFound =>
      'No se encontró nada. Prueba con otra palabra o quita un filtro.';

  @override
  String get searchNoItems => 'Todavía no tienes ítems para buscar.';

  @override
  String get journalTitle => 'Tus joyas';

  @override
  String get journalBandEmpty => 'Termina tu primer ítem para empezar';

  @override
  String journalDoneInYear(int count, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'terminados en $year',
      one: 'terminado en $year',
      zero: 'Nada terminado en $year todavía',
    );
    return '$_temp0';
  }

  @override
  String journalTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terminados en total',
      one: '$count terminado en total',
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
  String get journalEnjoying => 'disfrutando';

  @override
  String journalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'terminados',
      one: 'terminado',
    );
    return '$_temp0';
  }

  @override
  String get journalReactions => 'Tus reacciones';

  @override
  String get journalByCategory => 'Por categoría';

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
  String get share => 'Compartir';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String shareSwipePhoto(int index, int count) {
    return 'Desliza la foto · $index de $count';
  }

  @override
  String get previousPhoto => 'Foto anterior';

  @override
  String get nextPhoto => 'Foto siguiente';

  @override
  String get shareSend => 'Enviar';

  @override
  String get shareFormatStory => 'Vertical';

  @override
  String get shareFormatSquare => 'Cuadrado';

  @override
  String get shareCardPreview => 'Vista previa de la tarjeta';

  @override
  String get shareCardFailed => 'No se pudo compartir. Inténtalo de nuevo.';

  @override
  String get shareShowComment => 'Mostrar comentario';

  @override
  String quoted(String comment) {
    return '“$comment”';
  }

  @override
  String collectionCardMore(int count) {
    return 'y $count más';
  }

  @override
  String journalCardTitle(String year) {
    return 'Mis joyas de $year';
  }

  @override
  String get journalUndated => 'Sin fecha';

  @override
  String get journalUndatedHint => 'Toca para decir cuándo fue.';

  @override
  String get journalNothingInYear => 'Nada terminado en este año.';

  @override
  String get journalEmptyTitle => 'Tu primera joya está en camino';

  @override
  String get journalEmptyMessage =>
      'Cuando termines un ítem, aparecerá aquí con el día y tu reacción.';

  @override
  String get previousYear => 'Año anterior';

  @override
  String get nextYear => 'Año siguiente';

  @override
  String get profile => 'Perfil';

  @override
  String get account => 'Cuenta';

  @override
  String get howToUse => 'Cómo usar Trovero';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get howToUseHelp => 'Aprende lo básico o consulta una función';

  @override
  String get tutorialSummary => 'Lo básico, paso a paso';

  @override
  String get tutorialKeep => 'Guardar lo que creé';

  @override
  String get tutorialDiscard => 'Salir sin guardar';

  @override
  String get tutorialKept => 'Todo quedó guardado en tu cuenta.';

  @override
  String get tipPractice => 'Pruébalo aquí';

  @override
  String get tipExampleCategory => 'Películas';

  @override
  String get tipExampleItem => 'Viaje a la Luna';

  @override
  String get tipExampleOtherItem => 'Metrópolis';

  @override
  String get tipStatusTitle => 'Cambiar el estado';

  @override
  String get tipStatusSummary => 'Mantén presionado el ítem';

  @override
  String get tipStatusSteps =>
      'En una lista, mantén presionado un ítem. Los tres estados aparecen alrededor del dedo.\nArrastra hasta el estado que quieras y suelta.\nSi prefieres, toca la piedra del ítem y elige.';

  @override
  String get tipWantedSummary => 'Dos toques en el ítem';

  @override
  String get tipWantedSteps =>
      'En una lista, toca dos veces un ítem que aún no empezaste.\nRecibe el anillo y sube al principio.\nPara quitar la marca, toca dos veces otra vez.';

  @override
  String get tipProgressSummary => 'Episodio, página o nivel';

  @override
  String get tipProgressSteps =>
      'Al crear o editar una categoría, activa Guardar dónde me quedé.\nAbre un ítem que estés disfrutando y toca Anotar dónde me quedé.\nLa nota aparece en la lista, debajo del nombre.';

  @override
  String get tipProgressItem => 'Don Quijote';

  @override
  String get tipProgressExample => 'página 120';

  @override
  String get tipDrawTitle => 'Sorteo';

  @override
  String get tipDrawSummary => 'La app elige por ti';

  @override
  String get tipDrawSteps =>
      'Toca el dado, arriba en la pantalla Categorías, en una categoría o en una colección.\nLa app sortea algo que aún no empezaste. Empieza a disfrutarlo o sortea otro.\nEl dado solo aparece con dos o más ítems para sortear.';

  @override
  String get tipReceiveTitle => 'Recibir de otras apps';

  @override
  String get tipReceiveSummary => 'Un ítem nuevo, ya completado';

  @override
  String get tipReceiveSteps =>
      'En otra app, como Netflix o Google Maps, toca Compartir.\nElige Trovero en la lista de apps.\nRevisa el ítem, que ya viene completado, y guárdalo. Las fotos y capturas también funcionan.';

  @override
  String get tipCardsTitle => 'Tarjetas';

  @override
  String get tipCardsSummary => 'Imágenes para enviar a tus amigos';

  @override
  String get tipCardsSteps =>
      'Abre un ítem o una colección, toca ⋯ y después Compartir.\nElige el formato y toca Enviar. Tus notas nunca aparecen.\nTu año también se convierte en tarjeta: abre Tus joyas, en Perfil.';

  @override
  String get tutorialSkip => 'Saltar';

  @override
  String tutorialProgress(int step, int count) {
    return 'Paso $step de $count';
  }

  @override
  String get introTitle => 'Cómo funciona Trovero';

  @override
  String get introSummary =>
      'Es un lugar para organizar todo lo que quieres ver, leer, jugar, visitar o probar.';

  @override
  String get introCategories => 'Categorías';

  @override
  String get introCategoriesText =>
      'Son los temas. Tú creas los tuyos, como Películas, Libros o Lugares.';

  @override
  String get introItems => 'Ítems';

  @override
  String get introItemsText =>
      'Están dentro de las categorías. En Películas, cada película es un ítem.';

  @override
  String get introStatus => 'Estado';

  @override
  String get introStatusText =>
      'Muestra en qué punto está el ítem. El Perfil cuenta cuántos ya terminaste.';

  @override
  String get introCollections => 'Colecciones';

  @override
  String get introCollectionsText =>
      'Juntan ítems de categorías distintas, como un libro y un lugar para las Vacaciones.';

  @override
  String get introStart => 'Vamos a practicar';

  @override
  String get tutorialTapHere => 'Toca aquí';

  @override
  String get tutorialTapBand => 'Toca la franja iluminada';

  @override
  String tutorialTapName(String name) {
    return 'Toca $name';
  }

  @override
  String get tutorialCreateCategoryDetail =>
      'Vamos a crear tu primera categoría. Al final, decides si guardas lo que hiciste.';

  @override
  String get tutorialFillCategory => 'Escribe el nombre de la categoría';

  @override
  String get tutorialFillCategoryDetail =>
      'Por ejemplo, Películas. Elige también el ícono y el color y toca Crear categoría.';

  @override
  String get tutorialOpenCategoryDetail =>
      '¡Tu categoría está lista! Las otras son solo ejemplos, para que veas cómo queda.';

  @override
  String get tutorialAddItem => 'Toca Nuevo ítem';

  @override
  String get tutorialAddItemDetail =>
      'Aquí dentro están las cosas que quieres disfrutar.';

  @override
  String get tutorialFillItem => 'Escribe el nombre del ítem';

  @override
  String get tutorialFillItemDetail =>
      'Algo que quieras disfrutar. Lo demás es opcional. Después, toca Guardar ítem.';

  @override
  String get tutorialChooseStatus => 'Toca la piedra';

  @override
  String get tutorialChooseStatusDetail =>
      'Muestra el estado del ítem: en tu lista, disfrutando o terminado. Elige otro.';

  @override
  String get tutorialOpenCollections => 'Toca Colecciones';

  @override
  String get tutorialOpenCollectionsDetail =>
      'Está en la barra de abajo. Las colecciones juntan ítems de categorías distintas.';

  @override
  String get tutorialCreateCollectionDetail => 'Vamos a crear una colección.';

  @override
  String get tutorialFillCollection => 'Escribe el nombre de la colección';

  @override
  String get tutorialFillCollectionDetail =>
      'Por ejemplo, Vacaciones. Después, toca Crear colección.';

  @override
  String get tutorialOpenCollectionDetail =>
      'La colección todavía está vacía. Vamos a poner ítems en ella.';

  @override
  String get tutorialAddToCollection => 'Toca Agregar ítems';

  @override
  String get tutorialAddToCollectionDetail =>
      'Una colección puede tener ítems de cualquier categoría.';

  @override
  String get tutorialAddAnotherDetail =>
      'Falta uno más, de otra categoría, para que los veas juntos.';

  @override
  String get tutorialPickItem => 'Marca dos ítems';

  @override
  String get tutorialPickAnother => 'Marca un ítem más';

  @override
  String get tutorialPickItemDetail =>
      'Elige ítems de categorías distintas. Después, confirma con el botón de abajo.';

  @override
  String get tutorialBackToCategories => 'Toca Categorías';

  @override
  String get tutorialBackToCategoriesDetail =>
      'Pusiste el ítem en otra categoría. Vamos a ella.';

  @override
  String get tutorialOpenItemCategoryDetail => 'Aquí está el ítem que creaste.';

  @override
  String get tutorialLeaveTitle => '¿Salir del tutorial?';

  @override
  String get tutorialLeaveMessage =>
      'Lo que creaste aquí no se guardará. Puedes repetir el tutorial desde el Perfil.';

  @override
  String get tutorialLeave => 'Salir del tutorial';

  @override
  String get tutorialDone => '¡Listo!';

  @override
  String get tutorialDoneDetail =>
      'Los ítems están juntos en la colección y siguen en sus categorías. ¿Quieres guardar en tu cuenta lo que creaste? Los ejemplos no se incluyen.';

  @override
  String get tutorialExampleBooks => 'Libros';

  @override
  String get tutorialExampleBooksItems => 'El principito\nDon Quijote';

  @override
  String get tutorialExamplePlaces => 'Lugares';

  @override
  String get tutorialExamplePlacesItems => 'Machu Picchu\nLisboa';

  @override
  String get tutorialExampleGames => 'Juegos';

  @override
  String get tutorialExampleGamesItems => 'Minecraft\nAjedrez';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyNote =>
      'Al crear una cuenta, con correo o con Google, confirmas que tienes 13 años o más y que leíste la Política de privacidad. Toca para leerla.';

  @override
  String get usageData => 'Enviar datos de uso';

  @override
  String get usageDataHelp =>
      'Funciones usadas y fallas de la app. Nunca lo que escribes.';

  @override
  String get usageConsentTitle => 'Ayuda a mejorar Trovero';

  @override
  String get usageConsentMessage =>
      'Con tu permiso, la app envía a Google Firebase qué funciones usas y las fallas que ocurren. También envía datos del dispositivo, como el modelo y la región aproximada.\n\nLo que escribes, tus fotos y tus enlaces nunca se envían. Puedes cambiar de opinión cuando quieras, en Perfil.';

  @override
  String get usageAllow => 'Permitir';

  @override
  String get usageDeny => 'No permitir';

  @override
  String get preferences => 'Preferencias';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get signOutTitle => '¿Cerrar sesión?';

  @override
  String get signOutMessage =>
      'Tus datos salen de este celular y vuelven cuando inicies sesión de nuevo.';

  @override
  String get signOutPendingMessage =>
      'Tus últimos cambios todavía no llegaron a la nube y se perderán. Para no perderlos, revisa tu internet antes de cerrar sesión.';

  @override
  String get signOutConfirm => 'Cerrar sesión';

  @override
  String get signOutAnyway => 'Cerrar de todos modos';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deletingAccount => 'Eliminando la cuenta...';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountMessage =>
      'Tus categorías, ítems, colecciones y fotos se borrarán de este celular y de la nube para siempre. No se puede deshacer.';

  @override
  String get deleteAccountConfirm => 'Eliminar para siempre';

  @override
  String get deleteAccountFailed =>
      'No se pudo eliminar la cuenta. Revisa tu internet y vuelve a intentarlo.';

  @override
  String get syncing => 'Sincronizando...';

  @override
  String get allSynced => 'Todo guardado en la nube';

  @override
  String get savedToCloud => 'Guardado en la nube';

  @override
  String get syncRetry => 'Intentar ahora';

  @override
  String get cloudOffline => 'Sin conexión con la nube';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios todavía no llegaron a la nube',
      one: '1 cambio todavía no llegó a la nube',
    );
    return '$_temp0';
  }

  @override
  String get offlineNotice => 'Sin conexión. Reconéctate para sincronizar.';

  @override
  String get cloudUnreachableNotice =>
      'La nube no respondió. Vamos a intentarlo de nuevo.';

  @override
  String get firstLoadFailedTitle => 'No pudimos traer tus cosas';

  @override
  String get firstLoadFailedMessage =>
      'Revisa tu internet y toca para volver a intentarlo.';
}
