import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/core/app/consts.dart';
import 'package:licenses/src/clean_features/entities/ctrl_response.dart';
import 'package:licenses/src/clean_features/entities/system_entity.dart';
import 'package:licenses/src/clean_features/inputs/add_new_license_input.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:provider/provider.dart';

import 'vision_dialog.dart';

class AddLicenseDialog extends StatefulWidget {
  const AddLicenseDialog({super.key});

  @override
  State<AddLicenseDialog> createState() => _AddLicenseDialogState();
}

class _AddLicenseDialogState extends State<AddLicenseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _limitKey = GlobalKey<FormFieldState<double>>();
  final _clientController = TextEditingController();
  final _websiteController = TextEditingController();
  final _responsibleController = TextEditingController();
  late final Future<CtrlResponse> _systemsRequest;
  SystemEntity? _selectedSystem;

  @override
  void initState() {
    super.initState();
    _systemsRequest = context.read<LicensesController>().getSystems();
  }

  @override
  void dispose() {
    _clientController.dispose();
    _websiteController.dispose();
    _responsibleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final systems = context.watch<LicensesController>().systems;

    return Form(
      key: _formKey,
      child: VisionDialog(
        title: 'Crear licencia',
        icon: Icons.vpn_key_outlined,
        actionLabel: 'Crear',
        actionEnabled: systems.isNotEmpty,
        onAction: _createLicense,
        onCancel: () => Navigator.of(context).pop(),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FutureBuilder<CtrlResponse>(
              future: _systemsRequest,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const IsselShimmer(width: double.infinity, height: 60);
                }

                final systemsUnavailable =
                    snapshot.hasError || snapshot.data?.success == false;

                return IsselDropdown2<SystemEntity>(
                  color: colors.surfaceContainer,
                  height: 60,
                  items: [
                    for (final system in systems)
                      DropdownMenuItem(value: system, child: Text(system.name)),
                  ],
                  value: _selectedSystem,
                  hintText: systemsUnavailable
                      ? 'Error al cargar sistemas'
                      : systems.isEmpty
                      ? 'No hay sistemas disponibles'
                      : 'Sistema',
                  onChanged: (value) => setState(() => _selectedSystem = value),
                  validator: (value) =>
                      value == null ? 'Selecciona un sistema.' : null,
                );
              },
            ),
            IsselTextFormField(
              controller: _clientController,
              hintText: 'Cliente',
              prefixIcon: Icons.business_outlined,
              fillColor: colors.surfaceContainer,
              textInputAction: TextInputAction.next,
              validator: _validateRequired,
            ),
            _buildWebsiteField(colors),
            IsselTextFormField(
              controller: _responsibleController,
              hintText: 'Responsable',
              prefixIcon: Icons.person_outline,
              fillColor: colors.surfaceContainer,
              textInputAction: TextInputAction.next,
              validator: _validateRequired,
            ),
            FormField<double>(
              key: _limitKey,
              initialValue: 1,
              validator: (value) =>
                  value != null && value == value.roundToDouble()
                  ? null
                  : 'Ingresa un límite entero.',
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  IsselStepperField(
                    backColor: colors.surfaceContainer,
                    counterColor: colors.surface,
                    title: 'Límite',
                    initValue: 1,
                    minValue: 1,
                    maxValue: 99,
                    onChanged: field.didChange,
                  ),
                  if (field.errorText case final error?)
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        error,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebsiteField(ColorScheme colors) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _websiteController,
      builder: (context, value, field) {
        final website = value.text.trim();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(child: field!),
            if (website.isNotEmpty)
              IsselAssetContainer(
                asset: AppAssets.key,
                network: website,
                color: colors.surfaceContainer,
                width: 60,
                height: 60,
              ),
          ],
        );
      },
      child: IsselTextFormField(
        controller: _websiteController,
        hintText: 'Página Web',
        prefixIcon: Icons.web_outlined,
        fillColor: colors.surfaceContainer,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.next,
        validator: _validateRequired,
      ),
    );
  }

  String? _validateRequired(String? value) =>
      value == null || value.isEmpty ? 'Esto no puede estar vacío.' : null;

  void _createLicense() {
    if (ModalRoute.isCurrentOf(context) != true) return;

    // The stepper commits typed values when its field loses focus.
    final focusManager = FocusManager.instance;
    focusManager.primaryFocus?.unfocus();
    focusManager.applyFocusChangesIfNeeded();
    if (!_formKey.currentState!.validate()) return;

    final system = _selectedSystem;
    if (system == null) return;

    final input = AddNewLicenseInput(
      url: _websiteController.text,
      responsablePersonName: _responsibleController.text,
      system: system,
      company: _clientController.text,
      limit: _limitKey.currentState!.value!.toInt(),
    );
    Navigator.pop(context, input);
  }
}
