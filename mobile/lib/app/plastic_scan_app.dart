import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/prediction_result.dart';
import '../pages/camera_capture_page.dart';
import '../pages/home_page.dart';
import '../pages/learn_page.dart';
import '../pages/result_page.dart';
import '../pages/scan_page.dart';
import '../services/prediction_api.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/app_navigation.dart';

class PlasticScanApp extends StatelessWidget {
  const PlasticScanApp({this.api, super.key});

  final PredictionApi? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plastik Scan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AppShell(api: api),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({this.api, super.key});

  final PredictionApi? api;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ImagePicker _imagePicker = ImagePicker();
  late final PredictionApi _api;
  late final bool _ownsApi;
  int _selectedIndex = 0;
  Uint8List? _imageBytes;
  PredictionResult? _prediction;
  bool _isClassifying = false;
  int _classificationRequestId = 0;

  @override
  void initState() {
    super.initState();
    _ownsApi = widget.api == null;
    _api = widget.api ?? PredictionApi();
  }

  @override
  void dispose() {
    if (_ownsApi) _api.close();
    super.dispose();
  }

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
        _prediction = null;
        _isClassifying = false;
        _classificationRequestId++;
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
      _prediction = null;
      _isClassifying = false;
      _classificationRequestId++;
      _selectedIndex = 1;
    });
  }

  Future<void> _classify() async {
    final imageBytes = _imageBytes;
    if (imageBytes == null) {
      _showMessage('Pilih foto terlebih dahulu ya.');
      return;
    }

    final requestId = ++_classificationRequestId;
    setState(() => _isClassifying = true);
    try {
      final prediction = await _api.classify(imageBytes);
      if (!mounted || requestId != _classificationRequestId) return;
      setState(() {
        _isClassifying = false;
        _prediction = prediction;
        _selectedIndex = 2;
      });
    } on PredictionApiException catch (error) {
      if (!mounted || requestId != _classificationRequestId) return;
      setState(() => _isClassifying = false);
      _showMessage(error.message);
    } finally {
      if (mounted && requestId == _classificationRequestId && _isClassifying) {
        setState(() => _isClassifying = false);
      }
    }
  }

  void _clearImage() {
    _classificationRequestId++;
    setState(() {
      _imageBytes = null;
      _prediction = null;
      _isClassifying = false;
    });
  }

  void _startScan() {
    _classificationRequestId++;
    setState(() {
      _prediction = null;
      _isClassifying = false;
      _selectedIndex = 1;
    });
  }

  void _selectPage(int index) {
    if (index == 1 && _selectedIndex != 1) {
      _classificationRequestId++;
      _prediction = null;
      _isClassifying = false;
    }
    setState(() => _selectedIndex = index);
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
          onClearImage: _clearImage,
        );
      case 2:
        return ResultPage(
          prediction: _prediction,
          imageBytes: _imageBytes,
          onScanAgain: _startScan,
        );
      case 3:
        return const LearnPage();
      default:
        return HomePage(onStartScan: _startScan, onPickImage: _pickImage);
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

        if (width > AppBreakpoints.tabletMax) {
          return Scaffold(
            body: SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DoodleBackground(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DesktopSidebar(
                        selectedIndex: _selectedIndex,
                        onSelected: _selectPage,
                      ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1120),
                            child: LayoutBuilder(
                              builder: (context, contentConstraints) {
                                final horizontalPadding =
                                    contentConstraints.maxWidth > 980
                                    ? 40.0
                                    : 28.0;
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontalPadding,
                                    28,
                                    horizontalPadding,
                                    24,
                                  ),
                                  child: pageView,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        if (width > AppBreakpoints.mobileMax) {
          return Scaffold(
            body: SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DoodleBackground(),
                  Column(
                    children: [
                      TabletNavigation(
                        selectedIndex: _selectedIndex,
                        onSelected: _selectPage,
                      ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1000),
                            child: LayoutBuilder(
                              builder: (context, contentConstraints) {
                                final horizontalPadding =
                                    contentConstraints.maxWidth < 720
                                    ? 20.0
                                    : 28.0;
                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: horizontalPadding,
                                    vertical: 16,
                                  ),
                                  child: pageView,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DoodleBackground(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                  child: pageView,
                ),
              ],
            ),
          ),
          bottomNavigationBar: MobileNavigation(
            selectedIndex: _selectedIndex,
            onSelected: _selectPage,
          ),
        );
      },
    );
  }
}
