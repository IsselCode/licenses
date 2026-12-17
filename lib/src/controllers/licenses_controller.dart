import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:licenses/src/clean_features/entities/ctrl_response.dart';
import 'package:licenses/src/clean_features/entities/license_entity.dart';
import 'package:licenses/src/clean_features/entities/system_entity.dart';
import 'package:licenses/src/clean_features/inputs/add_new_license_input.dart';
import 'package:licenses/src/models/licenses_model.dart';

import '../../core/errors/exceptions.dart';

class LicensesController extends ChangeNotifier {

  LicensesModel licensesModel;

  LicensesController({
    required this.licensesModel
  });

  List<SystemEntity> systems = [];
  List<LicenseEntity> allLicenses = [];
  List<LicenseEntity> showedLicenses = [];
  int _searchRequest = 0;

  Future<CtrlResponse> addSystem(String name) async {

    try {
      SystemEntity response = await licensesModel.addSystem(name);
      systems.add(response);
      notifyListeners();
      return CtrlResponse(success: true,);
    } on AppException catch(e) {
      return CtrlResponse(
        success: false,
        message: e.message
      );
    }

  }

  Future<CtrlResponse> deleteSystem(SystemEntity systemEntity) async {

    try {
      await licensesModel.deleteSystem(systemEntity.id);
      systems.remove(systemEntity);
      notifyListeners();
      return CtrlResponse(success: true,);
    } on AppException catch(e) {
      return CtrlResponse(
        success: false,
        message: e.message
      );
    }

  }

  Future<CtrlResponse> getSystems() async {

    if (systems.length > 0) {
      return CtrlResponse(success: true);
    }

    try {
      List<SystemEntity> response = await licensesModel.getSystems();
      systems = response;
      notifyListeners();
      return CtrlResponse(success: true);
    } on AppException catch(e) {
      return CtrlResponse(
        success: false,
        message: e.message
      );
    }
  }

  // Licencias
  Future<CtrlResponse> getLicenses({bool refresh = false}) async {

    if (allLicenses.length > 0 && !refresh) {
      return CtrlResponse(success: true);
    }

    try {
      List<LicenseEntity> response = await licensesModel.getlicenses();
      allLicenses = response;
      showedLicenses = response;
      notifyListeners();
      return CtrlResponse(success: true,);
    } on AppException catch(e) {
      return CtrlResponse(
        success: false,
        message: e.message
      );
    }

  }

  Future<CtrlResponse> searchLicense(String license) async {
    final request = ++_searchRequest;

    if (license.isEmpty) {
      showedLicenses = allLicenses;
      notifyListeners();
      return CtrlResponse(success: true);
    }

    try {
      List<LicenseEntity> response = await licensesModel.searchLicense(license);
      if (request != _searchRequest) return CtrlResponse(success: true);
      showedLicenses = response;
      notifyListeners();
      if (showedLicenses.isEmpty){
        return CtrlResponse(success: true, message: "No se encontraron licencias");
      }
      return CtrlResponse(success: true,);
    } on AppException catch(e) {
      if (request != _searchRequest) return CtrlResponse(success: true);
      return CtrlResponse(
        success: false,
        message: e.message
      );
    }

  }

  Future<CtrlResponse> addLicense(AddNewLicenseInput input) async {

    try {
      LicenseEntity response = await licensesModel.addLicense(input);
      allLicenses.add(response);
      showedLicenses = allLicenses;
      notifyListeners();
      return CtrlResponse(success: true,);
    } on AppException catch(e) {
      return CtrlResponse(
          success: false,
          message: e.message
      );
    }

  }

  Future<CtrlResponse> deleteLicense(LicenseEntity licenseEntity) async {

    try {
      await licensesModel.deleteLicense(licenseEntity.id);
      allLicenses.remove(licenseEntity);
      showedLicenses = allLicenses;
      notifyListeners();
      return CtrlResponse(success: true,);
    } on AppException catch(e) {
      return CtrlResponse(
        success: false,
        message: e.message
      );
    }

  }


}
