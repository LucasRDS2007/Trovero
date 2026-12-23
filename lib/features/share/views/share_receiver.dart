import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/share/models/share_repository.dart';

/// Abre um item novo com o que outro app compartilhou. Fica em volta da Home: sem
/// uma conta, o conteúdo espera a pessoa entrar.
class ShareReceiver extends StatefulWidget {
  const ShareReceiver({super.key, required this.child});

  final Widget child;

  @override
  State<ShareReceiver> createState() => _ShareReceiverState();
}

class _ShareReceiverState extends State<ShareReceiver> {
  static const ShareRepository _repository = ShareRepository();

  @override
  void initState() {
    super.initState();
    _repository.listen(_open);
    _open();
  }

  @override
  void dispose() {
    _repository.listen(null);
    super.dispose();
  }

  Future<void> _open() async {
    final shared = await _repository.take();
    if (shared == null || !mounted) return;
    ItemFormPage.create(
      context,
      categoryId: context.read<CategoriesController>().onlyCategoryId,
      shared: shared,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
