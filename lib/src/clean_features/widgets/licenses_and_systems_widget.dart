import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/src/pages/licenses_page.dart';
import 'package:licenses/src/pages/systems_page.dart';

class LicensesAndSystemsWidget extends StatefulWidget {
  const LicensesAndSystemsWidget({
    super.key,
    required this.searchController,
    required this.onSearch,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearch;

  @override
  State<LicensesAndSystemsWidget> createState() =>
      _LicensesAndSystemsWidgetState();
}

class _LicensesAndSystemsWidgetState extends State<LicensesAndSystemsWidget> {
  final PageController pageController = PageController();
  TabSwitcherAlignStates state = TabSwitcherAlignStates.left;

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ColorScheme colorScheme = theme.colorScheme;

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          spacing: 10,
          children: [
            IsselTabSwitcher(
              color: colorScheme.surfaceContainer,
              height: 60,
              state: state,
              leftText: "Licencias",
              rightText: "Sistemas",
              onChanged: changeTabState,
            ),
            Expanded(
              child: PageView(
                physics: NeverScrollableScrollPhysics(),
                controller: pageController,
                children: [
                  LicensesPage(
                    searchController: widget.searchController,
                    onSearch: widget.onSearch,
                  ),
                  const SystemsPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void changeTabState(TabSwitcherAlignStates newState) {
    state = newState;
    switch (newState) {
      case TabSwitcherAlignStates.left:
        pageController.animateToPage(
          0,
          duration: Duration(milliseconds: 250),
          curve: Curves.linearToEaseOut,
        );
      case TabSwitcherAlignStates.right:
        pageController.animateToPage(
          1,
          duration: Duration(milliseconds: 250),
          curve: Curves.linearToEaseOut,
        );
    }
    setState(() {});
  }
}
