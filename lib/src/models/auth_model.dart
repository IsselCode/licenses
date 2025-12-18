import 'package:firebase_auth/firebase_auth.dart';
import 'package:licenses/core/errors/exceptions.dart';

class AuthModel {

  FirebaseAuth firebaseAuth;

  AuthModel({
    required this.firebaseAuth
  });

  Future<User> signIn(String email, String password) async {

    try {
      UserCredential userCredential = await firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      User user = userCredential.user!;
      return user;
    } on FirebaseAuthException catch(e) {
      String error = "Error con el servidor";
      if (e.code == "invalid-credential") {
        error = "Credenciales incorrectas";
      } else if (e.code == "too-many-requests") {
        error = "Vuelve a intentarlo más tarde";
      }
      throw AppException(error);
    } catch (e) {
      throw AppException("Error no implementado");
    }

  }

}