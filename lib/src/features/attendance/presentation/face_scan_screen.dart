import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/localization/app_localizations.dart';

/// Result returned from the face scan screen.
class FaceScanResult {
  const FaceScanResult({
    required this.imagePath,
    this.confidence,
    this.livenessScore,
  });
  final String imagePath;
  final double? confidence;
  final double? livenessScore;
}

/// Full-screen camera view with real-time ML Kit face detection.
///
/// Validates face landmarks, computes confidence & liveness scores,
/// then auto-captures or allows manual capture.
/// Returns a [FaceScanResult] on success, or `null` if the user cancels.
class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

enum _FaceStatus {
  noFace,
  tooFar,
  tooClose,
  notCentered,
  eyesClosed,
  headTilted,
  ready,
  capturing,
  captured,
}

class _FaceMetrics {
  const _FaceMetrics({
    required this.status,
    required this.confidence,
    required this.liveness,
  });

  final _FaceStatus status;
  final double confidence;
  final double liveness;
}

class _ProcessedCapture {
  const _ProcessedCapture({required this.imagePath, required this.metrics});

  final String imagePath;
  final _FaceMetrics metrics;
}

class _FaceScanScreenState extends State<FaceScanScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  CameraDescription? _selectedCamera;
  bool _initializing = true;
  bool _capturing = false;
  String? _error;

  // ML Kit face detector
  late final FaceDetector _faceDetector;
  bool _isDetecting = false;
  _FaceStatus _faceStatus = _FaceStatus.noFace;
  double _confidence = 0.0;
  double _liveness = 0.0;

  // Auto-capture: require N consecutive good frames
  int _goodFrames = 0;
  static const int _requiredGoodFrames = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableLandmarks: true,
        enableClassification: true,
        enableContours: true,
        performanceMode: FaceDetectorMode.accurate,
        minFaceSize: 0.25,
      ),
    );
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    setState(() {
      _initializing = true;
      _error = null;
    });

    try {
      final cameras = await availableCameras();
      if (!mounted) return;

      final frontCameras = cameras.where(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      _selectedCamera = frontCameras.isNotEmpty
          ? frontCameras.first
          : cameras.first;

      final controller = CameraController(
        _selectedCamera!,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isIOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.yuv420,
      );

      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }

      _controller = controller;
      setState(() => _initializing = false);

      // Start image stream for face detection
      _startImageStream();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _error = e.toString();
      });
    }
  }

  void _startImageStream() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    controller.startImageStream((CameraImage image) async {
      if (_isDetecting || _capturing) return;
      _isDetecting = true;
      try {
        await _processImage(image);
      } finally {
        _isDetecting = false;
      }
    });
  }

  Uint8List _toByteArray(CameraImage image) {
    final builder = BytesBuilder(copy: false);
    for (final plane in image.planes) {
      builder.add(plane.bytes);
    }
    return builder.toBytes();
  }

  _FaceMetrics _evaluateFace(
    Face face,
    Size imageSize, {
    bool enforceFramingChecks = true,
  }) {
    final imgW = imageSize.width;
    final imgH = imageSize.height;
    final faceW = face.boundingBox.width;
    final faceH = face.boundingBox.height;
    final faceCenterX = face.boundingBox.center.dx;
    final faceCenterY = face.boundingBox.center.dy;

    final faceRatio = (faceW * faceH) / (imgW * imgH);
    if (faceRatio < 0.04) {
      return const _FaceMetrics(
        status: _FaceStatus.tooFar,
        confidence: 0,
        liveness: 0,
      );
    }
    if (faceRatio > 0.75) {
      return const _FaceMetrics(
        status: _FaceStatus.tooClose,
        confidence: 0,
        liveness: 0,
      );
    }

    final centerOffsetX = (faceCenterX - imgW / 2).abs() / imgW;
    final centerOffsetY = (faceCenterY - imgH / 2).abs() / imgH;
    if (enforceFramingChecks &&
        (centerOffsetX > 0.25 || centerOffsetY > 0.25)) {
      return const _FaceMetrics(
        status: _FaceStatus.notCentered,
        confidence: 0,
        liveness: 0,
      );
    }

    final headY = face.headEulerAngleY ?? 0.0;
    final headZ = face.headEulerAngleZ ?? 0.0;
    if (enforceFramingChecks && (headY.abs() > 25 || headZ.abs() > 20)) {
      return const _FaceMetrics(
        status: _FaceStatus.headTilted,
        confidence: 0,
        liveness: 0,
      );
    }

    final leftEyeOpen = face.leftEyeOpenProbability ?? 0.5;
    final rightEyeOpen = face.rightEyeOpenProbability ?? 0.5;
    if (enforceFramingChecks && (leftEyeOpen < 0.3 || rightEyeOpen < 0.3)) {
      return const _FaceMetrics(
        status: _FaceStatus.eyesClosed,
        confidence: 0,
        liveness: 0,
      );
    }

    double landmarkScore = 0.0;
    int landmarkCount = 0;
    for (final type in [
      FaceLandmarkType.leftEye,
      FaceLandmarkType.rightEye,
      FaceLandmarkType.noseBase,
      FaceLandmarkType.leftMouth,
      FaceLandmarkType.rightMouth,
      FaceLandmarkType.bottomMouth,
      FaceLandmarkType.leftEar,
      FaceLandmarkType.rightEar,
      FaceLandmarkType.leftCheek,
      FaceLandmarkType.rightCheek,
    ]) {
      if (face.landmarks[type] != null) {
        landmarkScore += 1.0;
      }
      landmarkCount++;
    }

    final detectedLandmarkRatio = landmarkScore / landmarkCount;
    final sizeScore = 1.0 - ((faceRatio - 0.2).abs() / 0.5).clamp(0.0, 0.5);
    final centerScore = 1.0 - (centerOffsetX + centerOffsetY);
    final poseScore = 1.0 - ((headY.abs() / 45.0) + (headZ.abs() / 30.0)) / 2.0;
    final confidence =
        (detectedLandmarkRatio * 0.35 +
                sizeScore * 0.20 +
                centerScore * 0.20 +
                poseScore * 0.25)
            .clamp(0.0, 1.0);

    final eyeOpenScore = ((leftEyeOpen + rightEyeOpen) / 2.0).clamp(0.0, 1.0);
    final liveness =
        (eyeOpenScore * 0.40 + poseScore * 0.30 + detectedLandmarkRatio * 0.30)
            .clamp(0.0, 1.0);

    return _FaceMetrics(
      status: _FaceStatus.ready,
      confidence: confidence,
      liveness: liveness,
    );
  }

  Future<_ProcessedCapture?> _analyzeCapturedPhoto(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final faces = await _faceDetector.processImage(inputImage);
    if (faces.isEmpty) {
      return null;
    }

    final bytes = await File(imagePath).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final decoded = frame.image;
    final imageSize = Size(decoded.width.toDouble(), decoded.height.toDouble());
    final face = faces.reduce(
      (a, b) =>
          a.boundingBox.width * a.boundingBox.height >
              b.boundingBox.width * b.boundingBox.height
          ? a
          : b,
    );
    final croppedPath = await _cropFaceForEnrollment(
      imagePath: imagePath,
      decodedImage: decoded,
      face: face,
    );

    return _ProcessedCapture(
      imagePath: croppedPath ?? imagePath,
      metrics: _evaluateFace(face, imageSize, enforceFramingChecks: false),
    );
  }

  Future<String?> _cropFaceForEnrollment({
    required String imagePath,
    required ui.Image decodedImage,
    required Face face,
  }) async {
    try {
      final box = face.boundingBox;
      final imageWidth = decodedImage.width.toDouble();
      final imageHeight = decodedImage.height.toDouble();
      final cropSide = (box.width > box.height ? box.width : box.height) * 1.9;
      final centerX = box.center.dx;
      final centerY = box.center.dy;

      final left = (centerX - cropSide / 2).clamp(0.0, imageWidth);
      final top = (centerY - cropSide / 2).clamp(0.0, imageHeight);
      final right = (centerX + cropSide / 2).clamp(0.0, imageWidth);
      final bottom = (centerY + cropSide / 2).clamp(0.0, imageHeight);
      final width = right - left;
      final height = bottom - top;

      if (width < 32 || height < 32) {
        return null;
      }

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const outputSize = 720.0;
      final srcRect = Rect.fromLTWH(left, top, width, height);
      const dstRect = Rect.fromLTWH(0, 0, outputSize, outputSize);

      canvas.drawImageRect(decodedImage, srcRect, dstRect, Paint());
      final picture = recorder.endRecording();
      final croppedImage = await picture.toImage(
        outputSize.toInt(),
        outputSize.toInt(),
      );
      final pngBytes = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (pngBytes == null) {
        return null;
      }

      final directory = File(imagePath).parent;
      final croppedPath = p.join(
        directory.path,
        'face_crop_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await File(
        croppedPath,
      ).writeAsBytes(pngBytes.buffer.asUint8List(), flush: true);
      return croppedPath;
    } catch (_) {
      return null;
    }
  }

  InputImageRotation _getRotation() {
    final camera = _selectedCamera;
    if (camera == null) return InputImageRotation.rotation0deg;
    final sensorOrientation = camera.sensorOrientation;
    switch (sensorOrientation) {
      case 0:
        return InputImageRotation.rotation0deg;
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  Future<void> _processImage(CameraImage image) async {
    try {
      final plane = image.planes.first;
      final format =
          InputImageFormatValue.fromRawValue(image.format.raw) ??
          (Platform.isIOS
              ? InputImageFormat.bgra8888
              : InputImageFormat.yuv420);
      final inputImage = InputImage.fromBytes(
        bytes: _toByteArray(image),
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: _getRotation(),
          format: format,
          bytesPerRow: plane.bytesPerRow,
        ),
      );

      final faces = await _faceDetector.processImage(inputImage);

      if (!mounted) return;

      if (faces.isEmpty) {
        _goodFrames = 0;
        setState(() {
          _faceStatus = _FaceStatus.noFace;
          _confidence = 0.0;
          _liveness = 0.0;
        });
        return;
      }

      // Use the largest face
      final face = faces.reduce(
        (a, b) =>
            a.boundingBox.width * a.boundingBox.height >
                b.boundingBox.width * b.boundingBox.height
            ? a
            : b,
      );

      final metrics = _evaluateFace(
        face,
        Size(image.width.toDouble(), image.height.toDouble()),
        enforceFramingChecks: true,
      );

      if (metrics.status != _FaceStatus.ready) {
        _goodFrames = 0;
        setState(() {
          _faceStatus = metrics.status;
          _confidence = metrics.confidence;
          _liveness = metrics.liveness;
        });
        return;
      }

      setState(() {
        _faceStatus = metrics.status;
        _confidence = metrics.confidence;
        _liveness = metrics.liveness;
      });

      // Count consecutive good frames for auto-capture
      if (metrics.confidence >= 0.50 && metrics.liveness >= 0.40) {
        _goodFrames++;
        if (_goodFrames >= _requiredGoodFrames && !_capturing) {
          _capturePhoto();
        }
      } else {
        _goodFrames = (_goodFrames - 1).clamp(0, _requiredGoodFrames);
      }
    } catch (e) {
      // ignore individual frame errors
    }
  }

  Future<void> _capturePhoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }

    setState(() {
      _capturing = true;
      _faceStatus = _FaceStatus.capturing;
    });

    try {
      // Stop image stream before capturing
      await controller.stopImageStream();

      final xFile = await controller.takePicture();

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final destPath = p.join(tempDir.path, 'face_$timestamp.jpg');
      final savedFile = await File(xFile.path).copy(destPath);
      final processedCapture = await _analyzeCapturedPhoto(savedFile.path);

      if (processedCapture == null) {
        throw Exception(
          'لم يتم اكتشاف وجه واضح في الصورة الملتقطة. حاول مرة أخرى.',
        );
      }

      if (!mounted) return;

      setState(() => _faceStatus = _FaceStatus.captured);
      await Future.delayed(const Duration(milliseconds: 400));

      if (!mounted) return;
      Navigator.of(context).pop(
        FaceScanResult(
          imagePath: processedCapture.imagePath,
          confidence: processedCapture.metrics.confidence,
          livenessScore: processedCapture.metrics.liveness,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _faceStatus = _FaceStatus.noFace;
      });
      // Restart stream
      _startImageStream();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Color _statusColor() {
    switch (_faceStatus) {
      case _FaceStatus.ready:
        return const Color(0xFF10B981);
      case _FaceStatus.capturing:
      case _FaceStatus.captured:
        return const Color(0xFF005245);
      case _FaceStatus.noFace:
        return const Color(0xFFFEAE2C);
      default:
        return const Color(0xFFEF4444);
    }
  }

  String _statusText(AppLocalizations l10n) {
    switch (_faceStatus) {
      case _FaceStatus.noFace:
        return 'ضع وجهك داخل الإطار';
      case _FaceStatus.tooFar:
        return 'اقترب من الكاميرا';
      case _FaceStatus.tooClose:
        return 'ابتعد قليلاً عن الكاميرا';
      case _FaceStatus.notCentered:
        return 'وسّط وجهك في الإطار';
      case _FaceStatus.eyesClosed:
        return 'افتح عينيك';
      case _FaceStatus.headTilted:
        return 'واجه الكاميرا مباشرة';
      case _FaceStatus.ready:
        return 'تم التعرف على الوجه ✓';
      case _FaceStatus.capturing:
        return l10n.faceScanCapturing;
      case _FaceStatus.captured:
        return 'تم الالتقاط بنجاح ✓';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          l10n.faceScanTitle,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _buildBody(context, l10n),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_initializing) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF005245)),
      );
    }

    if (_error != null || _controller == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                size: 64,
                color: Colors.white38,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.faceScanCameraError,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _initCamera, child: Text(l10n.retry)),
            ],
          ),
        ),
      );
    }

    final controller = _controller!;
    final size = MediaQuery.sizeOf(context);
    final frameSize = size.width * 0.78;
    final ringColor = _statusColor();

    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera preview
        Center(
          child: AspectRatio(
            aspectRatio: 1 / controller.value.aspectRatio,
            child: CameraPreview(controller),
          ),
        ),

        // Dark overlay with circular cutout
        ColorFiltered(
          colorFilter: const ColorFilter.mode(
            Color(0xBB000000),
            BlendMode.srcOut,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              Center(
                child: Container(
                  width: frameSize,
                  height: frameSize,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Animated ring — color changes based on face status
        Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: frameSize + 8,
            height: frameSize + 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ringColor, width: 4),
              boxShadow: [
                BoxShadow(
                  color: ringColor.withValues(alpha: 0.35),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),

        // Corner accents
        Center(
          child: SizedBox(
            width: frameSize + 24,
            height: frameSize + 24,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  right: 0,
                  child: _CornerAccent(rotation: 0, color: ringColor),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: _CornerAccent(rotation: 1, color: ringColor),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: _CornerAccent(rotation: 3, color: ringColor),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: _CornerAccent(rotation: 2, color: ringColor),
                ),
              ],
            ),
          ),
        ),

        // Scanning animation line
        Center(
          child: SizedBox(
            width: frameSize - 20,
            height: frameSize - 20,
            child: ClipOval(child: _ScanningLine(size: frameSize - 20)),
          ),
        ),

        // Instructions text
        Positioned(
          top: MediaQuery.of(context).padding.top + 70,
          left: 32,
          right: 32,
          child: Text(
            l10n.faceScanInstruction,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ),

        // Confidence & liveness bars
        if (_faceStatus == _FaceStatus.ready || _confidence > 0)
          Positioned(
            bottom: 200,
            left: 40,
            right: 40,
            child: Column(
              children: [
                _ScoreBar(
                  label: 'دقة التعرف',
                  value: _confidence,
                  color: _confidence >= 0.65
                      ? const Color(0xFF10B981)
                      : const Color(0xFFF59E0B),
                ),
                const SizedBox(height: 8),
                _ScoreBar(
                  label: 'التحقق الحيوي',
                  value: _liveness,
                  color: _liveness >= 0.55
                      ? const Color(0xFF10B981)
                      : const Color(0xFFF59E0B),
                ),
              ],
            ),
          ),

        // Status indicator
        Positioned(
          bottom: 155,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: ringColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: ringColor.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PingDot(color: ringColor),
                  const SizedBox(width: 10),
                  Text(
                    _statusText(l10n),
                    style: TextStyle(
                      color: ringColor == const Color(0xFFEF4444)
                          ? const Color(0xFFFCA5A5)
                          : Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Capture button & cancel
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Column(
            children: [
              GestureDetector(
                onTap: _capturing ? null : _capturePhoto,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _faceStatus == _FaceStatus.ready
                        ? const Color(0xFF10B981)
                        : const Color(0xFF005245),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: ringColor.withValues(alpha: 0.45),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _capturing
                      ? const Padding(
                          padding: EdgeInsets.all(22),
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _faceStatus == _FaceStatus.ready
                              ? Icons.check
                              : Icons.camera_alt,
                          color: Colors.white,
                          size: 32,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, size: 18),
                label: Text(l10n.faceScanCancel),
                style: TextButton.styleFrom(foregroundColor: Colors.white70),
              ),
            ],
          ),
        ),

        // Auto-capture progress
        if (_faceStatus == _FaceStatus.ready && _goodFrames > 0)
          Positioned(
            bottom: 124,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 76,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _goodFrames / _requiredGoodFrames,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF10B981)),
                    minHeight: 4,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Score bar widget for confidence / liveness display
class _ScoreBar extends StatelessWidget {
  const _ScoreBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).toInt()}%',
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CornerAccent extends StatelessWidget {
  const _CornerAccent({required this.rotation, required this.color});
  final int rotation;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: rotation,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: color, width: 3),
            right: BorderSide(color: color, width: 3),
          ),
          borderRadius: const BorderRadius.only(topRight: Radius.circular(12)),
        ),
      ),
    );
  }
}

class _ScanningLine extends StatefulWidget {
  const _ScanningLine({required this.size});
  final double size;

  @override
  State<_ScanningLine> createState() => _ScanningLineState();
}

class _ScanningLineState extends State<_ScanningLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final y = _ctrl.value * widget.size;
        return Stack(
          children: [
            Positioned(
              top: y,
              left: 0,
              right: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      const Color(0xFFFEAE2C).withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFEAE2C).withValues(alpha: 0.4),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PingDot extends StatefulWidget {
  const _PingDot({required this.color});
  final Color color;

  @override
  State<_PingDot> createState() => _PingDotState();
}

class _PingDotState extends State<_PingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 12,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              return Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(
                    alpha: 0.4 * (1 - _ctrl.value),
                  ),
                ),
              );
            },
          ),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color,
            ),
          ),
        ],
      ),
    );
  }
}
