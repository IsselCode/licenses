import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/src/pages/licenses_page.dart';
import 'package:licenses/src/pages/systems_page.dart';
import 'package:provider/provider.dart';

class LicensesAndSystemsWidget extends StatefulWidget {
  const LicensesAndSystemsWidget({super.key});

  @override
  State<LicensesAndSystemsWidget> createState() => _LicensesAndSystemsWidgetState();
}

class _LicensesAndSystemsWidgetState extends State<LicensesAndSystemsWidget> {

  PageController pageController = PageController();
  TabSwitcherAlignStates state = TabSwitcherAlignStates.left;

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ColorScheme colorScheme = theme.colorScheme;
    TextTheme textTheme = theme.textTheme;
    Size size = MediaQuery.of(context).size;

    return Expanded(
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25))
          ),
          child: Column(
            spacing: 10,
            children: [
              IsselTabSwitcher(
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
                    LicensesPage(),
                    SystemsPage()
                  ],
                )
              )
            ],
          ),
        )
    );
  }

  void changeTabState(TabSwitcherAlignStates newState) {
    state = newState;
    switch (newState) {
      case TabSwitcherAlignStates.left:
        pageController.animateToPage(
          0,
          duration: Duration(milliseconds: 250),
          curve: Curves.linearToEaseOut
        );
      case TabSwitcherAlignStates.right:
        pageController.animateToPage(
          1,
          duration: Duration(milliseconds: 250),
          curve: Curves.linearToEaseOut
        );
    }
    setState(() {});
  }

}
