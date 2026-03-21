class Session {

  static bool isLoggedIn = false;
  static bool isAdmin = false;
  static bool profileDone = false;

  static String phone = "";
  static String role = "";
  static String name = "";

  static String userId = "";
  static String email = "";

  static void clear() {

    isLoggedIn = false;
    isAdmin = false;
    profileDone = false;

    phone = "";
    role = "";
    name = "";

    userId = "";
    email = "";
  }

}