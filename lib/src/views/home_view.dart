import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/core/app/desktop_shell.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/src/clean_features/widgets/licenses_and_systems_widget.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:licenses/src/pages/licenses_page.dart';
import 'package:licenses/src/pages/systems_page.dart';
import 'package:provider/provider.dart';

import '../../inject_container.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = DesktopShell.sectionOf(context);
    if (section != null) return _buildDesktop(section);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Bienvenido!',
                    style: theme.textTheme.displayLarge?.copyWith(
                      color: colors.onPrimary,
                    ),
                  ),
                  const Gap(20),
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width * 0.75,
                    child: Text(
                      'Gestiona y supervisa las licencias de todos tus sistemas.',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(30),
            LicensesAndSystemsWidget(
              searchController: _searchController,
              onSearch: _search,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktop(TabSwitcherAlignStates section) {
    final colors = Theme.of(context).colorScheme;
    final showLicenses = section == TabSwitcherAlignStates.left;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 12.0 : 24.0;
            return Padding(
              padding: EdgeInsets.all(padding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: SizedBox.expand(
                    child: Card(
                      margin: EdgeInsets.zero,
                      elevation: 0,
                      color: colors.surface,
                      child: Padding(
                        padding: EdgeInsets.all(padding),
                        child: showLicenses
                            ? LicensesPage(
                                searchController: _searchController,
                                onSearch: _search,
                              )
                            : const SystemsPage(),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _search(String value) async {
    final controller = context.read<LicensesController>();
    final response = await controller.searchLicense(value.trim());
    if (!mounted || response.message == null) return;

    final toastService = locator<ToastService>();
    if (response.success) {
      toastService.success(response.message!);
    } else {
      toastService.error(response.message!);
    }
  }
}
