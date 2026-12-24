import 'package:flutter/widgets.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/models/item_review.dart';

/// Estado do painel "Como foi?".
class ItemReviewController extends ChangeNotifier {
  ItemReviewController(this._items, this._item)
    : _reaction = _item.reaction,
      _doneOn = _item.review?.doneOn,
      comment = TextEditingController(text: _item.review?.comment);

  final ItemsController _items;
  final Item _item;
  final TextEditingController comment;

  ItemReaction? get reaction => _reaction;
  ItemReaction? _reaction;

  DateTime? get doneOn => _doneOn;
  DateTime? _doneOn;

  void selectReaction(ItemReaction? reaction) {
    _reaction = reaction;
    notifyListeners();
  }

  void selectDate(DateTime? date) {
    _doneOn = date;
    notifyListeners();
  }

  Future<void> save() {
    final text = comment.text.trim();
    return _items.setReview(
      _item,
      ItemReview(
        rating: _reaction?.rating,
        comment: text.isEmpty ? null : text,
        doneOn: _doneOn,
      ),
    );
  }

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }
}
