// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get cancel => 'Cancel';

  @override
  String confirmWait(int seconds) {
    return 'Wait $seconds s';
  }

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get save => 'Save';

  @override
  String get loading => 'Loading';

  @override
  String get logoLabel => 'Trovero logo';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get searchYourItems => 'Search your items';

  @override
  String get nameLabel => 'Name';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get cannotUndo => 'This can\'t be undone.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get loginTagline => 'Every interest is a gem. Start polishing yours.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@email.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get passwordHint => 'Your password';

  @override
  String newPasswordHint(int count) {
    return 'At least $count characters';
  }

  @override
  String get signIn => 'Sign in';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get signUp => 'Create account';

  @override
  String get signingUp => 'Creating account...';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signUpTagline => 'Everything you\'re into, in one place';

  @override
  String get personNameHint => 'What should we call you?';

  @override
  String get signUpCloudNote =>
      'Your gems are saved to the cloud and open offline too.';

  @override
  String get personNameRequired => 'Enter your name.';

  @override
  String get emailRequired => 'Enter your email.';

  @override
  String get emailInvalid => 'Check the email you entered.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String passwordTooShort(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String get authInvalidCredentials => 'Wrong email or password.';

  @override
  String get authEmailInUse => 'There\'s already an account with this email.';

  @override
  String get authWeakPassword =>
      'This password is easy to guess. Choose another one.';

  @override
  String get authEmailNotAccepted => 'This email can\'t be used.';

  @override
  String get authEmailDisabled => 'Email sign-in is turned off right now.';

  @override
  String get authEmailNotConfirmed => 'Confirm your email before signing in.';

  @override
  String get authTooManyAttempts =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authUnknown => 'Something went wrong. Try again.';

  @override
  String get authOffline =>
      'You\'re offline. Check your internet and try again.';

  @override
  String get authServerError =>
      'Our server couldn\'t finish this. Try again in a few minutes.';

  @override
  String get authGoogleUnavailable =>
      'We couldn\'t sign you in with Google. Try again or use your email.';

  @override
  String get confirmEmailTitle => 'Confirm email';

  @override
  String confirmEmailNote(String email) {
    return 'We sent a code to $email. Check your spam folder too.';
  }

  @override
  String get recoverTitle => 'Reset password';

  @override
  String get recoverEmailTagline => 'We\'ll email you a code';

  @override
  String get codeTagline => 'Enter the code you received';

  @override
  String get recoverPasswordTagline => 'Now create a new password';

  @override
  String get codeConfirm => 'Confirm code';

  @override
  String get codeConfirming => 'Checking...';

  @override
  String get recoverSendCode => 'Send code';

  @override
  String get recoverSendingCode => 'Sending...';

  @override
  String recoverCodeNote(String email) {
    return 'If there\'s an account for $email, the code will arrive shortly. Check your spam folder too.';
  }

  @override
  String get codeLabel => 'Code';

  @override
  String get codeHint => 'The one in your email';

  @override
  String get codeInvalid => 'Enter only the numbers in the code.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get recoverSave => 'Save new password';

  @override
  String get recoverSaving => 'Saving...';

  @override
  String get codeResend => 'Send another code';

  @override
  String codeResendIn(int seconds) {
    return 'Send another code in ${seconds}s';
  }

  @override
  String get codeChangeEmail => 'Use another email';

  @override
  String get authInvalidCode =>
      'Wrong or expired code. Check it or ask for another one.';

  @override
  String get authSamePassword =>
      'Your new password must be different from the current one.';

  @override
  String get categories => 'Categories';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get createCategory => 'Create category';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get searchEverything => 'Search everything';

  @override
  String get categoriesEmptyTitle => 'Create your first category';

  @override
  String get categoriesEmptyMessage =>
      'Books, movies, places. Pick a theme and polish it your way.';

  @override
  String get categoryEmpty =>
      'Nothing here yet. Tap New item to start polishing.';

  @override
  String get categoryNameHint => 'Give it a name';

  @override
  String get categoryNameRequired => 'Give the category a name.';

  @override
  String get categoryNamePreview => 'Name';

  @override
  String get categoryIcon => 'Icon';

  @override
  String get categoryColor => 'Color';

  @override
  String deleteCategoryMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The $count items in this category will also be deleted and removed from your collections. This can\'t be undone.',
      one:
          'The item in this category will also be deleted and removed from your collections. This can\'t be undone.',
      zero: 'It has no items. This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete category and items',
      one: 'Delete category and item',
      zero: 'Delete category',
    );
    return '$_temp0';
  }

  @override
  String get changeOrder => 'Change order';

  @override
  String get orderBy => 'Sort by';

  @override
  String get orderByStatus => 'Status';

  @override
  String get orderByRecent => 'Most recent';

  @override
  String get orderByName => 'Name';

  @override
  String get orderByReaction => 'Reaction';

  @override
  String summaryEnjoying(int count, String item) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, enjoying $item',
      one: '1 item, enjoying $item',
    );
    return '$_temp0';
  }

  @override
  String summaryAllOnList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, all on my list',
      one: '1 item, on my list',
    );
    return '$_temp0';
  }

  @override
  String summaryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, all done',
      one: '1 item, done',
    );
    return '$_temp0';
  }

  @override
  String summarySomeOnList(int count, int onList) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, $onList on my list',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomEnjoying(int count, String status, String item) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, $status $item',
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
      other: '$count items, all in \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomAllDone(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, all in \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String summaryCustomSomeOnList(int count, int onList, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, $onList in \"$status\"',
    );
    return '$_temp0';
  }

  @override
  String get colorAqua => 'Aquamarine';

  @override
  String get colorBlue => 'Sapphire';

  @override
  String get colorIndigo => 'Tanzanite';

  @override
  String get colorPurple => 'Amethyst';

  @override
  String get colorPink => 'Rose quartz';

  @override
  String get colorRed => 'Ruby';

  @override
  String get colorOrange => 'Coral';

  @override
  String get colorYellow => 'Amber';

  @override
  String get colorLime => 'Peridot';

  @override
  String get colorGreen => 'Emerald';

  @override
  String get iconBook => 'Book';

  @override
  String get iconMovie => 'Movie';

  @override
  String get iconTv => 'TV show';

  @override
  String get iconPopcorn => 'Popcorn';

  @override
  String get iconTheater => 'Theater';

  @override
  String get iconTicket => 'Ticket';

  @override
  String get iconMusic => 'Music';

  @override
  String get iconGame => 'Game';

  @override
  String get iconRestaurant => 'Restaurant';

  @override
  String get iconCoffee => 'Coffee';

  @override
  String get iconTravel => 'Travel';

  @override
  String get iconPhoto => 'Photo';

  @override
  String get iconCourse => 'Course';

  @override
  String get iconWorkout => 'Workout';

  @override
  String get iconShopping => 'Shopping';

  @override
  String get statusOnList => 'On my list';

  @override
  String get statusEnjoying => 'Enjoying';

  @override
  String get statusDone => 'Done';

  @override
  String get statusTitle => 'Status';

  @override
  String statusSemantics(String status) {
    return 'Status: $status';
  }

  @override
  String get changeStatusHint => 'change the status';

  @override
  String get tracksProgress => 'Keep where I left off';

  @override
  String get tracksProgressHelp =>
      'For series, books and games: note the episode, page or level.';

  @override
  String get statusNamesTitle => 'Statuses (optional)';

  @override
  String get statusNamesHelp =>
      'Rename the statuses in this category. For example: To read, Reading and Read.';

  @override
  String get statusNameBefore => 'Before starting';

  @override
  String get statusNameDuring => 'In progress';

  @override
  String get statusNameAfter => 'After finishing';

  @override
  String get statusNamesRepeated => 'Use a different name for each status.';

  @override
  String get newItem => 'New item';

  @override
  String newItemIn(String collection) {
    return 'New item in $collection';
  }

  @override
  String get editItem => 'Edit item';

  @override
  String get saveItem => 'Save item';

  @override
  String get deleteItem => 'Delete item';

  @override
  String itemDeleted(String name) {
    return '“$name” was deleted.';
  }

  @override
  String get undo => 'Undo';

  @override
  String get draw => 'Pick for me';

  @override
  String get drawTitle => 'What should I enjoy now?';

  @override
  String get drawSkip => 'Skip';

  @override
  String get drawEnjoyNow => 'Enjoy it now';

  @override
  String drawMarkAs(String status) {
    return 'Mark as $status';
  }

  @override
  String get drawAgain => 'Pick another';

  @override
  String drawEnjoying(String name, String status) {
    return '“$name” is now in $status.';
  }

  @override
  String get itemNameHint => 'What do you want to discover?';

  @override
  String get itemNameRequired => 'Give the item a name.';

  @override
  String get itemNamePreview => 'Item name';

  @override
  String get itemDescriptionHint =>
      'Who recommended it, why it caught your eye';

  @override
  String get linkOptional => 'Link (optional)';

  @override
  String get linkHint => 'Trailer, store, recipe';

  @override
  String get linkInvalid => 'Check the link. Example: youtube.com';

  @override
  String get fetchingLink => 'Getting title and photo...';

  @override
  String openLink(String site) {
    return 'Open $site';
  }

  @override
  String get openLinkFailed => 'Couldn\'t open this link.';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get notesHint => 'What you don\'t want to forget';

  @override
  String get notes => 'Notes';

  @override
  String get addNotes => 'Add notes';

  @override
  String get description => 'Description';

  @override
  String get category => 'Category';

  @override
  String get newCategoryShort => 'New';

  @override
  String get categoryRequired => 'Choose a category.';

  @override
  String get withoutCategory => 'No category';

  @override
  String get onlyInCollection => 'Only in a collection';

  @override
  String get onlyInCollections => 'Only in collections';

  @override
  String get onlyInThisCollection => 'Only in this collection';

  @override
  String onlyInNamedCollection(String collection) {
    return 'Only in $collection';
  }

  @override
  String get statusShortcutTip =>
      'Tip: hold an item in the list to change its status faster.';

  @override
  String get wanted => 'Most wanted';

  @override
  String get wantedShortcutTip =>
      'Tip: double-tap an item in the list to mark it as Most wanted.';

  @override
  String get progress => 'Where I left off';

  @override
  String get addProgress => 'Note where I left off';

  @override
  String get progressQuestion => 'Where did you leave off?';

  @override
  String get progressHint => 'S2 E5, page 120, level 3';

  @override
  String get reviewTitle => 'How was it?';

  @override
  String get reviewPrompt => 'Drag to polish';

  @override
  String get reactionHated => 'Hated it';

  @override
  String get reactionDisliked => 'Not for me';

  @override
  String get reactionOk => 'It\'s okay';

  @override
  String get reactionLiked => 'Liked it';

  @override
  String get reactionLoved => 'Rare gem';

  @override
  String get commentOptional => 'Comment (optional)';

  @override
  String get commentHint => 'What did you think?';

  @override
  String doneOn(String status, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$status on $dateString';
  }

  @override
  String get doneOnQuestion => 'When was it?';

  @override
  String get addDate => 'Add date';

  @override
  String get removeDate => 'Remove date';

  @override
  String get usePhoto => 'Use photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get adjustPhoto => 'Adjust photo';

  @override
  String get replacePhoto => 'Replace photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photo => 'Photo';

  @override
  String get photoFailed => 'Couldn\'t open this photo.';

  @override
  String get photoCropHelp => 'Drag the photo and pinch to zoom.';

  @override
  String get photoInList => 'In the list';

  @override
  String zoomPercent(int percent) {
    return 'Zoom $percent%';
  }

  @override
  String get collections => 'Collections';

  @override
  String get newCollection => 'New collection';

  @override
  String get editCollection => 'Edit collection';

  @override
  String get createCollection => 'Create collection';

  @override
  String get deleteCollection => 'Delete collection';

  @override
  String get collectionsEmptyTitle => 'Create your first collection';

  @override
  String get collectionsEmptyMessage =>
      'Vacation, movie night. Items from different categories shine together too.';

  @override
  String get collectionEmpty =>
      'Nothing here yet. Tap Add items to choose the first ones.';

  @override
  String get searchCollections => 'Search collections';

  @override
  String get closeSearch => 'Close search';

  @override
  String get searchCollectionsHint => 'Search your collections';

  @override
  String get noCollectionFound => 'No collections found. Try another word.';

  @override
  String get collectionNameHint => 'Vacation, movie night';

  @override
  String get collectionNameRequired => 'Give the collection a name.';

  @override
  String get collectionNamePreview => 'Collection name';

  @override
  String get collectionDescriptionHint => 'What this collection is for';

  @override
  String get useCover => 'Use a cover photo';

  @override
  String get changeCover => 'Change cover';

  @override
  String get addItems => 'Add items';

  @override
  String addTo(String collection) {
    return 'Add to $collection';
  }

  @override
  String addItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items',
      one: 'Add 1 item',
      zero: 'Choose items',
    );
    return '$_temp0';
  }

  @override
  String get createNewItem => 'Create a new item';

  @override
  String get nothingFound => 'Nothing found. Try another word.';

  @override
  String get noItemsToAdd => 'There are no other items to add.';

  @override
  String get whichCollections => 'Which collections?';

  @override
  String get addToCollection => 'Add to a collection';

  @override
  String get changeCollections => 'Change collections';

  @override
  String onlyExistsIn(String collection) {
    return 'It only exists in $collection';
  }

  @override
  String get whichCategory => 'Which category should it go to?';

  @override
  String collectionDeletesOne(String item) {
    return '“$item” only exists here and will be deleted too.';
  }

  @override
  String collectionDeletesMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items only exist here and will be deleted too.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsInApp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count items stay in the app.',
      one: 'Its item stays in the app.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsInCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count items stay in their categories.',
      one: 'Its item stays in its category.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsOthersInApp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The other $count items stay in the app.',
      one: 'The other item stays in the app.',
    );
    return '$_temp0';
  }

  @override
  String collectionKeepsOthersInCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The other $count items stay in their categories.',
      one: 'The other item stays in its category.',
    );
    return '$_temp0';
  }

  @override
  String get searchNothingFound =>
      'Nothing found. Try another word or remove a filter.';

  @override
  String get searchNoItems => 'You don\'t have any items to search yet.';

  @override
  String get journalTitle => 'Your gems';

  @override
  String get journalBandEmpty => 'Finish your first item to get started';

  @override
  String journalDoneInYear(int count, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'done in $year',
      one: 'done in $year',
      zero: 'Nothing done in $year yet',
    );
    return '$_temp0';
  }

  @override
  String journalTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count done in total',
      one: '$count done in total',
    );
    return '$_temp0';
  }

  @override
  String journalSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saved',
      one: 'saved',
    );
    return '$_temp0';
  }

  @override
  String get journalEnjoying => 'enjoying';

  @override
  String journalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'done',
      one: 'done',
    );
    return '$_temp0';
  }

  @override
  String get journalReactions => 'Your reactions';

  @override
  String get journalByCategory => 'By category';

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
  String get share => 'Share';

  @override
  String get moreOptions => 'More options';

  @override
  String shareSwipePhoto(int index, int count) {
    return 'Swipe the photo · $index of $count';
  }

  @override
  String get previousPhoto => 'Previous photo';

  @override
  String get nextPhoto => 'Next photo';

  @override
  String get shareSend => 'Send';

  @override
  String get shareFormatStory => 'Portrait';

  @override
  String get shareFormatSquare => 'Square';

  @override
  String get shareCardPreview => 'Card preview';

  @override
  String get shareCardFailed => 'Couldn\'t share. Try again.';

  @override
  String get shareShowComment => 'Show comment';

  @override
  String quoted(String comment) {
    return '“$comment”';
  }

  @override
  String collectionCardMore(int count) {
    return 'and $count more';
  }

  @override
  String journalCardTitle(String year) {
    return 'My $year gems';
  }

  @override
  String get journalUndated => 'No date';

  @override
  String get journalUndatedHint => 'Tap to say when it was.';

  @override
  String get journalNothingInYear => 'Nothing done this year.';

  @override
  String get journalEmptyTitle => 'Your first gem is on its way';

  @override
  String get journalEmptyMessage =>
      'When you finish an item, it shows up here with the day and your reaction.';

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextYear => 'Next year';

  @override
  String get profile => 'Profile';

  @override
  String get account => 'Account';

  @override
  String get howToUse => 'How to use Trovero';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get howToUseHelp => 'Learn the basics or look up a feature';

  @override
  String get tutorialSummary => 'The basics, step by step';

  @override
  String get tutorialKeep => 'Keep what I made';

  @override
  String get tutorialDiscard => 'Leave without keeping';

  @override
  String get tutorialKept => 'All saved to your account.';

  @override
  String get tipPractice => 'Try it here';

  @override
  String get tipExampleCategory => 'Movies';

  @override
  String get tipExampleItem => 'A Trip to the Moon';

  @override
  String get tipExampleOtherItem => 'Metropolis';

  @override
  String get tipStatusTitle => 'Change the status';

  @override
  String get tipStatusSummary => 'Hold the item in the list';

  @override
  String get tipStatusSteps =>
      'In a list, hold an item. The three statuses appear around your finger.\nDrag to the status you want and let go.\nIf you prefer, tap the item\'s gem and choose.';

  @override
  String get tipWantedSummary => 'Double-tap the item';

  @override
  String get tipWantedSteps =>
      'In a list, double-tap an item you haven\'t started yet.\nIt gets the ring and moves to the top.\nTo remove the mark, double-tap again.';

  @override
  String get tipProgressSummary => 'Episode, page or level';

  @override
  String get tipProgressSteps =>
      'When you create or edit a category, turn on Keep where I left off.\nOpen an item you\'re enjoying and tap Note where I left off.\nThe note shows in the list, below the name.';

  @override
  String get tipProgressItem => 'Moby Dick';

  @override
  String get tipProgressExample => 'page 120';

  @override
  String get tipDrawTitle => 'Random pick';

  @override
  String get tipDrawSummary => 'The app chooses for you';

  @override
  String get tipDrawSteps =>
      'Tap the dice at the top of the Categories screen, a category or a collection.\nThe app picks something you haven\'t started yet. Start enjoying it or pick another.\nThe dice only show up with two or more items to pick from.';

  @override
  String get tipReceiveTitle => 'From other apps';

  @override
  String get tipReceiveSummary => 'A new item, already filled in';

  @override
  String get tipReceiveSteps =>
      'In another app, like Netflix or Google Maps, tap Share.\nChoose Trovero in the list of apps.\nCheck the item, already filled in, and save. Photos and screenshots work too.';

  @override
  String get tipCardsTitle => 'Cards';

  @override
  String get tipCardsSummary => 'Images to send to friends';

  @override
  String get tipCardsSteps =>
      'Open an item or a collection, tap ⋯ and then Share.\nChoose the format and tap Send. Your notes never appear.\nYour year becomes a card too: open Your gems, in Profile.';

  @override
  String get tutorialSkip => 'Skip';

  @override
  String tutorialProgress(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get introTitle => 'How Trovero works';

  @override
  String get introSummary =>
      'It\'s a place to organize everything you want to watch, read, play, visit or try.';

  @override
  String get introCategories => 'Categories';

  @override
  String get introCategoriesText =>
      'These are your topics. You create your own, like Movies, Books or Places.';

  @override
  String get introItems => 'Items';

  @override
  String get introItemsText =>
      'They live inside categories. In Movies, each movie is an item.';

  @override
  String get introStatus => 'Status';

  @override
  String get introStatusText =>
      'Shows where the item stands. Profile counts how many you\'ve finished.';

  @override
  String get introCollections => 'Collections';

  @override
  String get introCollectionsText =>
      'They bring together items from different categories, like a book and a place for your Vacation.';

  @override
  String get introStart => 'Let\'s practice';

  @override
  String get tutorialTapHere => 'Tap here';

  @override
  String get tutorialTapBand => 'Tap the lit band';

  @override
  String tutorialTapName(String name) {
    return 'Tap $name';
  }

  @override
  String get tutorialCreateCategoryDetail =>
      'Let\'s create your first category. At the end, you decide whether to keep it.';

  @override
  String get tutorialFillCategory => 'Type the category name';

  @override
  String get tutorialFillCategoryDetail =>
      'For example, Movies. Pick an icon and a color too, then tap Create category.';

  @override
  String get tutorialOpenCategoryDetail =>
      'Your category is ready! The others are just examples, so you can see how it looks.';

  @override
  String get tutorialAddItem => 'Tap New item';

  @override
  String get tutorialAddItemDetail =>
      'This is where the things you want to enjoy live.';

  @override
  String get tutorialFillItem => 'Type the item name';

  @override
  String get tutorialFillItemDetail =>
      'Something you want to enjoy. The rest is optional. Then tap Save item.';

  @override
  String get tutorialChooseStatus => 'Tap the gem';

  @override
  String get tutorialChooseStatusDetail =>
      'It shows the item\'s status: on your list, enjoying or done. Pick another one.';

  @override
  String get tutorialOpenCollections => 'Tap Collections';

  @override
  String get tutorialOpenCollectionsDetail =>
      'It\'s in the bottom bar. Collections bring together items from different categories.';

  @override
  String get tutorialCreateCollectionDetail => 'Let\'s create a collection.';

  @override
  String get tutorialFillCollection => 'Type the collection name';

  @override
  String get tutorialFillCollectionDetail =>
      'For example, Vacation. Then tap Create collection.';

  @override
  String get tutorialOpenCollectionDetail =>
      'The collection is still empty. Let\'s put some items in it.';

  @override
  String get tutorialAddToCollection => 'Tap Add items';

  @override
  String get tutorialAddToCollectionDetail =>
      'A collection can have items from any category.';

  @override
  String get tutorialAddAnotherDetail =>
      'One more to go, from another category, so you can see them together.';

  @override
  String get tutorialPickItem => 'Select two items';

  @override
  String get tutorialPickAnother => 'Select one more item';

  @override
  String get tutorialPickItemDetail =>
      'Choose items from different categories. Then confirm with the button below.';

  @override
  String get tutorialBackToCategories => 'Tap Categories';

  @override
  String get tutorialBackToCategoriesDetail =>
      'You put the item in another category. Let\'s go there.';

  @override
  String get tutorialOpenItemCategoryDetail =>
      'This is where the item you created is.';

  @override
  String get tutorialLeaveTitle => 'Leave the tutorial?';

  @override
  String get tutorialLeaveMessage =>
      'What you made here won\'t be kept. You can redo the tutorial from Profile.';

  @override
  String get tutorialLeave => 'Leave tutorial';

  @override
  String get tutorialDone => 'Done!';

  @override
  String get tutorialDoneDetail =>
      'The items are together in the collection and still in their categories. Want to keep what you made in your account? The examples won\'t be included.';

  @override
  String get tutorialExampleBooks => 'Books';

  @override
  String get tutorialExampleBooksItems =>
      'The Little Prince\nPride and Prejudice';

  @override
  String get tutorialExamplePlaces => 'Places';

  @override
  String get tutorialExamplePlacesItems => 'Grand Canyon\nLisbon';

  @override
  String get tutorialExampleGames => 'Games';

  @override
  String get tutorialExampleGamesItems => 'Minecraft\nChess';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyNote =>
      'By creating an account, with email or Google, you confirm that you are 13 or older and have read the Privacy policy. Tap to read it.';

  @override
  String get usageData => 'Send usage data';

  @override
  String get usageDataHelp =>
      'Features used and app errors. Never what you write.';

  @override
  String get usageConsentTitle => 'Help improve Trovero';

  @override
  String get usageConsentMessage =>
      'With your permission, the app sends Google Firebase which features you use and any errors that happen. It also sends device details, such as the model and approximate region.\n\nWhat you write, your photos and your links are never sent. You can change your mind anytime in Profile.';

  @override
  String get usageAllow => 'Allow';

  @override
  String get usageDeny => 'Don’t allow';

  @override
  String get preferences => 'Preferences';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutMessage =>
      'Your data leaves this phone and comes back when you sign in again.';

  @override
  String get signOutPendingMessage =>
      'Your latest changes haven\'t reached the cloud yet and will be lost. To keep them, check your internet before signing out.';

  @override
  String get signOutConfirm => 'Sign out';

  @override
  String get signOutAnyway => 'Sign out anyway';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deletingAccount => 'Deleting account...';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountMessage =>
      'Your categories, items, collections and photos will be erased from this phone and the cloud forever. This can\'t be undone.';

  @override
  String get deleteAccountConfirm => 'Delete forever';

  @override
  String get deleteAccountFailed =>
      'We couldn\'t delete your account. Check your internet and try again.';

  @override
  String get syncing => 'Syncing...';

  @override
  String get allSynced => 'Everything saved to the cloud';

  @override
  String get savedToCloud => 'Saved to the cloud';

  @override
  String get syncRetry => 'Try now';

  @override
  String get cloudOffline => 'Can\'t reach the cloud';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes haven\'t reached the cloud yet',
      one: '1 change hasn\'t reached the cloud yet',
    );
    return '$_temp0';
  }

  @override
  String get offlineNotice => 'You\'re offline. Reconnect to sync.';

  @override
  String get cloudUnreachableNotice =>
      'The cloud didn\'t respond. We\'ll try again.';

  @override
  String get firstLoadFailedTitle => 'Couldn\'t get your things';

  @override
  String get firstLoadFailedMessage =>
      'Check your internet and tap to try again.';
}
