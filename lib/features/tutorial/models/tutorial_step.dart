import 'package:trovero/l10n/l10n.dart';

/// O que a pessoa precisa fazer agora no tutorial.
enum TutorialStep {
  createCategory(0),
  fillCategory(0),
  openCategory(1),
  addItem(1),
  fillItem(1),
  backToCategories(1),
  openItemCategory(1),
  chooseStatus(2),
  openCollections(3),
  createCollection(3),
  fillCollection(3),
  openCollection(3),
  addToCollection(3),
  pickItem(3),
  addAnother(3),
  pickAnother(3),
  done(3);

  const TutorialStep(this.chapter);

  /// Parte do tutorial: categoria, item, status e coleção.
  final int chapter;

  static const int chapterCount = 4;

  /// O que fazer, em poucas palavras: muita gente só lê isto. [name] é o do registro
  /// que a pessoa criou e deve tocar.
  String actionIn(AppLocalizations l10n, String name) => switch (this) {
    createCategory || createCollection => l10n.tutorialTapBand,
    fillCategory => l10n.tutorialFillCategory,
    openCategory ||
    openItemCategory ||
    openCollection => l10n.tutorialTapName(name),
    backToCategories => l10n.tutorialBackToCategories,
    addItem => l10n.tutorialAddItem,
    fillItem => l10n.tutorialFillItem,
    chooseStatus => l10n.tutorialChooseStatus,
    openCollections => l10n.tutorialOpenCollections,
    fillCollection => l10n.tutorialFillCollection,
    addToCollection || addAnother => l10n.tutorialAddToCollection,
    pickItem => l10n.tutorialPickItem,
    pickAnother => l10n.tutorialPickAnother,
    done => l10n.tutorialDone,
  };

  /// A explicação que acompanha a ação.
  String detailIn(AppLocalizations l10n) => switch (this) {
    createCategory => l10n.tutorialCreateCategoryDetail,
    fillCategory => l10n.tutorialFillCategoryDetail,
    openCategory => l10n.tutorialOpenCategoryDetail,
    addItem => l10n.tutorialAddItemDetail,
    fillItem => l10n.tutorialFillItemDetail,
    backToCategories => l10n.tutorialBackToCategoriesDetail,
    openItemCategory => l10n.tutorialOpenItemCategoryDetail,
    chooseStatus => l10n.tutorialChooseStatusDetail,
    openCollections => l10n.tutorialOpenCollectionsDetail,
    createCollection => l10n.tutorialCreateCollectionDetail,
    fillCollection => l10n.tutorialFillCollectionDetail,
    openCollection => l10n.tutorialOpenCollectionDetail,
    addToCollection => l10n.tutorialAddToCollectionDetail,
    pickItem || pickAnother => l10n.tutorialPickItemDetail,
    addAnother => l10n.tutorialAddAnotherDetail,
    done => l10n.tutorialDoneDetail,
  };
}
