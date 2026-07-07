import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Future saveLogin(
      int id,
      String nama,
      String email,
      ) async {

    SharedPreferences pref =
        await SharedPreferences.getInstance();

    await pref.setInt("id", id);
    await pref.setString("nama", nama);
    await pref.setString("email", email);
  }

  static Future logout() async {
    SharedPreferences pref =
        await SharedPreferences.getInstance();

    await pref.clear();
  }
}