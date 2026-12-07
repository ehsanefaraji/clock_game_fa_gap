import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../main.dart';
import '../models/clock_theme.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    final p = g.p;
    return Sky(title:'فروشگاه ساعت‌های جادویی', child: Pad(children:[
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFE58A),Color(0xFFFFB84D)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:const Color(0xFFB47E50),width:2)),
        child: Row(mainAxisAlignment:MainAxisAlignment.center,children:[
          const Icon(Icons.star_rounded,color:Colors.white,size:38),
          const SizedBox(width:8),
          Text('${fa(p.balance)} ستاره در کیف تو',style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:ink)),
        ]),
      ),
      const Text('هر ساعت تازه فقط ۲۰ ستاره است. ساعت‌های خریداری‌شده را هر وقت خواستی انتخاب کن!',textAlign:TextAlign.center,style:TextStyle(color:ink,fontWeight:FontWeight.bold,fontSize:17)),
      _section(context,g,ClockThemeKind.analog,'ساعت‌های عقربه‌ای'),
      _section(context,g,ClockThemeKind.digital,'ساعت‌های دیجیتال'),
    ]));
  }

  Widget _section(BuildContext context, GameData g, ClockThemeKind kind, String title) {
    final p=g.p;
    final items=clockThemes.where((t)=>t.kind==kind).toList();
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text(title,textAlign:TextAlign.center,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900,color:ink)),
      for(final t in items)
        Container(
          margin:const EdgeInsets.only(bottom:10),
          padding:const EdgeInsets.all(12),
          decoration:BoxDecoration(color:t.face,borderRadius:BorderRadius.circular(20),border:Border.all(color:t.primary,width:2)),
          child:Row(children:[
            Container(width:64,height:64,decoration:BoxDecoration(color:t.primary,borderRadius:BorderRadius.circular(18)),alignment:Alignment.center,child:t.assetPath != null ? SvgPicture.asset(t.assetPath!,width:60,height:60) : Text(t.emoji,style:const TextStyle(fontSize:36))),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(t.name,style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:t.ink)),
              Text(t.free?'رایگان • پوسته پیش‌فرض':p.ownedClockThemes.contains(t.id)?'خریداری‌شده':'۲۰ ستاره',style:TextStyle(fontSize:14,color:t.ink,fontWeight:FontWeight.bold)),
            ])),
            SizedBox(width:104,child:FilledButton(
              style:FilledButton.styleFrom(backgroundColor:t.primary,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:6,vertical:10)),
              onPressed:(){
                final owned=p.ownedClockThemes.contains(t.id);
                if(!owned){
                  if(p.balance<t.price){
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('هنوز ستاره‌هات به ۲۰ تا نرسیده! چند تمرین دیگه انجام بده 🌟')));
                    return;
                  }
                  p.starWallet-=t.price;
                  p.ownedClockThemes.add(t.id);
                }
                if(kind==ClockThemeKind.analog){p.analogClockTheme=t.id;}else{p.digitalClockTheme=t.id;}
                g.save();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('هورا! ${t.name} برای ساعتت انتخاب شد 🎉')));
              },
              child:Text((kind==ClockThemeKind.analog?p.analogClockTheme:p.digitalClockTheme)==t.id?'انتخاب‌شده':p.ownedClockThemes.contains(t.id)?'انتخاب':'خرید',style:const TextStyle(fontWeight:FontWeight.bold)),
            )),
          ]),
        ),
    ]);
  }
}
