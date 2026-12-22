import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/views/categories_view.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/home_bottom_bar.dart';
import 'package:trovero/features/profile/views/profile_view.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';

/// Tela principal: a área escolhida e a barra de baixo.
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
        bottomNavigationBar: const HomeBottomBar(),
        body: IndexedStack(
          index: tab.index,
          children: const [
            CategoriesView(),
            _UnderConstruction(title: 'Coleções'),
            ProfileView(),
          ],
        ),
      ),
    );
  }
}

/// Provisório, até a área ser desenvolvida.
class _UnderConstruction extends StatelessWidget {
  const _UnderConstruction({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppPageTitle(title: title),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
          child: Text(
            'Em construção.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
