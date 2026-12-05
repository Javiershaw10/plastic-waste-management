import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_components.dart';

class CameraCapturePage extends StatefulWidget {
  const CameraCapturePage({super.key});

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage> {
  CameraController? _controller;
  String? _errorMessage;
  bool _isInitializing = true;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'Kamera tidak ditemukan di perangkat ini.';
            _isInitializing = false;
          });
        }
        return;
      }

      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _isInitializing = false;
      });
    } on CameraException catch (error) {
      await controller?.dispose();
      if (!mounted) return;
      setState(() {
        _errorMessage = _cameraErrorMessage(error);
        _isInitializing = false;
      });
    }
  }

  Future<void> _captureImage() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    setState(() => _isCapturing = true);
    try {
      final image = await controller.takePicture();
      final bytes = await image.readAsBytes();
      if (mounted) {
        Navigator.of(context).pop<Uint8List>(bytes);
      }
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _cameraErrorMessage(error);
        _isCapturing = false;
      });
    }
  }

  String _cameraErrorMessage(CameraException error) {
    if (error.code.contains('AccessDenied')) {
      return 'Izin kamera ditolak. Izinkan kamera di browser lalu coba lagi.';
    }
    return 'Kamera tidak dapat dibuka. ${error.description}';
  }

  @override
  void dispose() {
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Kembali',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ambil Foto',
                        style: displayStyle(size: 26, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: _cameraPreview(controller),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Posisikan satu objek plastik di dalam pratinjau.',
                    textAlign: TextAlign.center,
                    style: bodyStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        label: 'Ambil Foto',
                        icon: Icons.photo_camera_rounded,
                        isLoading: _isCapturing,
                        enabled:
                            controller != null &&
                            controller.value.isInitialized &&
                            !_isCapturing,
                        onPressed: _captureImage,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cameraPreview(CameraController? controller) {
    if (_isInitializing) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.lime),
      );
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: AppColors.cream,
                size: 44,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: bodyStyle(color: AppColors.cream),
              ),
            ],
          ),
        ),
      );
    }
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return Center(child: CameraPreview(controller));
  }
}
