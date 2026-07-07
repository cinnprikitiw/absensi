import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
  CameraController? _controller;
  Future<void>? _initFuture;
  String? _errorMessage;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorMessage = "Kamera tidak ditemukan.";
        });
        return;
      }

      CameraDescription selected = cameras.first;
      for (var cam in cameras) {
        if (cam.lensDirection == CameraLensDirection.front) {
          selected = cam;
          break;
        }
      }

      final controller = CameraController(
        selected,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      final future = controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _initFuture = future;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = "Kamera sedang dipakai atau tidak bisa diakses.\n($e)";
      });
    }
  }

  Future<void> _closeCamera([Uint8List? result]) async {
    if (_closing) return;
    _closing = true;

    try {
      await _controller?.dispose();
    } catch (_) {}

    _controller = null;

    if (!mounted) return;
    Navigator.pop(context, result);
  }

  Future<void> _ambilFoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final XFile file = await _controller!.takePicture();
      final bytes = await file.readAsBytes();
      await _closeCamera(bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal mengambil foto: $e")),
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _closeCamera();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.videocam_off,
                            color: Colors.white54, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () => _closeCamera(),
                          child: const Text("Kembali",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : (_controller == null || _initFuture == null)
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : FutureBuilder(
                      future: _initFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(
                            child: CircularProgressIndicator(
                                color: Colors.white),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.videocam_off,
                                      color: Colors.white54, size: 48),
                                  const SizedBox(height: 16),
                                  const Text(
                                    "Gagal memuat kamera.",
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 24),
                                  TextButton(
                                    onPressed: () => _closeCamera(),
                                    child: const Text("Kembali",
                                        style:
                                            TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return Stack(
                          children: [
                            Positioned.fill(
                              child: CameraPreview(_controller!),
                            ),
                            Positioned(
                              top: 16,
                              left: 16,
                              child: InkWell(
                                onTap: () => _closeCamera(),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: Colors.black45,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 36,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: InkWell(
                                  onTap: _ambilFoto,
                                  child: Container(
                                    width: 74,
                                    height: 74,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      border: Border.all(
                                          color: Colors.white54, width: 4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
        ),
      ),
    );
  }
}