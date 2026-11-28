// Halaman kamera poster film dengan switch kamera, capture, thumbnail 60x60, dan modal bottom sheet.

import 'dart:convert';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';

class KameraFilmPage extends StatefulWidget {
  final String filmId;

  const KameraFilmPage({super.key, required this.filmId});

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = const [];
  CameraController? _cameraController;
  int _selectedCameraIndex = 0;
  bool _isInitializing = true;
  bool _isSwitching = false;
  String? _errorMessage;
  XFile? _capturedImage;
  Uint8List? _capturedBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _inisialisasiKamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      if (mounted) {
        setState(() {
          _cameraController = null;
        });
      }
    } else if (state == AppLifecycleState.resumed) {
      _inisialisasiKamera(preferredIndex: _selectedCameraIndex);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _inisialisasiKamera({int? preferredIndex}) async {
    if (mounted) {
      setState(() {
        _isInitializing = true;
        _errorMessage = null;
      });
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _cameras = const [];
          _isInitializing = false;
          _errorMessage = 'Tidak ada kamera yang tersedia pada perangkat.';
        });
        return;
      }

      int targetIndex = preferredIndex ?? 0;
      if (preferredIndex == null) {
        final backIndex = cameras.indexWhere(
          (cam) => cam.lensDirection == CameraLensDirection.back,
        );
        targetIndex = backIndex != -1 ? backIndex : 0;
      }
      targetIndex = targetIndex.clamp(0, cameras.length - 1);

      final previousController = _cameraController;
      _cameraController = null;
      await previousController?.dispose();

      final newController = CameraController(
        cameras[targetIndex],
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await newController.initialize();
      if (!mounted) {
        await newController.dispose();
        return;
      }

      setState(() {
        _cameras = cameras;
        _selectedCameraIndex = targetIndex;
        _cameraController = newController;
        _isInitializing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage = 'Gagal menginisialisasi kamera: $e';
      });
    }
  }

  Future<void> _gantiKamera() async {
    if (_cameras.length < 2 || _isSwitching) return;

    setState(() {
      _isSwitching = true;
      _errorMessage = null;
    });

    final nextIndex = (_selectedCameraIndex + 1) % _cameras.length;
    try {
      final previousController = _cameraController;
      _cameraController = null;
      await previousController?.dispose();

      final nextController = CameraController(
        _cameras[nextIndex],
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await nextController.initialize();
      if (!mounted) {
        await nextController.dispose();
        return;
      }

      setState(() {
        _selectedCameraIndex = nextIndex;
        _cameraController = nextController;
        _isSwitching = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSwitching = false;
        _errorMessage = 'Gagal mengganti kamera: $e';
      });
    }
  }

  Future<void> _ambilFoto() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isTakingPicture) return;

    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _capturedImage = file;
        _capturedBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      Get.find<FilmController>().tampilkanErrorValidasi(
        'Gagal mengambil foto: $e',
      );
    }
  }

  void _bukaPreviewBottomSheet() {
    final bytes = _capturedBytes;
    final image = _capturedImage;
    if (bytes == null || image == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Pratinjau Foto Poster',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: Image.memory(
                      bytes,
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
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final posterValue = kIsWeb
                              ? 'data:image/jpeg;base64,${base64Encode(bytes)}'
                              : image.path;

                          Get.find<FilmController>().setPosterPath(
                            widget.filmId,
                            posterValue,
                          );
                          Navigator.of(sheetContext).pop();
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
  Widget build(BuildContext context) {
    final controller = _cameraController;

    return Scaffold(
      appBar: AppBar(title: const Text('Kamera Poster')),
      body: _isInitializing
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _inisialisasiKamera(),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : controller == null || !controller.value.isInitialized
                  ? const Center(child: Text('Kamera belum siap.'))
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        CameraPreview(controller),
                        if (_capturedBytes != null)
                          Positioned(
                            top: 16,
                            right: 16,
                            child: GestureDetector(
                              onTap: _bukaPreviewBottomSheet,
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black38,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.memory(
                                    _capturedBytes!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          left: 24,
                          right: 24,
                          bottom: 28,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              FloatingActionButton(
                                heroTag: 'switchCameraBtn',
                                onPressed: _cameras.length > 1 && !_isSwitching
                                    ? _gantiKamera
                                    : null,
                                child: const Icon(Icons.cameraswitch),
                              ),
                              FloatingActionButton.large(
                                heroTag: 'capturePhotoBtn',
                                onPressed: _ambilFoto,
                                child: const Icon(Icons.camera_alt),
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