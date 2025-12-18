class FormFieldValidationService {

  String? email(String? value) {
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (value == null || value.isEmpty) {
      return 'Campo requerido';
    } else if (!emailRegExp.hasMatch(value)) {
      return 'Correo inválido';
    }
    return null;
  }

  String? emailOrIdValidator(String? value) {
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    final numericRegExp = RegExp(r'^\d+$');

    if (value == null || value.isEmpty) {
      return 'Campo requerido';
    }

    if (!emailRegExp.hasMatch(value) && !numericRegExp.hasMatch(value)) {
      return 'Ingrese un correo válido o un ID numérico';
    }

    return null;
  }

  String? password(String? value) {
    final strongPasswordRegExp = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[A-Za-z\d]{8,}$',);
    if (value == null || value.isEmpty) {
      return 'Campo requerido';
    } else if (!strongPasswordRegExp.hasMatch(value)) {
      return 'Debe tener al menos 6 caracteres. \n* Una mayúscula \n* Una minúscula \n* Un número \n* No se permiten símbolos.';
    }
    return null;
  }

}