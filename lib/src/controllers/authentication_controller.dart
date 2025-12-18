import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:licenses/src/clean_features/entities/ctrl_response.dart';
import 'package:licenses/core/errors/exceptions.dart';
import 'package:licenses/src/models/auth_model.dart';

class AuthenticationController extends ChangeNotifier {

  AuthModel authModel;

  AuthenticationController({
    required this.authModel
  });

  User? user;

  Future<CtrlResponse> signIn(String email, String password) async {
    try {
      User userResponse = await authModel.signIn(email, password);
      user = userResponse;
      return CtrlResponse(success: true,);
    } on AppException catch(e) {
      return CtrlResponse(
        success: false,
        message: e.message
      );
    }

  }

}