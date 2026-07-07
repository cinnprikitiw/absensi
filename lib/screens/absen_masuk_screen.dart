import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../services/camera_service.dart';
import '../services/location_service.dart';

class AbsenMasukScreen extends StatefulWidget {
  const AbsenMasukScreen({super.key});

  @override
  State<AbsenMasukScreen> createState() => _AbsenMasukScreenState();
}

class _AbsenMasukScreenState extends State<AbsenMasukScreen> {

  bool loading = false;

  Uint8List? fotoSelfie;

  Position? posisi;

  Future<void> ambilSelfie() async {

    Uint8List? hasil = await CameraService.ambilSelfie(context);

    if (hasil != null) {

      await ambilLokasi();

      setState(() {

        fotoSelfie = hasil;

      });

    }

  }

  Future<void> ambilLokasi() async {

    try {

      Position p =
          await LocationService.getCurrentLocation();

      setState(() {

        posisi = p;

      });

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(e.toString()),

        ),

      );

    }

  }

  Future<void> absenMasuk() async {

    if (fotoSelfie == null) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text("Silakan ambil selfie terlebih dahulu."),

        ),

      );

      return;

    }

    if (posisi == null) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text("Lokasi belum didapatkan."),

        ),

      );

      return;

    }

    setState(() {

      loading = true;

    });

    SharedPreferences pref =
        await SharedPreferences.getInstance();

    String id = pref.getInt("id").toString();
    String email = pref.getString("email") ?? "";

    var upload = await ApiService.uploadFoto(fotoSelfie!, email);

    if (upload["success"] == false) {

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(
          content: Text(upload["message"]),
        ),

      );

      return;

    }

    String namaFoto = upload["foto"];

    var data = await ApiService.absenMasuk(

      id,

      posisi!.latitude.toString(),

      posisi!.longitude.toString(),

      namaFoto,

    );

    setState(() {

      loading = false;

    });

    if (data["success"] == true) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content:
          Text("Absen Masuk Berhasil"),

        ),

      );

      Navigator.pop(context);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content:
          Text(data["message"]),

        ),

      );

    }

  }

  @override
  Widget build(BuildContext context) {

    const Color navy = Color(0xFF223A5E);
    const Color accent = Color(0xFF2E7D5B);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              size: 20, color: navy),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        "Absen Masuk",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: navy,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  if (loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 32, horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          fotoSelfie == null
                              ? CircleAvatar(
                                  radius: 60,
                                  backgroundColor: accent.withOpacity(0.1),
                                  child: Icon(
                                    Icons.person,
                                    size: 60,
                                    color: accent,
                                  ),
                                )
                              : CircleAvatar(
                                  radius: 60,
                                  backgroundImage: MemoryImage(fotoSelfie!),
                                ),

                          const SizedBox(height: 20),

                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 16),
                            decoration: BoxDecoration(
                              color: posisi == null
                                  ? Colors.grey.shade100
                                  : accent.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: posisi == null
                                      ? Colors.grey.shade500
                                      : accent,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  posisi == null
                                      ? "Lokasi belum diambil"
                                      : "${posisi!.latitude.toStringAsFixed(5)}, ${posisi!.longitude.toStringAsFixed(5)}",
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: posisi == null
                                        ? Colors.grey.shade600
                                        : const Color(0xFF2E3239),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 28),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: ambilSelfie,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                side: BorderSide(color: navy.withOpacity(0.3)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.camera_alt_outlined,
                                  color: navy, size: 20),
                              label: const Text(
                                "Ambil Selfie",
                                style: TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: absenMasuk,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.login_rounded, size: 20),
                              label: const Text(
                                "ABSEN MASUK",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}