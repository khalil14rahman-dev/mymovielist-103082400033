// Halaman KameraFilmPage untuk preview kamera depan/belakang, capture foto, preview sheet, dan simpan poster.

import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';

class KameraFilmPage extends StatefulWidget {
  final String filmId;

  const KameraFilmPage({super.key, required this.filmId});

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage> {
  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;
  int _selectedCameraIndex = 0;
  bool _isInitializing = true;
  String? _errorMessage;
  XFile? _capturedImage;

  @override
  void initState() {
    super.initState();
    _initCameras();
  }

  Future<void> _initCameras() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _isInitializing = false;
          _errorMessage = 'Tidak ada kamera yang terdeteksi pada perangkat.';
        });
        return;
      }

      // Prioritaskan kamera belakang sebagai default.
      final backIndex = _cameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIndex != -1 ? backIndex : 0;
      await _startCamera(_selectedCameraIndex);
    } catch (e) {
      setState(() {
        _isInitializing = false;
        _errorMessage = 'Gagal menginisialisasi kamera: $e';
      });
    }
  }

  Future<void> _startCamera(int index) async {
    final previousController = _cameraController;
    _cameraController = null;
    await previousController?.dispose();

    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _selectedCameraIndex = index;
        _isInitializing = false;
        _errorMessage = null;
      });
    } catch (e) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage = 'Gagal membuka kamera: $e';
      });
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _isInitializing) return;
    final nextIndex = (_selectedCameraIndex + 1) % _cameras.length;
    setState(() => _isInitializing = true);
    await _startCamera(nextIndex);
  }

  Future<void> _ambilFoto() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isTakingPicture) return;

    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      setState(() {
        _capturedImage = file;
      });
    } catch (e) {
      if (!mounted) return;
      Get.find<FilmController>().tampilkanErrorValidasi(
        'Gagal mengambil foto: $e',
      );
    }
  }

  void _bukaPreviewSheet() {
    final image = _capturedImage;
    if (image == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(image.path),
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Get.find<FilmController>().setPosterPath(
                            widget.filmId,
                            image.path,
                          );
                          // Tutup bottom sheet lalu kembali ke halaman Detail.
                          Get.back();
                          Get.back();
                        },
                        child: const Text('Gunakan Foto Ini'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraController;

    return Scaffold(
      appBar: AppBar(title: const Text('Kamera Poster')),
      body: Stack(
        children: [
          Positioned.fill(
            child: _isInitializing
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(_errorMessage!, textAlign: TextAlign.center),
                    ),
                  )
                : controller != null && controller.value.isInitialized
                ? CameraPreview(controller)
                : const Center(child: Text('Kamera belum siap.')),
          ),
          if (_capturedImage != null)
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: _bukaPreviewSheet,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 6),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      File(_capturedImage!.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  heroTag: 'switchCameraBtn',
                  onPressed: _cameras.length > 1 ? _switchCamera : null,
                  tooltip: 'Switch Camera',
                  child: const Icon(Icons.cameraswitch),
                ),
                FloatingActionButton.large(
                  heroTag: 'capturePhotoBtn',
                  onPressed: _ambilFoto,
                  tooltip: 'Capture',
                  child: const Icon(Icons.camera),
                ),
                const SizedBox(width: 56),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
