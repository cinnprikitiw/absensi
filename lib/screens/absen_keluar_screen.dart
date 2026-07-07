import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../services/camera_service.dart';

class AbsenKeluarScreen extends StatefulWidget {
  const AbsenKeluarScreen({super.key});

  @override
  State<AbsenKeluarScreen> createState() => _AbsenKeluarScreenState();
}

class _AbsenKeluarScreenState extends State<AbsenKeluarScreen> {

  bool loading = false;

  Uint8List? fotoSelfie;

  Future<void> ambilSelfie() async {

    Uint8List? hasil = await CameraService.ambilSelfie(context);

    if (hasil != null) {

      setState(() {

        fotoSelfie = hasil;

      });

    }

  }

  Future<void> absenKeluar() async {

    if (fotoSelfie == null) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text("Silakan ambil selfie terlebih dahulu"),

        ),

      );

      return;

    }

    setState(() {

      loading = true;

    });

    SharedPreferences pref =
        await SharedPreferences.getInstance();

    String id =
        pref.getInt("id").toString();

    // nanti diganti API Absen Keluar
    await Future.delayed(
      const Duration(seconds: 1),
    );

    setState(() {

      loading = false;

    });

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text("Absen Keluar Berhasil"),

      ),

    );

    Navigator.pop(context);

  }

  @override
  Widget build(BuildContext context) {

    const Color navy = Color(0xFF223A5E);
    const Color accent = Color(0xFFB4534A);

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
                        "Absen Keluar",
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
                              onPressed: absenKeluar,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.logout_rounded, size: 20),
                              label: const Text(
                                "ABSEN KELUAR",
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