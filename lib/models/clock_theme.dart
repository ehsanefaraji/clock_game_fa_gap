import 'package:flutter/material.dart';

enum ClockThemeKind { analog, digital }

class ClockThemeSpec {
  const ClockThemeSpec({
    required this.id, required this.name, required this.kind,
    required this.emoji, required this.primary, required this.secondary,
    required this.face, required this.ink, this.free = false, this.assetPath,
  });
  final String id, name, emoji;
  final ClockThemeKind kind;
  final Color primary, secondary, face, ink;
  final bool free;
  final String? assetPath;
  int get price => free ? 0 : 20;
}

const clockThemes = <ClockThemeSpec>[
  ClockThemeSpec(id:'analog_classic',name:'ساعت جادویی',kind:ClockThemeKind.analog,emoji:'🦉',primary:Color(0xFFBD7C42),secondary:Color(0xFFFFD166),face:Color(0xFFFFF3D7),ink:Color(0xFF3D2C1E),free:true),
  ClockThemeSpec(id:'analog_kuromi_vibe',name:'خرگوش بنفش شیطون',kind:ClockThemeKind.analog,emoji:'🐰',assetPath:'assets/images/theme_bunny_clock.svg',primary:Color(0xFF6536A8),secondary:Color(0xFFFF72B6),face:Color(0xFFF7E9FF),ink:Color(0xFF40205F)),
  ClockThemeSpec(id:'analog_kitty',name:'گربه صورتی',kind:ClockThemeKind.analog,emoji:'🐱',primary:Color(0xFFFF7BA8),secondary:Color(0xFFFFD3E2),face:Color(0xFFFFF0F6),ink:Color(0xFF71334C)),
  ClockThemeSpec(id:'analog_bear',name:'خرس عسلی',kind:ClockThemeKind.analog,emoji:'🐻',assetPath:'assets/images/theme_honey_bear.svg',primary:Color(0xFFB8793E),secondary:Color(0xFFFFD27A),face:Color(0xFFFFF1D5),ink:Color(0xFF5C351F)),
  ClockThemeSpec(id:'analog_unicorn',name:'یونیکورن رنگین‌کمانی',kind:ClockThemeKind.analog,emoji:'🦄',primary:Color(0xFF9B70E8),secondary:Color(0xFFFFA9D2),face:Color(0xFFF5EEFF),ink:Color(0xFF503B78)),
  ClockThemeSpec(id:'analog_panda',name:'پاندای بازیگوش',kind:ClockThemeKind.analog,emoji:'🐼',primary:Color(0xFF343A50),secondary:Color(0xFF8EE6D2),face:Color(0xFFF2FFFC),ink:Color(0xFF28313A)),
  ClockThemeSpec(id:'analog_fox',name:'روباه ستاره‌ای',kind:ClockThemeKind.analog,emoji:'🦊',primary:Color(0xFFEF8245),secondary:Color(0xFFFFD166),face:Color(0xFFFFF3E2),ink:Color(0xFF653719)),
  ClockThemeSpec(id:'analog_dino',name:'دایناسور کوچولو',kind:ClockThemeKind.analog,emoji:'🦖',primary:Color(0xFF39A879),secondary:Color(0xFFB7F28B),face:Color(0xFFEFFFF0),ink:Color(0xFF20543B)),
  ClockThemeSpec(id:'analog_space',name:'فضانورد کوچولو',kind:ClockThemeKind.analog,emoji:'🚀',primary:Color(0xFF4256A8),secondary:Color(0xFF73D8FF),face:Color(0xFFEAF2FF),ink:Color(0xFF26365F)),
  ClockThemeSpec(id:'analog_mermaid',name:'پری دریایی',kind:ClockThemeKind.analog,emoji:'🧜‍♀️',primary:Color(0xFF2DADA7),secondary:Color(0xFF9CEDE2),face:Color(0xFFE9FFFC),ink:Color(0xFF1E5D60)),
  ClockThemeSpec(id:'analog_butterfly',name:'پروانه رنگی',kind:ClockThemeKind.analog,emoji:'🦋',primary:Color(0xFF5875D9),secondary:Color(0xFFFFA5D1),face:Color(0xFFF0F2FF),ink:Color(0xFF35447C)),
  ClockThemeSpec(id:'analog_robot',name:'ربات مهربون',kind:ClockThemeKind.analog,emoji:'🤖',primary:Color(0xFF558C9D),secondary:Color(0xFFFFD166),face:Color(0xFFEAFBFF),ink:Color(0xFF294B59)),
  ClockThemeSpec(id:'digital_classic',name:'دیجیتال جادویی',kind:ClockThemeKind.digital,emoji:'⏰',primary:Color(0xFF6C5CE7),secondary:Color(0xFFFFD93D),face:Color(0xFF1B1B3A),ink:Color(0xFFFFD93D),free:true),
  ClockThemeSpec(id:'digital_kuromi_vibe',name:'خرگوش بنفش شیطون',kind:ClockThemeKind.digital,emoji:'🐰',assetPath:'assets/images/theme_bunny_clock.svg',primary:Color(0xFF6536A8),secondary:Color(0xFFFF72B6),face:Color(0xFF28143F),ink:Color(0xFFFFA6D3)),
  ClockThemeSpec(id:'digital_kitty',name:'گربه صورتی',kind:ClockThemeKind.digital,emoji:'🐱',primary:Color(0xFFFF7BA8),secondary:Color(0xFFFFD3E2),face:Color(0xFF54253A),ink:Color(0xFFFFC5DB)),
  ClockThemeSpec(id:'digital_bear',name:'خرس عسلی',kind:ClockThemeKind.digital,emoji:'🐻',assetPath:'assets/images/theme_honey_bear.svg',primary:Color(0xFFB8793E),secondary:Color(0xFFFFD27A),face:Color(0xFF432B1C),ink:Color(0xFFFFD27A)),
  ClockThemeSpec(id:'digital_unicorn',name:'یونیکورن رنگین‌کمانی',kind:ClockThemeKind.digital,emoji:'🦄',primary:Color(0xFF9B70E8),secondary:Color(0xFFFFA9D2),face:Color(0xFF35244E),ink:Color(0xFFFFBFE3)),
  ClockThemeSpec(id:'digital_panda',name:'پاندای بازیگوش',kind:ClockThemeKind.digital,emoji:'🐼',primary:Color(0xFF343A50),secondary:Color(0xFF8EE6D2),face:Color(0xFF18252B),ink:Color(0xFF8EE6D2)),
  ClockThemeSpec(id:'digital_fox',name:'روباه ستاره‌ای',kind:ClockThemeKind.digital,emoji:'🦊',primary:Color(0xFFEF8245),secondary:Color(0xFFFFD166),face:Color(0xFF4A281B),ink:Color(0xFFFFC27A)),
  ClockThemeSpec(id:'digital_dino',name:'دایناسور کوچولو',kind:ClockThemeKind.digital,emoji:'🦖',primary:Color(0xFF39A879),secondary:Color(0xFFB7F28B),face:Color(0xFF163B2D),ink:Color(0xFFB7F28B)),
  ClockThemeSpec(id:'digital_space',name:'فضانورد کوچولو',kind:ClockThemeKind.digital,emoji:'🚀',primary:Color(0xFF4256A8),secondary:Color(0xFF73D8FF),face:Color(0xFF172347),ink:Color(0xFF8CE4FF)),
  ClockThemeSpec(id:'digital_mermaid',name:'پری دریایی',kind:ClockThemeKind.digital,emoji:'🧜‍♀️',primary:Color(0xFF2DADA7),secondary:Color(0xFF9CEDE2),face:Color(0xFF153E43),ink:Color(0xFF9CEDE2)),
  ClockThemeSpec(id:'digital_butterfly',name:'پروانه رنگی',kind:ClockThemeKind.digital,emoji:'🦋',primary:Color(0xFF5875D9),secondary:Color(0xFFFFA5D1),face:Color(0xFF222B55),ink:Color(0xFFFFB5D9)),
  ClockThemeSpec(id:'digital_robot',name:'ربات مهربون',kind:ClockThemeKind.digital,emoji:'🤖',primary:Color(0xFF558C9D),secondary:Color(0xFFFFD166),face:Color(0xFF19343E),ink:Color(0xFFFFD166)),
];

ClockThemeSpec clockTheme(String id, ClockThemeKind kind) =>
    clockThemes.firstWhere((t) => t.id == id, orElse: () => clockThemes.firstWhere((t) => t.kind == kind && t.free));
