import 'package:flutter/material.dart';

/// در نسخهٔ ۱.۴.0، نوع سؤال «محاسبهٔ زمان» (Task.math) حذف شد.
/// این کلاس صرفاً برای جلوگیری از خطای کامپایل در کدهای قدیمی باقی مانده است
/// و نباید استفاده شود. به‌جای آن از ReadClockScreen یا SetClockScreen استفاده کنید.
@Deprecated('Task.math حذف شد. از ReadClockScreen یا SetClockScreen استفاده کنید.')
class TimeMathScreen extends StatelessWidget {
  const TimeMathScreen(this.q, this.answer, {super.key});
  final dynamic q;
  final dynamic answer;

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'این نوع سؤال در نسخهٔ جدید پشتیبانی نمی‌شود.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      );
}
