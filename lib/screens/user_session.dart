class UserSession {
  static bool isLoggedIn = false;

  static String uid = "";
  static String nombre = "";
  static String email = "";
  static String? fotoUrl; // null = no tiene foto

  static void login({
    required String uidValue,
    required String name,
    required String mail,
    String? photo,
  }) {
    uid = uidValue;
    nombre = name;
    email = mail;
    fotoUrl = photo;
    isLoggedIn = true;
  }

  static void updateNombre(String name) {
    nombre = name;
  }

  static void updateFoto(String? url) {
    fotoUrl = url;
  }

  static void logout() {
    isLoggedIn = false;
    uid = "";
    nombre = "";
    email = "";
    fotoUrl = null;
  }
}
