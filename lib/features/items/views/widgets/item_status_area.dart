import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/features/items/views/widgets/item_status_wheel.dart';

/// Deixa mudar o status do [item] direto na lista: segurar abre a meia-lua
/// ([ItemStatusWheel]), arrastar escolhe e soltar confirma.
///
/// O `ItemStatusButton` dentro do [child] abre a mesma meia-lua com um toque.
class ItemStatusArea extends StatefulWidget {
  const ItemStatusArea({
    super.key,
    required this.item,
    required this.child,
    this.statusNames,
    this.asksReview = true,
  });

  final Item item;
  final Widget child;

  /// Nomes dos status na categoria (ver `ItemStatus.nameIn`).
  final List<String>? statusNames;

  /// Ao concluir, abre o painel "Como foi?".
  final bool asksReview;

  /// A área em volta de [context], ou `null` em listas que não mudam o status.
  static ItemStatusAreaState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<ItemStatusAreaState>();

  @override
  State<ItemStatusArea> createState() => ItemStatusAreaState();
}

class ItemStatusAreaState extends State<ItemStatusArea> {
  GlobalKey<ItemStatusWheelState>? _wheel;
  OverlayEntry? _entry;

  /// Faz o voltar do celular fechar a meia-lua, e não a tela.
  LocalHistoryEntry? _history;

  /// Abre em volta de [position], na tela. Com [isHeld], o dedo ainda está nela.
  void open(Offset position, {bool isHeld = false}) {
    if (_entry != null) return;

    final overlay = Overlay.of(context, rootOverlay: true);
    final box = overlay.context.findRenderObject()! as RenderBox;
    final wheel = GlobalKey<ItemStatusWheelState>();
    final entry = OverlayEntry(
      builder: (_) => ItemStatusWheel(
        key: wheel,
        anchor: box.globalToLocal(position),
        current: widget.item.status,
        names: widget.statusNames,
        isHeld: isHeld,
        onSelected: _select,
        onClosed: _remove,
      ),
    );
    final history = LocalHistoryEntry(
      impliesAppBarDismissal: false,
      onRemove: () {
        _history = null;
        // Já é `null` se quem saiu foi a lista inteira.
        _wheel?.currentState?.close();
      },
    );
    _wheel = wheel;
    _entry = entry;
    _history = history;
    overlay.insert(entry);
    ModalRoute.of(context)?.addLocalHistoryEntry(history);
    HapticFeedback.mediumImpact();
  }

  Future<void> _select(ItemStatus status) async {
    final items = context.read<ItemsController>();
    final item = widget.item;
    // Com um filtro na busca, o item pode sair da lista ao mudar.
    final navigator = Navigator.of(context);
    await items.setStatusFromList(item, status);

    if (!widget.asksReview) return;
    final isNowDone = status == ItemStatus.done && item.status != status;
    final saved = items.byId(item.id);
    if (!isNowDone || saved == null || !navigator.mounted) return;
    await ItemReviewSheet.show(navigator.context, saved);
  }

  void _remove() {
    _entry
      ?..remove()
      ..dispose();
    _entry = null;
    _wheel = null;
    _history?.remove();
  }

  @override
  void dispose() {
    _remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // O leitor de tela usa o botão da pedra.
      excludeFromSemantics: true,
      onLongPressStart: (details) => open(details.globalPosition, isHeld: true),
      onLongPressMoveUpdate: (details) =>
          _wheel?.currentState?.track(details.globalPosition),
      onLongPressEnd: (_) => _wheel?.currentState?.release(),
      onLongPressCancel: () => _wheel?.currentState?.close(),
      child: widget.child,
    );
  }
}
