import 'dart:math';

/// تبدیل اعداد انگلیسی به فارسی
String fa(Object value) =>
    '$value'.replaceAllMapped(RegExp('[0-9]'), (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)]);

int wrapTime(int t) => ((t % 720) + 720) % 720;

const hourWords = [
  'دوازده', 'یک', 'دو', 'سه', 'چهار', 'پنج', 'شش', 'هفت', 'هشت', 'نه', 'ده', 'یازده'
];

const minuteWordsFive = [
  'صفر', 'پنج', 'ده', 'پانزده', 'بیست', 'بیست و پنج',
  'سی', 'سی و پنج', 'چهل', 'چهل و پنج', 'پنجاه', 'پنجاه و پنج'
];

/// نام فارسی اعداد ۰ تا ۵۹ (برای حالت دقیق)
const minuteWordsAll = [
  'صفر', 'یک', 'دو', 'سه', 'چهار', 'پنج', 'شش', 'هفت', 'هشت', 'نه',
  'ده', 'یازده', 'دوازده', 'سیزده', 'چهارده', 'پانزده', 'شانزده', 'هفده', 'هجده', 'نوزده',
  'بیست', 'بیست و یک', 'بیست و دو', 'بیست و سه', 'بیست و چهار', 'بیست و پنج', 'بیست و شش', 'بیست و هفت', 'بیست و هشت', 'بیست و نه',
  'سی', 'سی و یک', 'سی و دو', 'سی و سه', 'سی و چهار', 'سی و پنج', 'سی و شش', 'سی و هفت', 'سی و هشت', 'سی و نه',
  'چهل', 'چهل و یک', 'چهل و دو', 'چهل و سه', 'چهل و چهار', 'چهل و پنج', 'چهل و شش', 'چهل و هفت', 'چهل و هشت', 'چهل و نه',
  'پنجاه', 'پنجاه و یک', 'پنجاه و دو', 'پنجاه و سه', 'پنجاه و چهار', 'پنجاه و پنج', 'پنجاه و شش', 'پنجاه و هفت', 'پنجاه و هشت', 'پنجاه و نه',
];

/// تبدیل زمان (دقیقه از ۰) به متن فارسی ساعت
/// - ربع → پانزده دقیقه
/// - نیم → سی دقیقه
/// - دقیقه‌های غیر مضرب ۵ هم به‌صورت متن فارسی نوشته می‌شوند
String words(int t) {
  final w = wrapTime(t);
  final h = (w ~/ 60) % 12;
  final m = w % 60;
  final hour = hourWords[h];
  if (m == 0) return 'ساعت $hour';
  if (m == 15) return 'ساعت $hour و پانزده دقیقه';
  if (m == 30) return 'ساعت $hour و سی دقیقه';
  if (m == 45) return 'ساعت $hour و چهل و پنج دقیقه';
  if (m == 55) return 'پنج دقیقه به ${hourWords[(h + 1) % 12]}';
  if (m % 5 == 0) return 'ساعت $hour و ${minuteWordsFive[m ~/ 5]} دقیقه';
  return 'ساعت $hour و ${minuteWordsAll[m]} دقیقه';
}

/// نمایش ساعت دیجیتالی فارسی (۱۲ ساعته) به‌صورت hh:mm
String digitalFa(int t) {
  final w = wrapTime(t);
  final h = (w ~/ 60) % 12;
  final m = w % 60;
  final hh = h == 0 ? 12 : h;
  return fa('${hh.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}');
}

/// نمایش ساعت دیجیتالی انگلیسی (۱۲ ساعته)
String digitalEn(int t) {
  final w = wrapTime(t);
  final h = (w ~/ 60) % 12;
  final m = w % 60;
  final hh = h == 0 ? 12 : h;
  return '${hh.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

/// نوع وظیفه: خواندن یا تنظیم
enum Task { read, set }

/// نوع صفحهٔ ساعت: عقربه‌ای پنج‌تایی، عقربه‌ای دقیق، دیجیتالی
enum ClockKind { analogFive, analogExact, digital }

/// ساختار یک سؤال
class Question {
  const Question({
    required this.answer,
    required this.task,
    required this.kind,
    required this.options,
  });
  final int answer; // زمان صحیح به دقیقه (۰..۷۱۹)
  final Task task;
  final ClockKind kind;
  final List<int> options; // برای خواندن: ۴ گزینه

  String get prompt {
    switch (task) {
      case Task.read:
        return 'ساعت چند است؟';
      case Task.set:
        return 'ساعت را روی «${words(answer)}» بگذار.';
    }
  }
}

/// بانک ساعت‌های ممکن (پایهٔ تولید سؤال)
class ClockBank {
  ClockBank._();
  static final ClockBank instance = ClockBank._();

  /// همهٔ حالت‌های عقربه‌ای پنج‌تایی: ۱۲ × ۱۲ = ۱۴۴ حالت
  late final List<int> analogFive = [
    for (var h = 0; h < 12; h++)
      for (var m = 0; m < 60; m += 5) h * 60 + m,
  ];

  /// همهٔ حالت‌های عقربه‌ای دقیق: ۱۲ × ۶۰ = ۷۲۰ حالت
  late final List<int> analogExact = [
    for (var h = 0; h < 12; h++)
      for (var m = 0; m < 60; m++) h * 60 + m,
  ];

  /// همهٔ حالت‌های دیجیتالی: ۱۲ × ۶۰ = ۷۲۰ حالت
  /// (همان دقیق، ولی فقط برای نمایش دیجیتال)
  late final List<int> digital = analogExact;

  /// انتخاب تصادفی یک ساعت از بانک متناسب با نوع ساعت
  int pick(ClockKind kind, Random random) {
    switch (kind) {
      case ClockKind.analogFive:
        return analogFive[random.nextInt(analogFive.length)];
      case ClockKind.analogExact:
      case ClockKind.digital:
        return analogExact[random.nextInt(analogExact.length)];
    }
  }

  /// ساخت سؤال خواندن: یک ساعت درست + ۳ گزینهٔ نزدیک (هم نوع)
  Question readQuestion(ClockKind kind, Random random) {
    final answer = pick(kind, random);
    final set = <int>{answer};

    // دو گزینهٔ نزدیک: ±۵ دقیقه و ±۱ ساعت
    final near = <int>[
      wrapTime(answer + 5),
      wrapTime(answer - 5),
      wrapTime(answer + 60),
      wrapTime(answer - 60),
      wrapTime(answer + 10),
      wrapTime(answer - 10),
    ]..shuffle(random);

    for (final c in near) {
      if (set.length >= 4) break;
      // برای حالت پنج‌تایی، گزینه‌ها هم پنج‌تایی باشند
      if (kind == ClockKind.analogFive && c % 5 != 0) continue;
      set.add(c);
    }

    // پر کردن تا ۴ گزینه در صورت نیاز
    while (set.length < 4) {
      final c = pick(kind, random);
      set.add(c);
    }

    final opts = set.toList()..shuffle(random);
    return Question(
      answer: answer,
      task: Task.read,
      kind: kind,
      options: opts,
    );
  }

  /// ساخت سؤال تنظیم: فقط ساعت هدف لازم است (گزینه ندارد)
  Question setQuestion(ClockKind kind, Random random) {
    final answer = pick(kind, random);
    return Question(
      answer: answer,
      task: Task.set,
      kind: kind,
      options: const [],
    );
  }

  /// ساخت سؤال بر اساس نوع وظیفه و نوع ساعت
  Question make(ClockKind kind, Task task, Random random) {
    return task == Task.read ? readQuestion(kind, random) : setQuestion(kind, random);
  }

  /// ساخت یک سؤال جدید متفاوت از سؤال قبلی (جلوگیری از تکرار فوری)
  Question makeDifferent(ClockKind kind, Task task, Random random, int previousAnswer) {
    for (var attempt = 0; attempt < 8; attempt++) {
      final q = make(kind, task, random);
      if (q.answer != previousAnswer) return q;
    }
    return make(kind, task, random);
  }
}
