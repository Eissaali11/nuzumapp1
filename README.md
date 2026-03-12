# NUZUM Flutter Client

تطبيق Flutter مستقل للربط مع نظام NUZUM عبر رابط واحد (Base URL) ونقاط `/api/mobile/*`.

## الحالة الحالية

- تمت إزالة كود القالب الافتراضي (counter app).
- تم تجهيز تدفق MVP:
	- إعداد الرابط الأساسي.
	- تسجيل الدخول (JWT).
	- جلب ملف المستخدم.
	- لوحة مؤشرات أولية من `/api/mobile/dashboard`.
- الهيكل البرمجي منظم إلى `core/` و `features/` و `state/`.

## التشغيل

```bash
flutter pub get
flutter analyze
flutter run
```

## الهيكل

```text
lib/
	main.dart
	src/
		app.dart
		core/
			config/
			constants/
			network/
			storage/
			theme/
			widgets/
		features/
			setup/
			auth/
			dashboard/
		state/
```

## خطة التنفيذ

1. MVP المصادقة والتهيئة (مكتمل).
2. إضافة صفحات الوحدات من `manifest` (الموظفون، المركبات، الحضور، الرواتب، العمليات).
3. دعم التصفية والبحث والترقيم في كل وحدة.
4. تحسين إدارة الجلسة (تجديد تلقائي للتوكن + معالجة 401).
5. إضافة اختبارات Widget + Integration وتغليف للإصدار.
