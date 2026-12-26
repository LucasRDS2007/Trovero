/// Uma opção fixa do app que não é um `enum`, para poder ser registrada.
abstract interface class UsageOption {
  String get id;
}

/// O que o app registra sobre o uso das funções. A lista para a política de privacidade
/// sai daqui: ao mudar, atualize as duas.
enum UsageEvent {
  // Tutorial
  tutorialStarted('tutorial_started'),
  tutorialStep('tutorial_step'),
  tutorialFinished('tutorial_finished'),
  tutorialSkipped('tutorial_skipped'),
  tipOpened('tip_opened'),

  // Categorias
  categoryCreated('category_created'),
  categoryDeleted('category_deleted'),
  orderChanged('order_changed'),

  // Itens
  itemCreated('item_created'),
  itemStatusChanged('item_status_changed'),
  itemReviewed('item_reviewed'),
  itemWanted('item_wanted'),
  progressSaved('progress_saved'),
  shortcutUsed('shortcut_used'),
  itemDeleted('item_deleted'),
  itemRestored('item_restored'),

  // Coleções
  collectionCreated('collection_created'),
  collectionDeleted('collection_deleted'),
  collectionItemsAdded('collection_items_added'),

  // Sorteio e compartilhar
  drawStarted('draw_started'),
  drawAccepted('draw_accepted'),
  shareReceived('share_received'),
  linkFilled('link_filled'),
  cardOpened('card_opened'),
  cardShared('card_shared'),

  // O app
  librarySize('library_size'),
  themeChanged('theme_changed');

  const UsageEvent(this.key);

  /// Nome no Firebase. Não mude: o histórico ficaria dividido em dois.
  final String key;
}
