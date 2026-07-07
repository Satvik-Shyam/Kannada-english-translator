import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/book_model.dart';
import '../providers/navigation_provider.dart';
import '../providers/summary_provider.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Library', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Your saved summaries', style: TextStyle(color: Colors.grey.shade400, fontSize: 16)),
              const SizedBox(height: 24),
              _ScannerCard(),
              const SizedBox(height: 24),
              Expanded(child: _LibraryEmptyState()),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScannerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF6C63FF).withValues(alpha: 0.2), const Color(0xFF1E1E2C)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
      ),
      child: MaterialButton(
        onPressed: () => _openScanner(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.camera_alt, color: Color(0xFF6C63FF)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Scan Book Title', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text('Point camera at book cover', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade500),
          ],
        ),
      ),
    );
  }

  void _openScanner(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const _ScannerScreen()));
  }
}

class _LibraryEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book, size: 64, color: Colors.grey.shade700),
          const SizedBox(height: 16),
          Text('No books yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 18)),
          const SizedBox(height: 8),
          Text('Scan a book cover to get started', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        ],
      ),
    );
  }
}

class _ScannerScreen extends ConsumerStatefulWidget {
  const _ScannerScreen();

  @override
  ConsumerState<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<_ScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  final TextRecognizer _recognizer = TextRecognizer();
  String _detectedText = '';
  bool _isProcessing = false;
  bool _camReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _recognizer.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      _controller?.resumePreview();
    }
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return;

    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      setState(() => _camReady = false);
      return;
    }

    final ctrl = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    await ctrl.initialize();
    if (!mounted) return;
    setState(() {
      _controller = ctrl;
      _camReady = true;
    });
    ctrl.startImageStream(_processImage);
  }

  void _processImage(CameraImage image) {
    if (_isProcessing || !_camReady) return;
    _isProcessing = true;

    _detectText(image).then((text) {
      if (text.isNotEmpty && text != _detectedText && mounted) {
        setState(() => _detectedText = text);
      }
      _isProcessing = false;
    }).catchError((_) {
      _isProcessing = false;
    });
  }

  Future<String> _detectText(CameraImage image) async {
    try {
      final inputImage = _buildInputImage(image);
      if (inputImage == null) return '';
      final result = await _recognizer.processImage(inputImage);
      return result.text.trim();
    } catch (_) {
      return '';
    }
  }

  InputImage? _buildInputImage(CameraImage image) {
    final sensor = _controller?.description.sensorOrientation ?? 0;
    return InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.values[sensor ~/ 90],
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Book Cover'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                if (_controller != null && _controller!.value.isInitialized)
                  CameraPreview(_controller!)
                else
                  Container(
                    margin: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color(0xFF1E1E2C),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera, size: 64, color: Colors.grey.shade600),
                          const SizedBox(height: 16),
                          Text('Camera not available', style: TextStyle(color: Colors.grey.shade400)),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() => _detectedText = 'Atomic Habits');
                            },
                            child: const Text('Simulate Scan'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_camReady)
                  Container(
                    margin: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24, width: 2),
                    ),
                  ),
                Positioned(
                  top: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Align text with the frame',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_detectedText.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E2C),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade400, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _detectedText,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final book = BookModel(title: _detectedText);
                        Navigator.pop(context);
                        ref.read(summaryProvider.notifier).setBook(book);
                        ref.read(currentTabProvider.notifier).state = 2;
                      },
                      child: const Text('Open in Reader'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
