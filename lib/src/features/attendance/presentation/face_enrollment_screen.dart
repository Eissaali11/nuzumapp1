import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../attendance/presentation/face_scan_screen.dart';

/// شاشة تسجيل بصمة الوجه
/// Face Enrollment Screen — يُسجَّل embedding مرة واحدة فقط لكل موظف
/// الصورة تُرسل للخادم الذي يستخرج الـ embedding ثم يحذفها
class FaceEnrollmentScreen extends StatefulWidget {
  const FaceEnrollmentScreen({super.key});

  @override
  State<FaceEnrollmentScreen> createState() => _FaceEnrollmentScreenState();
}

enum _EnrollStep { intro, scanning, preview, uploading, done, error }

class _FaceEnrollmentScreenState extends State<FaceEnrollmentScreen> {
  _EnrollStep _step = _EnrollStep.intro;
  String? _capturedImagePath;
  double? _capturedConfidence;
  double? _capturedLiveness;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _cleanupCapturedImage();
    super.dispose();
  }

  Future<void> _cleanupCapturedImage() async {
    final path = _capturedImagePath;
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  Future<void> _startScan() async {
    setState(() {
      _step = _EnrollStep.scanning;
      _errorMessage = null;
    });

    final result = await Navigator.push<FaceScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const FaceScanScreen()),
    );
    if (!mounted) return;

    if (result == null) {
      setState(() => _step = _EnrollStep.intro);
      return;
    }

    await _cleanupCapturedImage();

    setState(() {
      _capturedImagePath = result.imagePath;
      _capturedConfidence = result.confidence;
      _capturedLiveness = result.livenessScore;
      _step = _EnrollStep.preview;
    });
  }

  Future<void> _uploadEnrollment({bool force = false}) async {
    final path = _capturedImagePath;
    if (path == null) return;

    final file = File(path);
    if (!await file.exists()) {
      if (!mounted) return;
      setState(() {
        _step = _EnrollStep.error;
        _errorMessage = 'تعذر العثور على الصورة الملتقطة. حاول إعادة الالتقاط.';
      });
      return;
    }

    setState(() => _step = _EnrollStep.uploading);

    try {
      if (!mounted) return;
      final state = context.read<AppState>();
      final result = await state.enrollFace(faceImagePath: path, force: force);

      if (!mounted) return;
      if (result.success) {
        await _cleanupCapturedImage();
        setState(() {
          _capturedImagePath = null;
          _step = _EnrollStep.done;
          _successMessage = result.message;
        });
      } else {
        setState(() {
          _step = _EnrollStep.error;
          _errorMessage = result.message.isNotEmpty
              ? result.message
              : 'فشل تسجيل البصمة. حاول مرة أخرى.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _EnrollStep.error;
        _errorMessage = e.toString();
      });
    }
  }

  void _retry() {
    _cleanupCapturedImage();
    setState(() {
      _step = _EnrollStep.intro;
      _capturedImagePath = null;
      _capturedConfidence = null;
      _capturedLiveness = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        title: const Text('تسجيل بصمة الوجه'),
        centerTitle: true,
        backgroundColor: const Color(0xFF005245),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _buildBody(scheme),
        ),
      ),
    );
  }

  Widget _buildBody(ColorScheme scheme) {
    return switch (_step) {
      _EnrollStep.intro => _buildIntro(scheme),
      _EnrollStep.scanning => const Center(child: CircularProgressIndicator()),
      _EnrollStep.preview => _buildPreview(scheme),
      _EnrollStep.uploading => _buildUploading(),
      _EnrollStep.done => _buildDone(scheme),
      _EnrollStep.error => _buildError(scheme),
    };
  }

  // ── Intro ──────────────────────────────────────────────────────────────────

  Widget _buildIntro(ColorScheme scheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFF005245).withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.face_retouching_natural,
            size: 64,
            color: Color(0xFF005245),
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'تسجيل بصمة الوجه',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xFF005245),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        const Text(
          'تُسجَّل بصمتك مرة واحدة فقط.\n'
          'عند تسجيل الحضور يومياً، تُفتح الكاميرا وتتم '
          'المطابقة تلقائياً بدون حفظ أي صورة.',
          style: TextStyle(fontSize: 14, color: Color(0xFF4A6A62), height: 1.6),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF835500).withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.shield_outlined, color: Color(0xFF835500), size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'لا تُخزَّن صور الوجه — يُحفظ فقط توقيع رياضي مشفر',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF835500),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _startScan,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('ابدأ الآن'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF005245),
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Preview ────────────────────────────────────────────────────────────────

  Widget _buildPreview(ColorScheme scheme) {
    final confPct = ((_capturedConfidence ?? 0) * 100).toStringAsFixed(0);
    final livPct = ((_capturedLiveness ?? 0) * 100).toStringAsFixed(0);
    final good =
        (_capturedConfidence ?? 0) >= 0.50 && (_capturedLiveness ?? 0) >= 0.40;

    return Column(
      children: [
        const SizedBox(height: 12),
        const Text(
          'مراجعة الصورة',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFF005245),
          ),
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(
            File(_capturedImagePath!),
            width: 200,
            height: 200,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ScoreBadge(
              label: 'الثقة',
              value: '$confPct%',
              good: (_capturedConfidence ?? 0) >= 0.50,
            ),
            const SizedBox(width: 12),
            _ScoreBadge(
              label: 'الحيوية',
              value: '$livPct%',
              good: (_capturedLiveness ?? 0) >= 0.40,
            ),
          ],
        ),
        if (!good) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: const Text(
              'جودة الصورة منخفضة. يُنصح بإعادة الالتقاط في إضاءة أفضل.',
              style: TextStyle(fontSize: 12, color: Colors.deepOrange),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _uploadEnrollment(),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('تأكيد التسجيل'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF005245),
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _startScan,
            icon: const Icon(Icons.replay),
            label: const Text('إعادة الالتقاط'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF005245),
              side: const BorderSide(color: Color(0xFF005245)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  // ── Uploading ──────────────────────────────────────────────────────────────

  Widget _buildUploading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF005245), strokeWidth: 3),
          SizedBox(height: 20),
          Text(
            'جارٍ استخراج البصمة وحفظها...\nالصورة لن تُخزَّن',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF4A6A62),
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── Done ───────────────────────────────────────────────────────────────────

  Widget _buildDone(ColorScheme scheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: const BoxDecoration(
            color: Color(0xFF005245),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 56, color: Colors.white),
        ),
        const SizedBox(height: 24),
        Text(
          _successMessage ?? 'تم تسجيل البصمة بنجاح!',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFF005245),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'يمكنك الآن تسجيل حضورك يومياً\nبمجرد فتح الكاميرا ومطابقة وجهك.',
          style: TextStyle(fontSize: 14, color: Color(0xFF4A6A62), height: 1.6),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF005245),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'العودة للرئيسية',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _uploadEnrollment(force: true),
          icon: const Icon(Icons.update, size: 18),
          label: const Text('تحديث البصمة'),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF835500)),
        ),
      ],
    );
  }

  // ── Error ──────────────────────────────────────────────────────────────────

  Widget _buildError(ColorScheme scheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 72, color: Colors.redAccent),
        const SizedBox(height: 20),
        const Text(
          'فشل التسجيل',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Colors.redAccent,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _errorMessage ?? 'حدث خطأ غير متوقع',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF4A6A62),
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _retry,
            icon: const Icon(Icons.replay),
            label: const Text('حاول مرة أخرى'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF005245),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Helper Widget ──────────────────────────────────────────────────────────────

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({
    required this.label,
    required this.value,
    required this.good,
  });
  final String label;
  final String value;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final bg = good
        ? const Color(0xFF005245).withValues(alpha: 0.1)
        : Colors.orange.shade50;
    final fg = good ? const Color(0xFF005245) : Colors.deepOrange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              color: fg,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
