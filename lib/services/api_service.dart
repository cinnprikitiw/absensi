import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../utils/constant.dart';

class ApiService {

  static Future uploadFoto(Uint8List fileBytes, String email) async {

    var uri = Uri.parse(
        "${Constant.baseUrl}upload_foto.php");

    var request =
        http.MultipartRequest(
            "POST",
            uri);

    request.fields["email"] = email;

    request.files.add(

      http.MultipartFile.fromBytes(
        "foto",
        fileBytes,
        filename: "selfie.jpg",
      ),

    );

    var response =
        await request.send();

    var hasil =
        await response.stream.bytesToString();

    return jsonDecode(hasil);

  }

  static Future login(String email, String password) async {
  try {
    var url = Uri.parse("${Constant.baseUrl}login.php");

    print("URL : $url");
    print("EMAIL : $email");
    print("PASSWORD : $password");

    var response = await http.post(
      url,
      body: {
        "email": email,
        "password": password,
      },
    );

    print("STATUS : ${response.statusCode}");
    print("BODY : ${response.body}");

    return jsonDecode(response.body);
  } catch (e) {
    print("ERROR : $e");

    return {
      "success": false,
      "message": e.toString(),
    };
  }
  }

  static Future absenMasuk(
    String idKaryawan,
    String lat,
    String lng,
    String namaFoto,
  ) async {
    try {
      var url = Uri.parse("${Constant.baseUrl}absen_masuk.php");

      var response = await http.post(
        url,
        body: {
          "id_karyawan": idKaryawan,
          "lat": lat,
          "lng": lng,
          "foto": namaFoto,
        },
      );

      print("STATUS : ${response.statusCode}");
      print("BODY : ${response.body}");

      return jsonDecode(response.body);
    } catch (e) {
      print("ERROR : $e");

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }
}