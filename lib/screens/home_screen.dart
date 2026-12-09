import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import 'level_screen.dart';
import 'parent_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    return Sky(
      title: 'ساعت بازی',
      child: LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * 1672 / 941;
        return SingleChildScrollView(
          child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/images/home_3d_menu.png', fit: BoxFit.fill),
              // عنوان روی پلاک چوبی
              Positioned(
                left: width * .25, top: height * .065, width: width * .55, height: height * .085,
                child: const Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text('ساعت بازی', style: TextStyle(fontFamily: 'Lalezar', fontSize: 48, color: Color(0xFFFFD52A), shadows: [Shadow(color: Color(0xFF71320B), blurRadius: 2, offset: Offset(2, 4))])))),
              ),
              Positioned(
                left: width * .29, top: height * .155, width: width * .46, height: height * .045,
                child: const Center(child: FittedBox(child: Text('بیا با هم ساعت یاد بگیریم!', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF17466A))))),
              ),
              _homeAction(width, height, left: .045, top: .215, w: .435, h: .215,
                title: 'تنظیم ساعت عقربه‌ای', icon: Icons.touch_app_rounded,
                color: const Color(0xFF87400A), onTap: () => _showSetMenu(context, g)),
              _homeAction(width, height, left: .525, top: .215, w: .435, h: .215,
                title: 'خواندن ساعت عقربه‌ای', icon: Icons.access_time_filled_rounded,
                color: const Color(0xFF176B13), onTap: () => _showReadMenu(context, g)),
              _homeAction(width, height, left: .045, top: .445, w: .435, h: .215,
                title: 'تنظیم ساعت دیجیتال', icon: Icons.pin_rounded,
                color: const Color(0xFF52218C), onTap: () { if (!g.locked) go(context, LevelScreen(task: Task.set, kind: ClockKind.digital)); }),
              _homeAction(width, height, left: .525, top: .445, w: .435, h: .215,
                title: 'خواندن ساعت دیجیتال', icon: Icons.av_timer_rounded,
                color: const Color(0xFF075D78), onTap: () { if (!g.locked) go(context, LevelScreen(task: Task.read, kind: ClockKind.digital)); }),
              Positioned(
                left: width * .405, top: height * .718, width: width * .515, height: height * .135,
                child: Material(color: Colors.transparent, child: InkWell(
                  onTap: () => go(context, const ShopScreen()),
                  child: Transform.translate(offset: const Offset(0, -22), child: Center(child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text('فروشگاه ساعت', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 35, height: 1.0, color: Colors.white, shadows: [Shadow(color: Color(0xFF5B145A), blurRadius: 3, offset: Offset(2, 3))]))),
                    const SizedBox(height: 5),
                    FittedBox(fit: BoxFit.scaleDown, child: Text('⭐ ${fa(g.p.total)} ستاره', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, height: 1.0, fontWeight: FontWeight.w900, color: Color(0xFF58216C)))),
                  ]))),
                )),
              ),
              Positioned(
                left: width * .27, top: height * .862, width: width * .46, height: height * .105,
                child: Material(color: Colors.transparent, child: InkWell(
                  onTap: () => go(context, const ParentScreen()),
                  child: Center(child: Transform.translate(offset: const Offset(0, -18), child: FittedBox(fit: BoxFit.scaleDown, child: Text('⚙ تنظیمات', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 29, height: 1.0, color: Colors.white, shadows: [Shadow(color: Color(0xFF06418D), blurRadius: 3, offset: Offset(1, 3))]))))),
                )),
              ),
            ],
          ),
        ));
      }),
    );
  }

  Widget _homeAction(double width, double height, {required double left, required double top, required double w, required double h, required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    final isDigital = icon == Icons.pin_rounded || icon == Icons.av_timer_rounded;
    final isSet = icon == Icons.touch_app_rounded || icon == Icons.pin_rounded;
    return Positioned(
      left: width * left, top: height * top, width: width * w, height: height * h,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
            child: LayoutBuilder(builder: (context, card) {
              final artSize = width * .30;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    flex: 7,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: _HomeCardArt(digital: isDigital, setting: isSet, accent: color, size: artSize),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    flex: 3,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFF5D7), Color(0xFFFFD98A)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFFFF9E8), width: 2),
                        boxShadow: const [
                          BoxShadow(color: Color(0x66000000), blurRadius: 5, offset: Offset(0, 3)),
                          BoxShadow(color: Color(0x88FFFFFF), blurRadius: 3, spreadRadius: -2),
                        ],
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: width * .039,
                              height: 1.05,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF173F70),
                              shadows: const [Shadow(color: Color(0x55FFFFFF), blurRadius: 2, offset: Offset(0, 1))],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showReadMenu(BuildContext context, GameData g) {
    g.audio.select();
    showModalBottomSheet(
      context: context,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Pad(children: [
        const Text('کدام ساعت را بخوانیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogFive), color: const Color(0xFFFFD166)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogExact), color: const Color(0xFF06D6A0)),
      ]),
    );
  }

  void _showSetMenu(BuildContext context, GameData g) {
    g.audio.select();
    showModalBottomSheet(
      context: context,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Pad(children: [
        const Text('کدام ساعت را تنظیم کنیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogFive), color: const Color(0xFFFFC76C)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogExact), color: const Color(0xFFEF476F)),
      ]),
    );
  }

  void _pickAnalogLang(BuildContext context, GameData g, Task task, ClockKind kind) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('✨ انتخاب عددهای ساعت ✨', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 29, fontWeight: FontWeight.w900, color: Color(0xFF49305F))),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFF0B8), Color(0xFFFFD6E7)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFB77A38), width: 2),
          ),
          child: const Text(
            'برای ساعت عقربه‌ای، شکل عددها را انتخاب کن!',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 23, height: 1.5, fontWeight: FontWeight.w900, color: Color(0xFF49305F)),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton.icon(
            onPressed: () {
              g.audio.select();
              g.p.numbersPersian = true;
              g.save();
              Navigator.pop(context);
              go(context, LevelScreen(task: task, kind: kind));
            },
            icon: const Text('۱', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF49305F))),
            label: const Text('فارسی ۱ ۲ ۳', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, fontFamily: 'Vazirmatn', color: Color(0xFF49305F))),
          ),
          TextButton.icon(
            onPressed: () {
              g.audio.select();
              g.p.numbersPersian = false;
              g.save();
              Navigator.pop(context);
              go(context, LevelScreen(task: task, kind: kind));
            },
            icon: const Text('1', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            label: const Text('English 1 2 3', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn')),
          ),
        ],
      ),
    );
  }
}




class _HomeCardArt extends StatelessWidget {
  const _HomeCardArt({required this.digital, required this.setting, required this.accent, required this.size});
  final bool digital, setting;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * (digital ? 2.02 : 1.24),
    height: size * (digital ? 1.12 : 1.24),
    child: CustomPaint(
      painter: digital
          ? _DigitalHomeClockPainter(setting: setting, accent: accent)
          : _AnalogHomeClockPainter(setting: setting),
    ),
  );
}

class _AnalogHomeClockPainter extends CustomPainter {
  const _AnalogHomeClockPainter({required this.setting});
  final bool setting;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.shortestSide * .47;
    canvas.drawCircle(c.translate(0, 3), r, Paint()..color = const Color(0x55304769)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.drawCircle(c, r, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF8CEBFF), Color(0xFF167FE5), Color(0xFF064AAB)],
    ).createShader(Rect.fromCircle(center: c, radius: r)));
    canvas.drawCircle(c, r*.88, Paint()..shader = const RadialGradient(
      center: Alignment(-.3,-.42), radius: .95,
      colors: [Color(0xFFFFFFFF), Color(0xFFFFF7E9), Color(0xFFE9D8C2)],
    ).createShader(Rect.fromCircle(center: c, radius: r*.88)));
    for (var i=0;i<60;i++) {
      final a = i * math.pi / 30;
      final outer = r * .79;
      final inner = r * (i % 5 == 0 ? .70 : .755);
      canvas.drawLine(c+Offset(math.sin(a),-math.cos(a))*outer,
        c+Offset(math.sin(a),-math.cos(a))*inner,
        Paint()..color=i%5==0?const Color(0xFF244F83):const Color(0xFF9DB5C8)
          ..strokeWidth = i % 5 == 0 ? r * .025 : r * .009
          ..strokeCap = StrokeCap.round);
    }
    for (var n=1;n<=12;n++) {
      final a=n*math.pi/6, pos=c+Offset(math.sin(a),-math.cos(a))*(r*.59);
      final tp=TextPainter(text:TextSpan(text:'$n',style:TextStyle(
        fontFamily:'Arial',fontSize:r*.205,fontWeight:FontWeight.w900,
        color:const Color(0xFF174C83))),textDirection:TextDirection.ltr)..layout();
      tp.paint(canvas,pos-Offset(tp.width/2,tp.height/2));
    }
    final hourA=setting?4*math.pi/6:math.pi/2;
    final minA=setting?2*math.pi/6:0.0;
    final hEnd=c+Offset(math.sin(hourA),-math.cos(hourA))*r*.39;
    final mEnd=c+Offset(math.sin(minA),-math.cos(minA))*r*.58;
    canvas.drawLine(c,hEnd,Paint()..color=const Color(0xFF176BC0)..strokeWidth=r*.105..strokeCap=StrokeCap.round);
    canvas.drawLine(c,mEnd,Paint()..color=const Color(0xFFE8492F)..strokeWidth=r*.085..strokeCap=StrokeCap.round);
    canvas.drawCircle(c,r*.095,Paint()..color=const Color(0xFF075CB1));
    if (setting) {
      // A polished, toy-like pointing hand matching the supplied home-screen reference.
      // Coordinates are relative to the clock radius; the index finger points to the
      // red minute hand while the palm remains in the lower-right of the dial.
      Offset hp(double x, double y) => c + Offset(x * r, y * r);
      final hand = Path();
      void move(double x, double y) {
        final p = hp(x, y);
        hand.moveTo(p.dx, p.dy);
      }
      void curve(double x1, double y1, double x2, double y2, double x3, double y3) {
        final a = hp(x1, y1), b = hp(x2, y2), d = hp(x3, y3);
        hand.cubicTo(a.dx, a.dy, b.dx, b.dy, d.dx, d.dy);
      }
      void line(double x, double y) {
        final p = hp(x, y);
        hand.lineTo(p.dx, p.dy);
      }
      // Rounded index fingertip, aimed at the minute hand near the 2.
      move(.290, -.502);
      curve(.340, -.550, .420, -.525, .450, -.450);
      curve(.290, -.295, .315, -.125, .365, .045);
      // Top of the curled fingers.
      curve(.405, -.005, .455, -.045, .505, -.015);
      curve(.570, .020, .570, .095, .535, .145);
      curve(.600, .105, .675, .145, .675, .215);
      curve(.675, .275, .625, .315, .585, .345);
      // Right edge of the palm and wrist.
      curve(.715, .365, .785, .445, .755, .535);
      curve(.735, .615, .665, .660, .600, .680);
      line(.875, .865);
      curve(.915, .895, .905, .965, .850, .990);
      curve(.810, 1.010, .755, .985, .715, .955);
      line(.405, .755);
      // Lower palm and thumb mound.
      curve(.300, .715, .205, .650, .155, .555);
      curve(.105, .470, .090, .385, .130, .325);
      curve(.170, .265, .250, .270, .310, .325);
      curve(.270, .235, .235, .135, .215, .045);
      curve(.365, -.090, .320, -.285, .290, -.502);
      hand.close();

      final handShadow = Paint()
        ..color = const Color(0x550A315C)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawPath(hand.shift(Offset(r * .018, r * .025)), handShadow);

      final skin = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [
            Color(0xFFFFF0DF),
            Color(0xFFFFD1AE),
            Color(0xFFFFB982),
            Color(0xFFE99566),
          ],
          stops: const [0, .36, .76, 1],
        ).createShader(Rect.fromCircle(center: hp(.48, .30), radius: r * .92));
      canvas.drawPath(hand, skin);
      canvas.drawPath(hand, Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = r * .014
        ..color = const Color(0xFFD8875D));

      // Soft highlight on the pointing finger and knuckles gives the hand volume.
      final highlight = Paint()
        ..color = const Color(0x99FFF7EC)
        ..strokeWidth = r * .018
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(hp(.330, -.465), hp(.365, -.285), highlight);
      canvas.drawLine(hp(.405, .105), hp(.455, .165), highlight);
      canvas.drawLine(hp(.535, .205), hp(.590, .255), highlight);

      // Small rounded nail at the index fingertip.
      canvas.drawOval(
        Rect.fromCenter(center: hp(.350, -.450), width: r * .060, height: r * .085),
        Paint()..color = const Color(0xFFFFE5D3),
      );
      canvas.drawOval(
        Rect.fromCenter(center: hp(.350, -.450), width: r * .060, height: r * .085),
        Paint()..style = PaintingStyle.stroke..strokeWidth = r * .008..color = const Color(0xFFE9A17B),
      );

      // Repaint the clock's central cap over the hand so the dial still feels layered.
      canvas.drawCircle(c, r * .075, Paint()..color = const Color(0xFF075CB1));
      canvas.drawCircle(c.translate(-r * .018, -r * .020), r * .025,
          Paint()..color = const Color(0x887DD7FF));
    }
  }
  @override
  bool shouldRepaint(covariant _AnalogHomeClockPainter old)=>old.setting!=setting;
}

class _DigitalHomeClockPainter extends CustomPainter {
  const _DigitalHomeClockPainter({required this.setting,required this.accent});
  final bool setting;
  final Color accent;

  @override
  void paint(Canvas canvas,Size size) {
    final bezelRect=Rect.fromCenter(
      center:size.center(Offset(0,size.height*.015)),
      width:size.width*.91,height:size.height*.70,
    );
    final bezel=RRect.fromRectAndRadius(bezelRect,Radius.circular(size.height*.19));
    canvas.drawRRect(bezel.shift(Offset(0,size.height*.035)),
      Paint()..color=const Color(0x66304769)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5));
    canvas.drawRRect(bezel,Paint()..shader=const LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[Color(0xFFD5E7F7),Color(0xFF526987),Color(0xFF1C2D4B),Color(0xFF9DB6D4)]
    ).createShader(bezelRect));
    final sr=bezelRect.deflate(size.height*.065);
    final screen=RRect.fromRectAndRadius(sr,Radius.circular(size.height*.12));
    canvas.drawRRect(screen,Paint()..shader=const LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[Color(0xFF1C2C49),Color(0xFF080F21),Color(0xFF050A16)]
    ).createShader(sr));
    canvas.drawRRect(screen,Paint()..style=PaintingStyle.stroke..strokeWidth=size.height*.018..color=const Color(0xFF7898BE));
    final dw=size.width*.125, dh=size.height*.42, gap=size.width*.025;
    final total=dw*4+gap*3+size.width*.075;
    var x=size.width/2-total/2, y=size.height/2-dh/2;
    for(final d in const [0,7,5,2]) {
      _digit(canvas,Offset(x,y),dw,dh,d); x+=dw+gap;
      if(d==7) {
        final dot=Paint()..color=const Color(0xFF55E8FF);
        canvas.drawCircle(Offset(x+size.width*.005,y+dh*.32),size.height*.035,dot);
        canvas.drawCircle(Offset(x+size.width*.005,y+dh*.70),size.height*.035,dot);
        x+=size.width*.075;
      }
    }
    if(setting) {
      _arrow(canvas,Offset(size.width*.5,size.height*.045),true,size.height*.23);
      _arrow(canvas,Offset(size.width*.5,size.height*.955),false,size.height*.23);
    }
  }

  void _digit(Canvas c,Offset o,double w,double h,int d) {
    const on=<int,List<int>>{0:[0,1,2,4,5,6],1:[1,2],2:[0,1,3,4,6],3:[0,1,2,3,6],4:[1,2,3,5],5:[0,2,3,5,6],6:[0,2,3,4,5,6],7:[0,1,2],8:[0,1,2,3,4,5,6],9:[0,1,2,3,5,6]};
    final t=w*.16,m=h/2;
    final rects=[
      Rect.fromLTWH(o.dx+t,o.dy,w-2*t,t),Rect.fromLTWH(o.dx+w-t,o.dy+t*.45,t,m-t*.55),
      Rect.fromLTWH(o.dx+w-t,o.dy+m+t*.1,t,m-t*.55),Rect.fromLTWH(o.dx+t,o.dy+m-t/2,w-2*t,t),
      Rect.fromLTWH(o.dx,o.dy+m+t*.1,t,m-t*.55),Rect.fromLTWH(o.dx,o.dy+t*.45,t,m-t*.55),
      Rect.fromLTWH(o.dx+t,o.dy+h-t,w-2*t,t)
    ];
    for(var i=0;i<rects.length;i++) {
      final active=on[d]!.contains(i);
      final rr=RRect.fromRectAndRadius(rects[i],Radius.circular(t/2));
      if(active)c.drawRRect(rr,Paint()..color=const Color(0x6655E8FF)..maskFilter=const MaskFilter.blur(BlurStyle.normal,3));
      c.drawRRect(rr,Paint()..color=active?const Color(0xFF65EEFF):const Color(0x223B829B));
    }
  }

  void _arrow(Canvas c,Offset p,bool up,double s) {
    final path=Path();
    if(up) {
      path..moveTo(p.dx,p.dy-s*.48)..lineTo(p.dx+s*.42,p.dy+s*.2)
        ..quadraticBezierTo(p.dx+s*.48,p.dy+s*.38,p.dx+s*.28,p.dy+s*.38)
        ..lineTo(p.dx-s*.28,p.dy+s*.38)
        ..quadraticBezierTo(p.dx-s*.48,p.dy+s*.38,p.dx-s*.42,p.dy+s*.2)..close();
    } else {
      path..moveTo(p.dx,p.dy+s*.48)..lineTo(p.dx+s*.42,p.dy-s*.2)
        ..quadraticBezierTo(p.dx+s*.48,p.dy-s*.38,p.dx+s*.28,p.dy-s*.38)
        ..lineTo(p.dx-s*.28,p.dy-s*.38)
        ..quadraticBezierTo(p.dx-s*.48,p.dy-s*.38,p.dx-s*.42,p.dy-s*.2)..close();
    }
    c.drawShadow(path, const Color(0x99000000), 3, true);
    c.drawPath(path,Paint()..shader=const LinearGradient(colors:[Color(0xFFFFE86B),Color(0xFFFFA900)]).createShader(Rect.fromCircle(center:p,radius:s*.5)));
    c.drawPath(path,Paint()..style=PaintingStyle.stroke..strokeWidth=s*.055..color=const Color(0xFFFFF4C4));
  }
  @override
  bool shouldRepaint(covariant _DigitalHomeClockPainter old)=>old.setting!=setting||old.accent!=accent;
}
