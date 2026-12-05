import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/plastic_types.dart';
import '../pages/camera_capture_page.dart';
import '../pages/home_page.dart';
import '../pages/learn_page.dart';
import '../pages/result_page.dart';
import '../pages/scan_page.dart';
import '../theme/app_theme.dart';
import '../widgets/app_navigation.dart';

class PlasticScanApp extends StatelessWidget {
  const PlasticScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plastik Scan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ImagePicker _imagePicker = ImagePicker();
  int _selectedIndex = 0;
  Uint8List? _imageBytes;
  bool _hasResult = false;
  bool _isClassifying = false;

  Future<void> _pickImage(ImageSource source) async {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      _showMessage('Pilih gambar melalui browser atau perangkat seluler ya.');
      return;
    }

    try {
      final image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1800,
        imageQuality: 88,
      );
      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _hasResult = false;
        _selectedIndex = 1;
      });
    } on PlatformException {
      if (mounted) {
        _showMessage('Gambar tidak dapat dibuka. Coba pilih gambar lain ya.');
      }
    }
  }

  Future<void> _openCamera() async {
    if (!kIsWeb) {
      await _pickImage(ImageSource.camera);
      return;
    }

    final imageBytes = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute<Uint8List>(builder: (_) => const CameraCapturePage()),
    );
    if (imageBytes == null || !mounted) return;

    setState(() {
      _imageBytes = imageBytes;
      _hasResult = false;
      _selectedIndex = 1;
    });
  }

  Future<void> _classify() async {
    if (_imageBytes == null) {
      _showMessage('Pilih foto terlebih dahulu ya.');
      return;
    }

    setState(() => _isClassifying = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    setState(() {
      _isClassifying = false;
      _hasResult = true;
      _selectedIndex = 2;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _pageForIndex(int index) {
    switch (index) {
      case 1:
        return ScanPage(
          imageBytes: _imageBytes,
          isClassifying: _isClassifying,
          onOpenCamera: _openCamera,
          onPickGallery: () => _pickImage(ImageSource.gallery),
          onClassify: _classify,
          onClearImage: () => setState(() {
            _imageBytes = null;
            _hasResult = false;
          }),
        );
      case 2:
        return ResultPage(
          hasResult: _hasResult,
          imageBytes: _imageBytes,
          plasticType: PlasticTypes.pet,
          onScanAgain: () => setState(() => _selectedIndex = 1),
        );
      case 3:
        return const LearnPage();
      default:
        return HomePage(
          onStartScan: () => setState(() => _selectedIndex = 1),
          onPickImage: _pickImage,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final page = _pageForIndex(_selectedIndex);
        final pageView = AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: KeyedSubtree(key: ValueKey<int>(_selectedIndex), child: page),
        );

        if (width > 1024) {
          final desktopTitle = switch (_selectedIndex) {
            1 => 'Scan sampahmu',
            2 => 'Hasil Scan',
            3 => 'Learn',
            _ => null,
          };
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  DesktopHeader(
                    title: desktopTitle,
                    selectedIndex: _selectedIndex,
                    onSelected: (index) =>
                        setState(() => _selectedIndex = index),
                  ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1360),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(48, 16, 48, 20),
                          child: pageView,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (width > 600) {
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  TabletNavigation(
                    selectedIndex: _selectedIndex,
                    onSelected: (index) =>
                        setState(() => _selectedIndex = index),
                  ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 24,
                          ),
                          child: pageView,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: pageView,
            ),
          ),
          bottomNavigationBar: MobileNavigation(
            selectedIndex: _selectedIndex,
            onSelected: (index) => setState(() => _selectedIndex = index),
          ),
        );
      },
    );
  }
}
