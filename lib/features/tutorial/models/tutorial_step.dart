import 'package:trovero/l10n/l10n.dart';

/// O que a pessoa precisa fazer agora no tutorial.
enum TutorialStep {
  createCategory(0),
  fillCategory(0),
  openCategory(1),
  addItem(1),
  fillItem(1),
  chooseStatus(2),
  review(2),
  openCollections(3),
  createCollection(3),
  fillCollection(3),
  openCollection(3),
  addToCollection(3),
  pickItem(3),
  done(3);

  const TutorialStep(this.chapter);

  /// Parte do tutorial: categoria, item, status e coleção.
  final int chapter;

  static const int chapterCount = 4;

  /// A instrução. [name] é o do registro que a pessoa criou e deve tocar.
  String messageIn(AppLocalizations l10n, String name) => switch (this) {
    createCategory => l10n.tutorialCreateCategory,
    fillCategory => l10n.tutorialFillCategory,
    openCategory => l10n.tutorialOpenCategory(name),
    addItem => l10n.tutorialAddItem,
    fillItem => l10n.tutorialFillItem,
    chooseStatus => l10n.tutorialChooseStatus,
    review => l10n.tutorialReview,
    openCollections => l10n.tutorialOpenCollections,
    createCollection => l10n.tutorialCreateCollection,
    fillCollection => l10n.tutorialFillCollection,
    openCollection => l10n.tutorialOpenCollection(name),
    addToCollection => l10n.tutorialAddToCollection,
    pickItem => l10n.tutorialPickItem(name),
    done => l10n.tutorialDone,
  };
}
