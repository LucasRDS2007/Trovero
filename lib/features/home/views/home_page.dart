import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/views/categories_view.dart';
import 'package:trovero/features/collections/controllers/collection_search_controller.dart';
import 'package:trovero/features/collections/views/collections_view.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/home_bottom_bar.dart';
import 'package:trovero/features/home/views/widgets/home_tab_pages.dart';
import 'package:trovero/features/profile/controllers/profile_controller.dart';
import 'package:trovero/features/profile/views/profile_view.dart';

/// Tela principal: as áreas do app e a barra de baixo.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const String route = '/home';

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<HomeController>().tab;

    return PopScope(
      // O voltar do celular passa por Categorias antes de sair do app.
      canPop: tab == HomeTab.categories,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.read<HomeController>().select(HomeTab.categories);
      },
      child: Scaffold(
        extendBody: true,
        // Só Coleções tem um campo, o de busca.
        resizeToAvoidBottomInset: tab == HomeTab.collections,
        bottomNavigationBar: const HomeBottomBar(),
        body: SafeArea(
          bottom: false,
          child: HomeTabPages(
            children: [
              const CategoriesView(),
              ChangeNotifierProvider(
                create: (context) => CollectionSearchController(context.read()),
                child: const CollectionsView(),
              ),
              ChangeNotifierProvider(
                create: (context) =>
                    ProfileController(context.read(), context.read()),
                child: const ProfileView(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
