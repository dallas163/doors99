import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Level = Map<String,dynamic>;
const worlds=['Прихожая','Кухня','Библиотека','Лаборатория','Замок','Джунгли','Подводный мир','Космос','Башня роботов'];
const icons=['🪴','🍰','📚','🧪','🏰','🌴','🐠','🪐','⚙️'];
const ink=Color(0xff192755);
const gold=Color(0xffffce54);
const mint=Color(0xff75eed2);
Text label(String s,[double size=22,Color color=ink])=>Text(s,textAlign:TextAlign.center,
 style:TextStyle(fontSize:size,color:color,fontWeight:FontWeight.w800,height:1.18));
Widget btn(String s,VoidCallback? action,[Color color=gold,double size=21])=>FilledButton(
 style:FilledButton.styleFrom(backgroundColor:color,disabledBackgroundColor:Colors.white54,
 minimumSize:const Size(58,58),padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),
 shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))),
 onPressed:action,child:label(s,size));
Widget group(List<Widget> items)=>Wrap(spacing:8,runSpacing:8,alignment:WrapAlignment.center,children:items);
int score(int errors,int hints)=>errors<=1&&hints==0?3:errors<=3&&hints<=1?2:1;
Future<void> main()async{
 WidgetsFlutterBinding.ensureInitialized();
 await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
 final levels=(jsonDecode(await rootBundle.loadString('assets/levels/levels.json')) as List).cast<Level>();
 runApp(Game(levels,await SharedPreferences.getInstance()));
}
class Game extends StatelessWidget{
 final List<Level> levels;
 final SharedPreferences prefs;
 const Game(this.levels,this.prefs,{super.key});
 @override
 Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,
 locale:const Locale('ru'),supportedLocales:const [Locale('ru')],
 localizationsDelegates:GlobalMaterialLocalizations.delegates,
 home:Home(levels,prefs));
}
class Home extends StatefulWidget{
 final List<Level> levels;
 final SharedPreferences prefs;
 const Home(this.levels,this.prefs,{super.key});
 @override
 State<Home> createState()=>_Home();
}
class _Home extends State<Home>{
 String page='start',entry='',note='';
 int index=0,errors=0,hints=0,award=0;
 bool busy=false,showCode=false;
 Timer? timer;
 SharedPreferences get store=>widget.prefs;
 Level get q=>widget.levels[index];
 int get world=>index~/11;
 int stars(int i)=>store.getInt('room$i')??0;
 int get total=>List.generate(widget.levels.length,stars).fold<int>(0,(a,b)=>a+b);
 @override
 void dispose(){timer?.cancel();super.dispose();}
 void go(String dest){
   timer?.cancel();
   setState((){page=dest;entry=note='';errors=hints=0;busy=false;showCode=false;});
 }
 void play(int i){
   index=i;
   go('room');
   if(q['type']=='memory') reveal();
 }
 void reveal(){
   timer?.cancel();
   setState((){showCode=true;entry='';});
   timer=Timer(const Duration(seconds:5),()=>setState(()=>showCode=false));
 }
 Future<void> check(String value,{bool solved=false})async{
   if(busy||page!='room'||showCode)return;
   if(value!=q['answer']&&!solved){
     setState((){errors++;entry='';note='Почти! Попробуй ещё. '+q['hints'][1];});
     return;
   }
   timer?.cancel();
   setState((){busy=true;award=solved?1:score(errors,hints);note='Молодец!';});
   try{
     if(!await store.setInt('room$index',max(award,stars(index)))){throw StateError('save');}
   }catch(_){
     if(mounted)setState((){busy=false;note='Не удалось сохранить. Попробуй ещё.';});
     return;
   }
   await Future<void>.delayed(const Duration(milliseconds:1550));
   if(!mounted)return;
   advance();
 }
 void advance(){
   if(index%11==10){go('win');}else{play(index+1);}
 }
 Widget pad(void Function(String) submit)=>Column(children:[
   label(entry.isEmpty?'_':entry,30),
   for(final row in ['123','456','⌫0✓']) Padding(padding:const EdgeInsets.only(top:5),child:group([
     for(final k in row.split('')) SizedBox(width:76,child:btn(k,(){
       if(busy||showCode)return;
       if(k=='✓'){if(entry.isNotEmpty)submit(entry);return;}
       setState((){
         if(k=='⌫'){if(entry.isNotEmpty)entry=entry.substring(0,entry.length-1);}
         else if(entry.length<4){entry+=k;}
       });
     },k=='✓'?mint:gold,26))
   ]))
 ]);
 Widget answers(){
   if(showCode)return label(q['answer'],38);
   if(q['input']=='keypad')return pad(check);
   final opts=List<String>.from(q['options']);
   return group([for(final o in opts)SizedBox(width:opts.length==3?74:125,child:btn(o,()=>check(o),gold,28))]);
 }
 Widget door()=>label(busy?'🔓':'🚪',90);
 List<Widget> room()=>[
   group([btn('‹ Карта',()=>go('map'),Colors.white,18),label('Дверь ${index+1}',26,Colors.white)]),
   door(),
   Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
     label(q['prompt'],29),
     const SizedBox(height:12),answers(),
     if(q['type']=='memory'&&!showCode)btn('Ещё раз',reveal,mint),
   ]))),
   label('🤖 ${note.isEmpty?"Бип рядом!":note}',19,Colors.white),
   group([
     btn('Подсказка ${3-hints}',hints>=3?null:()=>setState(()=>note=q['hints'][hints++]),mint,18),
     if(errors>=3)btn('Показать решение',()=>setState(()=>page='solution'),Colors.white,18)
   ])
 ];
 List<Widget> screen(){
   switch(page){
     case 'room':return room();
     case 'solution':return [label('🤖 Разберём вместе',27,Colors.white),label(q['explain'],28,Colors.white),
       btn('Понятно! +1 ⭐',(){page='room';check('',solved:true);})];
     case 'win':return [label('🏆',84),label('Мир пройден!',34,Colors.white),btn('Карта',()=>go('map'))];
     case 'map':return [label('Карта • $total ⭐',28,Colors.white),group([for(int i=0;i<widget.levels.length;i++)btn('${i+1}',i==0||stars(i-1)>0?()=>play(i):null)])];
     default:return [label('🤖',86),label('99 дверей',44,Colors.white),label('Я Бип! Найдём все ключи?',22,Colors.white),btn('Играть',()=>go('map'))];
   }
 }
 @override
 Widget build(BuildContext context)=>PopScope(canPop:page=='start',
   onPopInvokedWithResult:(didPop,result){if(!didPop&&!busy)go(page=='map'?'start':'map');},
   child:Scaffold(body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xff5642bb),ink])),
     child:SafeArea(child:IgnorePointer(ignoring:busy,child:LayoutBuilder(builder:(context,bounds)=>
       SingleChildScrollView(key:ValueKey('$page$index'),child:ConstrainedBox(constraints:BoxConstraints(minHeight:bounds.maxHeight),
         child:Center(child:Container(width:420,padding:const EdgeInsets.all(12),child:Column(mainAxisSize:MainAxisSize.min,children:[
           for(final item in screen())Padding(padding:const EdgeInsets.symmetric(vertical:5),child:item)
         ])))))))))));
}
