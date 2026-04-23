import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/network/network_exceptions.dart';
import '../../../state/app_state.dart';
import '../../vehicles/models/vehicles_overview.dart';

class AccidentReportScreen extends StatefulWidget {
  const AccidentReportScreen({super.key, required this.vehicle});

  final AssignedVehicle vehicle;

  @override
  State<AccidentReportScreen> createState() => _AccidentReportScreenState();
}

class _AccidentReportScreenState extends State<AccidentReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _driverNameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  String _severity = 'simple';
  bool _submitting = false;
  final List<XFile> _accidentImages = [];
  final _picker = ImagePicker();

  final _severityOptions = [
    {'value': 'simple', 'label': 'بسيط', 'color': const Color(0xFF3B82F6)},
    {'value': 'moderate', 'label': 'متوسط', 'color': const Color(0xFFF59E0B)},
    {'value': 'critical', 'label': 'حاد', 'color': const Color(0xFFDC2626)},
  ];

  @override
  void dispose() {
    _driverNameCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final images = await _picker.pickMultiImage(
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
    );

    if (images.isNotEmpty) {
      setState(() {
        _accidentImages.addAll(images);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _accidentImages.removeAt(index);
    });
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      final appState = context.read<AppState>();
      final messenger = ScaffoldMessenger.of(context);

      await appState.submitQuickAccidentReport(
        vehicleId: widget.vehicle.id,
        driverName: _driverNameCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        severity: _severity,
        location: _locationCtrl.text.trim().isEmpty
            ? null
            : _locationCtrl.text.trim(),
      );

      // حفظ الصور بعد إرسال البلاغ (في النسخة المتقدمة)
      if (_accidentImages.isNotEmpty) {
        // يمكن إضافة رفع الصور المنفصل هنا
      }

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('تم إرسال بلاغ الحادث بنجاح ✅'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: ${e.message}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ غير متوقع: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1F4F2),
        foregroundColor: const Color(0xFF005245),
        elevation: 0,
        title: const Text(
          'بلاغ حادث',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vehicle Info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'بيانات المركبة',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: const Color(0xFF005245),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.vehicle.displayName,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            widget.vehicle.plateDisplay,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: const Color(0xFF005245),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Driver Name
                Text(
                  'اسم السائق',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF005245),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _driverNameCtrl,
                  textAlign: TextAlign.right,
                  enabled: !_submitting,
                  decoration: InputDecoration(
                    hintText: 'أدخل اسم السائق...',
                    hintTextDirection: TextDirection.rtl,
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF005245),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'الرجاء إدخال اسم السائق';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Severity
                Text(
                  'درجة الخطورة',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF005245),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _severityOptions.map((option) {
                    final isSelected = _severity == option['value'];
                    return ChoiceChip(
                      selected: isSelected,
                      onSelected: _submitting
                          ? null
                          : (selected) => setState(
                              () => _severity = option['value'] as String,
                            ),
                      label: Text(option['label'] as String),
                      backgroundColor: Colors.white,
                      selectedColor: (option['color'] as Color).withValues(
                        alpha: 0.2,
                      ),
                      labelStyle: TextStyle(
                        color: (option['color'] as Color),
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? (option['color'] as Color)
                            : const Color(0xFFE5E7EB),
                        width: isSelected ? 2 : 1,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Location
                Text(
                  'مكان الحادث (اختياري)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF005245),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _locationCtrl,
                  textAlign: TextAlign.right,
                  enabled: !_submitting,
                  decoration: InputDecoration(
                    hintText: 'أدخل موقع الحادث...',
                    hintTextDirection: TextDirection.rtl,
                    prefixIcon: const Icon(Icons.location_on),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF005245),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // Description
                Text(
                  'تفاصيل الحادث',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF005245),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionCtrl,
                  maxLines: 6,
                  minLines: 4,
                  textAlign: TextAlign.right,
                  enabled: !_submitting,
                  decoration: InputDecoration(
                    hintText:
                        'أدخل وصف الحادث بالتفصيل (ما حدث، الأضرار، الإصابات...)',
                    hintTextDirection: TextDirection.rtl,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF005245),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'الرجاء إدخال وصف الحادث';
                    }
                    if (value.length < 10) {
                      return 'الوصف قصير جداً (10 أحرف على الأقل)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Images
                Text(
                  'صور الحادث (اختياري)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF005245),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _submitting ? null : _pickImages,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.image_outlined,
                          size: 40,
                          color: const Color(0xFF005245),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'اضغط لاختيار صور الحادث',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: const Color(0xFF005245),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_accidentImages.length} صور مختارة',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: const Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_accidentImages.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_accidentImages.length, (idx) {
                        final image = _accidentImages[idx];
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Stack(
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: const Color(0xFFF3F4F6),
                                ),
                                child: Image.file(
                                  File(image.path),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: -8,
                                right: -8,
                                child: GestureDetector(
                                  onTap: () => _removeImage(idx),
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submitReport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      disabledBackgroundColor: const Color(
                        0xFFDC2626,
                      ).withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'إرسال البلاغ',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
