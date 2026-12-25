import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/share/controllers/share_card_controller.dart';

/// As fotos que podem entrar em um cartão. Mostra uma, e arrastar troca.
class ShareCardPhotos extends StatefulWidget {
  const ShareCardPhotos({
    super.key,
    required this.count,
    required this.itemBuilder,
  });

  final int count;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<ShareCardPhotos> createState() => _ShareCardPhotosState();
}

class _ShareCardPhotosState extends State<ShareCardPhotos> {
  late final _pages = PageController(
    initialPage: context.read<ShareCardController>().photoIndex,
  );

  /// Acompanha as setas de fora do cartão.
  void _follow(int index) {
    if (!_pages.hasClients || _pages.page!.round() == index) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      return _pages.jumpToPage(index);
    }
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final index = context.watch<ShareCardController>().photoIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow(index);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    controller: _pages,
    // Carrega antes as fotos vizinhas.
    allowImplicitScrolling: true,
    itemCount: widget.count,
    onPageChanged: context.read<ShareCardController>().selectPhoto,
    itemBuilder: widget.itemBuilder,
  );
}
