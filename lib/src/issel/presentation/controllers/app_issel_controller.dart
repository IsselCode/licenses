import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:issel_code_widgets/issel_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/app/consts.dart';

class AppIsselController extends IsselAppController {
  AppIsselController._(
    this._preferences, {
    required ThemeMode themeMode,
    required this._startMaximized,
    required this._confirmOnClose,
    super.navigation,
  }) : _savedThemeMode = themeMode,
       super(
         config: IsselAppConfig(
           title: 'Licencias',
           lightTheme: const IsselThemeConfig(
             colors: IsselThemeColors.light(secondary: AppColors.secondary),
           ),
           darkTheme: const IsselThemeConfig(
             colors: IsselThemeColors.dark(
               secondary: AppColors.secondary,
               onPrimary: AppColors.white,
               onSecondary: AppColors.white,
               onSurface: AppColors.white,
               onError: AppColors.white,
             ),
           ),
           themeMode: themeMode,
         ),
       );

  static const _themeKey = 'desktop.themeMode';
  static const _startMaximizedKey = 'desktop.startMaximized';
  static const _confirmOnCloseKey = 'desktop.confirmOnClose';

  final SharedPreferencesAsync _preferences;
  ThemeMode _savedThemeMode;
  bool _startMaximized;
  bool _confirmOnClose;
  bool _saving = false;

  bool get startMaximized => _startMaximized;
  bool get confirmOnClose => _confirmOnClose;
  bool get isSaving => _saving;

  static Future<AppIsselController> load({
    IsselNavigationService? navigation,
    SharedPreferencesAsync? preferences,
  }) async {
    final store = preferences ?? SharedPreferencesAsync();
    final values = await store.getAll(
      allowList: const {_themeKey, _startMaximizedKey, _confirmOnCloseKey},
    );
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == values[_themeKey],
      orElse: () => ThemeMode.light,
    );
    return AppIsselController._(
      store,
      themeMode: themeMode,
      startMaximized: values[_startMaximizedKey] == true,
      confirmOnClose: values[_confirmOnCloseKey] == true,
      navigation: navigation,
    );
  }

  Future<AppResult<void>> setThemeMode(ThemeMode mode) => _save(
    () {
      theme.setThemeMode(mode);
      return _preferences.setString(_themeKey, mode.name);
    },
    onSaved: () => _savedThemeMode = mode,
    onFailure: () => theme.setThemeMode(_savedThemeMode),
  );

  Future<AppResult<void>> setStartMaximized(bool value) => _save(
    () => _preferences.setBool(_startMaximizedKey, value),
    onSaved: () => _startMaximized = value,
  );

  Future<AppResult<void>> setConfirmOnClose(bool value) => _save(
    () => _preferences.setBool(_confirmOnCloseKey, value),
    onSaved: () => _confirmOnClose = value,
  );

  Future<AppResult<void>> _save(
    Future<void> Function() write, {
    required VoidCallback onSaved,
    VoidCallback? onFailure,
  }) async {
    if (isDisposed || _saving) {
      return const AppResult.error(
        AppFailure(message: 'Ya hay un cambio en curso.'),
      );
    }
    _saving = true;
    notifyIfActive();
    try {
      await write();
      if (!isDisposed) onSaved();
      return const AppResult.success(null);
    } on Exception catch (error, stackTrace) {
      if (!isDisposed) onFailure?.call();
      return AppResult.error(
        AppFailure(
          message: 'No se pudo guardar la configuración.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    } finally {
      _saving = false;
      notifyIfActive();
    }
  }
}
