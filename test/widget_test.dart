import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/core/app/desktop_shell.dart';
import 'package:licenses/core/app/theme.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/inject_container.dart';
import 'package:licenses/src/clean_features/dialogs/add_license_dialog.dart';
import 'package:licenses/src/clean_features/dialogs/delete_license_dialog.dart';
import 'package:licenses/src/clean_features/entities/license_entity.dart';
import 'package:licenses/src/clean_features/entities/system_entity.dart';
import 'package:licenses/src/clean_features/inputs/add_new_license_input.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:licenses/src/models/licenses_model.dart';
import 'package:licenses/src/pages/licenses_page.dart';
import 'package:licenses/src/views/license_view.dart';
import 'package:provider/provider.dart';

const _system = SystemEntity(id: 'inventory', name: 'Inventario');
const _license = LicenseEntity(
  id: 'license-1',
  url: '',
  responsablePersonName: 'Ana',
  system: 'Inventario',
  company: 'Compañía de prueba con nombre amplio',
  license: 'ABC-123',
  status: true,
  limit: 12,
  uses: 1,
);

class _LicensesModelWithSystems extends Fake implements LicensesModel {
  @override
  Future<List<SystemEntity>> getSystems() async => [_system];
}

class _PopulatedLicensesModel extends Fake implements LicensesModel {
  _PopulatedLicensesModel(this.license);

  final LicenseEntity license;

  @override
  Future<List<LicenseEntity>> getlicenses() async => [license];
}

class _RecordingToastService extends Fake implements ToastService {
  final successes = <String>[];

  @override
  void success(String text) => successes.add(text);
}

class _DelayedLicenseSearch extends Fake implements LicensesModel {
  final results = Completer<List<LicenseEntity>>();
  String? query;

  @override
  Future<List<LicenseEntity>> getlicenses() async => [];

  @override
  Future<List<LicenseEntity>> searchLicense(String license) {
    query = license;
    return results.future;
  }
}

void main() {
  testWidgets('A license pill copies its code or opens the details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final searchController = TextEditingController();
    addTearDown(searchController.dispose);
    final navigation = NavigationService();
    final toasts = _RecordingToastService();
    locator.pushNewScope(
      init: (scope) {
        scope.registerSingleton<NavigationService>(navigation);
        scope.registerSingleton<ToastService>(toasts);
      },
    );
    addTearDown(locator.popScope);
    final clipboardWrites = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboardWrites.add(call.arguments['text'] as String);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LicensesController(
          licensesModel: _PopulatedLicensesModel(_license),
        ),
        child: MaterialApp(
          navigatorKey: navigation.navigatorKey,
          home: Scaffold(
            body: LicensesPage(
              searchController: searchController,
              onSearch: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pill = find.byType(IsselPill);
    expect(pill, findsOneWidget);
    Finder inPill(Finder matching) =>
        find.descendant(of: pill, matching: matching);
    expect(inPill(find.text(_license.company)), findsOneWidget);
    expect(inPill(find.text(_license.license)), findsNothing);
    final thumbnail = inPill(find.byType(IsselAssetContainer));
    expect(tester.getSize(thumbnail), const Size.square(36));
    final thumbnailClip = inPill(
      find.ancestor(of: thumbnail, matching: find.byType(ClipRRect)),
    );
    expect(tester.getSize(thumbnailClip), const Size.square(36));
    expect(
      tester.widget<ClipRRect>(thumbnailClip).clipBehavior,
      isNot(Clip.none),
    );
    expect(inPill(find.byType(IsselCaptionButton)), findsOneWidget);

    await tester.tap(inPill(find.byTooltip('Copiar licencia')).hitTestable());
    await tester.pumpAndSettle();
    expect(clipboardWrites, [_license.license]);
    expect(toasts.successes, ['Licencia copiada al portapapeles']);
    expect(find.byType(LicenseView), findsNothing);

    await tester.tap(inPill(find.text(_license.company)).hitTestable());
    await tester.pumpAndSettle();
    expect(
      tester.widget<LicenseView>(find.byType(LicenseView)).license,
      _license,
    );
  });

  testWidgets('Desktop license details fade in and out of the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navigation = NavigationService(initialPage: AppPage.workspace);
    locator.pushNewScope(
      init: (scope) => scope.registerSingleton<NavigationService>(navigation),
    );
    addTearDown(locator.popScope);
    final searchController = TextEditingController();
    addTearDown(searchController.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LicensesController(
          licensesModel: _PopulatedLicensesModel(_license),
        ),
        child: MaterialApp(
          theme: ThemeData(
            platform: TargetPlatform.windows,
            pageTransitionsTheme: windowsRouteTransitions,
          ),
          navigatorKey: navigation.navigatorKey,
          navigatorObservers: [navigation],
          builder: (_, child) =>
              DesktopShell(navigation: navigation, child: child!),
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            settings: const RouteSettings(arguments: AppPage.workspace),
            builder: (_) => Scaffold(
              body: LicensesPage(
                searchController: searchController,
                onSearch: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final list = find.byType(LicensesPage);
    final detail = find.byType(LicenseView);
    final listElement = tester.element(list);
    final caption = tester.element(find.byType(IsselDesktopCaption));
    await tester.tap(find.text(_license.company).hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final fade = tester.widget<FadeTransition>(
      find.ancestor(of: detail, matching: find.byType(FadeTransition)),
    );
    expect(fade.opacity.status, AnimationStatus.forward);
    expect(fade.opacity.value, inExclusiveRange(0.0, 1.0));
    expect(tester.element(find.byType(IsselDesktopCaption)), same(caption));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Volver'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(fade.opacity.status, AnimationStatus.reverse);
    expect(fade.opacity.value, inExclusiveRange(0.0, 1.0));
    await tester.pumpAndSettle();

    expect(detail, findsNothing);
    expect(tester.element(list), same(listElement));
    expect(find.text(_license.company), findsOneWidget);
    expect(tester.element(find.byType(IsselDesktopCaption)), same(caption));
  });

  testWidgets('Enter searches and the inline clear discards pending results', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final model = _DelayedLicenseSearch();
    final searchController = TextEditingController();
    final licensesController = LicensesController(licensesModel: model);
    addTearDown(searchController.dispose);
    addTearDown(licensesController.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: licensesController,
        child: MaterialApp(
          home: Scaffold(
            body: LicensesPage(
              searchController: searchController,
              onSearch: licensesController.searchLicense,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final input = find.byType(IsselTextFormField);
    final newButton = find.widgetWithText(IsselButton, 'Nuevo');
    final empty = find.text('No hay licencias');
    expect(empty, findsOneWidget);
    expect(
      tester.getCenter(input).dy,
      closeTo(tester.getCenter(newButton).dy, 1),
    );
    expect(tester.getCenter(empty).dx, closeTo(180, 1));
    expect(find.text('Licencias Activas'), findsNothing);

    final field = find.byType(TextField);
    await tester.enterText(field, 'ABC-123');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(model.query, 'ABC-123');

    final clear = find.byTooltip('Limpiar búsqueda');
    expect(tester.getCenter(clear).dy, closeTo(tester.getCenter(input).dy, 1));
    await tester.tap(clear);
    await tester.pump();
    expect(tester.widget<TextField>(field).controller?.text, isEmpty);

    model.results.complete(const [
      LicenseEntity(
        id: 'pending',
        url: '',
        responsablePersonName: 'Ana',
        system: 'Inventario',
        company: 'Resultado anterior',
        license: 'ABC-123',
        status: true,
        limit: 1,
        uses: 0,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(empty, findsOneWidget);
    expect(find.text('Resultado anterior'), findsNothing);
  });

  testWidgets('Creating a license validates and saves the typed limit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(960, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AddNewLicenseInput? result;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) =>
            LicensesController(licensesModel: _LicensesModelWithSystems()),
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showDialog<AddNewLicenseInput>(
                    context: context,
                    builder: (_) => const AddLicenseDialog(),
                  );
                },
                child: const Text('Nueva licencia'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Nueva licencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<SystemEntity>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_system.name).last);
    await tester.pumpAndSettle();

    Finder fieldWithHint(String hint) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.hintText == hint,
    );

    await tester.enterText(fieldWithHint('Cliente'), 'Una empresa');
    await tester.enterText(fieldWithHint('Página Web'), 'example.com');
    await tester.enterText(fieldWithHint('Responsable'), 'Ana');

    final limitField = find.descendant(
      of: find.byType(IsselStepperField),
      matching: find.byType(TextField),
    );
    await tester.enterText(limitField, '2.5');
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa un límite entero.'), findsOneWidget);
    expect(result, isNull);

    await tester.enterText(limitField, '12');
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    expect(find.byType(AddLicenseDialog), findsNothing);
    expect(result?.system, _system);
    expect(result?.limit, 12);
  });

  testWidgets(
    'License deletion requires an exact confirmation on a short window',
    (tester) async {
      tester.view.physicalSize = const Size(360, 440);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => IsselDesktopScaffold(
            caption: const Text('Licencias'),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showDialog<bool>(
                    context: context,
                    builder: (_) => const DeleteLicenseDialog(item: 'ABC-123'),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();
      final input = find.byType(TextField);
      tester.view.viewInsets = const FakeViewPadding(bottom: 120);
      await tester.pumpAndSettle();
      await tester.ensureVisible(input);

      final deleteButton = find.widgetWithText(IsselButton, 'Eliminar');
      expect(tester.widget<IsselButton>(deleteButton).onTap, isNull);

      await tester.enterText(input, 'abc-123');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(DeleteLicenseDialog), findsOneWidget);
      expect(result, isNull);

      await tester.enterText(input, 'ABC-123');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(DeleteLicenseDialog), findsNothing);
      expect(result, isTrue);
    },
  );
}
