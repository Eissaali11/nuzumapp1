import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/network/network_exceptions.dart';
import '../../../state/app_state.dart';
import '../../vehicles/models/vehicles_overview.dart';

class CarWashRequestScreen extends StatefulWidget {
  const CarWashRequestScreen({super.key, required this.vehicle});

  final AssignedVehicle vehicle;

  @override
  State<CarWashRequestScreen> createState() => _CarWashRequestScreenState();
}

class _CarWashRequestScreenState extends State<CarWashRequestScreen> {
  String _selectedService = 'normal';
  bool _submitting = false;
  final List<XFile> _carImages = [];
  final _picker = ImagePicker();

  final _serviceOptions = [
    {
      'value': 'normal',
      'label': 'غسيل عادي',
      'description': 'غسيل خارجي وداخلي أساسي',
      'icon': Icons.local_car_wash,
    },
    {
      'value': 'polish',
      'label': 'تلميع وشمع',
      'description': 'غسيل مع تلميع وطبقة حماية شمعية',
      'icon': Icons.auto_awesome,
    },
    {
      'value': 'full_clean',
      'label': 'تنظيف شامل',
      'description': 'غسيل كامل + تنظيف الداخل والمحرك',
      'icon': Icons.cleaning_services,
    },
  ];

  Future<void> _pickImages() async {
    final images = await _picker.pickMultiImage(
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
    );

    if (images.isNotEmpty) {
      setState(() {
        _carImages.addAll(images);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _carImages.removeAt(index);
    });
  }

  Future<void> _submitRequest() async {
    setState(() => _submitting = true);

    try {
      final appState = context.read<AppState>();
      final messenger = ScaffoldMessenger.of(context);

      await appState.submitQuickCarWashRequest(
        vehicleId: widget.vehicle.id,
        serviceType: _selectedService,
        imagePaths: _carImages
            .map((image) => image.path)
            .toList(growable: false),
      );

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('تم إرسال طلب الغسيل بنجاح ✅'),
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
          'طلب غسيل',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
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

              // Service Selection
              Text(
                'اختر نوع الغسيل',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF005245),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ...List.generate(_serviceOptions.length, (idx) {
                final option = _serviceOptions[idx];
                final isSelected = _selectedService == option['value'];
                return GestureDetector(
                  onTap: _submitting
                      ? null
                      : () => setState(
                          () => _selectedService = option['value'] as String,
                        ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF005245).withValues(alpha: 0.08)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF005245)
                            : const Color(0xFFE5E7EB),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          option['icon'] as IconData,
                          color: const Color(0xFF005245),
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option['label'] as String,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                option['description'] as String,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: const Color(0xFF6B7280)),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF005245),
                          ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),

              // Images
              Text(
                'صور المركبة (اختياري)',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF005245),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _submitting ? null : _pickImages,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 36,
                        color: const Color(0xFF005245),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'اختر صور المركبة',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF005245),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_carImages.length} صور - أول 5 صور سيتم رفعها',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الترتيب المفضل: لوحة، أمامي، خلفي، يمين، يسار',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              if (_carImages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_carImages.length, (idx) {
                        final image = _carImages[idx];
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Stack(
                            children: [
                              Container(
                                width: 70,
                                height: 70,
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
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 14,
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
                ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005245),
                    disabledBackgroundColor: const Color(
                      0xFF005245,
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
                          'إرسال الطلب',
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
    );
  }
}
