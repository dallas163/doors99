import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'scene.dart';
part 'session.dart';
part 'language.dart';
part 'movie.dart';
part 'magic.dart';
part 'guardians.dart';
part 'quest.dart';
part 'gate.dart';
part 'adventure.dart';

typedef Level = Map<String,dynamic>;
const worlds=['Небесная гавань','Долина лиан','Кристальная бездна','Риф сокровищ','Вулкан драконов','Город шестерёнок','Полярное сияние','Орбита комет','Цитадель радуги'];
const icons=['🎈','🌴','💎','🐠','🐉','⚙️','❄️','🚀','🌈'];
const ink=Color(0xff192755);
const gold=Color(0xffffce54);
const mint=Color(0xff75eed2);
Text label(String s,[double size=22,Color color=ink])=>Text(tr(s),textAlign:TextAlign.center,
 style:TextStyle(fontSize:size,color:color,fontWeight:FontWeight.w800,height:1.18,shadows:color==Colors.white||color==mint||color==gold?const [Shadow(color:magicNight,blurRadius:5,offset:Offset(0,2))]:null));
Widget btn(String s,VoidCallback? action,[Color color=gold,double size=21])=>FilledButton(
 style:FilledButton.styleFrom(elevation:5,shadowColor:magicNight,side:const BorderSide(color:Color(0xffffea9a),width:2),backgroundColor:color,disabledBackgroundColor:Colors.white54,
 minimumSize:const Size(58,58),padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),
 shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))),
 onPressed:action,child:label(s,size));
Widget group(List<Widget> items)=>Wrap(spacing:8,runSpacing:8,alignment:WrapAlignment.center,children:items);
int score(int errors,int hints)=>errors<=1&&hints==0?3:errors<=3&&hints<=1?2:1;
Future<void> main()async{
 WidgetsFlutterBinding.ensureInitialized();
 await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
 final levels=(jsonDecode(await rootBundle.loadString('assets/levels/levels.json')) as List).cast<Level>();
 final prefs=await SharedPreferences.getInstance();
 language.value=prefs.getBool('english')??false;
 runApp(Game(levels,prefs));
}
class Game extends StatefulWidget{
 final List<Level> levels;
 final SharedPreferences prefs;
 const Game(this.levels,this.prefs,{super.key});
 @override
 State<Game> createState()=>_Game();
}
class _Game extends State<Game>{
 List<Level>? translated;
 @override
 void initState(){
   super.initState();
   language.value=widget.prefs.getBool('english')??false;
   if(english)loadEnglish();
 }
 Future<void> loadEnglish()async{
   final data=await rootBundle.loadString('assets/levels/en.json');
   if(mounted)setState(()=>translated=(jsonDecode(data) as List).cast<Level>());
 }
 Future<void> toggle()async{
   if(translated==null)await loadEnglish();
   if(!mounted)return;
   setState(()=>language.value=!english);
   await widget.prefs.setBool('english',english);
 }
 @override
 Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,
 locale:Locale(english?'en':'ru'),supportedLocales:const [Locale('ru'),Locale('en')],
 localizationsDelegates:GlobalMaterialLocalizations.delegates,
 home:english&&translated==null?const ColoredBox(color:magicNight):
 Home(english?translated!:widget.levels,widget.prefs,toggle));
}
class Home extends StatefulWidget{
 final List<Level> levels;
 final SharedPreferences prefs;
 final VoidCallback toggle;
 const Home(this.levels,this.prefs,this.toggle,{super.key});
 @override
 State<Home> createState()=>_Home();
}
class _Home extends State<Home> with SingleTickerProviderStateMixin,WidgetsBindingObserver{
 GlobalKey<_Quest> questKey=GlobalKey<_Quest>();
 final filmKey=GlobalKey<_Film>();
 Level? questData;
 double filmStart=0;
 @override
 void didChangeAppLifecycleState(AppLifecycleState state){
   if(state==AppLifecycleState.inactive||state==AppLifecycleState.paused){
     saveSession();
     if(showCode)timer?.cancel();
   }else if(state==AppLifecycleState.resumed&&showCode){reveal();}
 }
 late final AnimationController clock;
 int region=0;
 bool get music=>store.getBool('music')??true;
 @override
 void initState(){
   super.initState();
   clock=AnimationController(vsync:this,duration:const Duration(seconds:6))..repeat();
   WidgetsBinding.instance.addObserver(this);
   restoreSession();
   soundtrack();
 }
 Future<void> soundtrack()async{
   try{await const MethodChannel('bip').invokeMethod<void>('music',music);}
   on MissingPluginException{return;}
   on PlatformException{return;}
 }
 String? excluded;
 final messageKey=GlobalKey();
 void adopt(int w){
   pulse();effect('success');
   setState((){store.setInt('friend',friend==w?-1:w);});
 }
 void openRunes(){
   if(busy||showCode)return;
   final n=index,w=world;
   pulse();effect('click');
   showDialog<void>(context:context,barrierDismissible:false,builder:(ctx)=>RuneGame(n,found,
     (){pulse();effect('click');},()async{
       if(found){celebrate();return 'Узор засиял! Кристалл уже в твоей коллекции.';}
       try{
         if(!await store.setBool('gem$n',true))throw StateError('save');
         final count=jewels(w);
         if(count==3&&friend<0)await store.setInt('friend',w);
         if(!mounted)return '';
         celebrate();
         if(count==3)return '${spirits[w]} просыпается! Выбирай друзей в меню «Хранители».';
         if(count==6)return 'У хранителя появилось звёздное сияние!';
         if(count==9)return 'Хранитель получил золотой орден!';
         if(gems==1)return 'Твой первый кристалл! Фонарь уберёт один неверный вариант из четырёх.';
         return 'Кристалл твой! В этом мире собрано $count из 11.';
       }catch(_){return 'Не удалось сохранить кристалл. Попробуй ещё раз.';}
     }));
 }
 void guide(){
   if(hints>=3||busy)return;
   pulse();effect('hint');
   setState((){pose=0;note=q['hints'][hints++];});

 }
 int burst=0, selected=0, pose=0;
 void celebrate(){
   pulse(2);effect('success');
   setState(()=>burst++);
 }
 void inspect(int i){
   if(i>=total~/9){
     pulse();
     ScaffoldMessenger.of(context)..clearSnackBars()..showSnackBar(SnackBar(
       backgroundColor:magicNight,duration:const Duration(seconds:2),
       content:label('Осталось набрать ${9*(i+1)-total} ★',20,gold)));
     return;
   }
   selected=i;
   go('zoom');
   celebrate();
 }
 List<String> order=[];
 String page='intro',entry='',note='';
 int index=0,errors=0,hints=0,award=0;
 bool busy=false,showCode=false;
 Timer? timer;
 SharedPreferences get store=>widget.prefs;
 Level get q=>widget.levels[index];
 int get world=>index~/11;
 int stars(int i)=>store.getInt('room$i')??0;
 int get total=>List.generate(widget.levels.length,stars).fold<int>(0,(a,b)=>a+b);
 @override
 void dispose(){WidgetsBinding.instance.removeObserver(this);clock.dispose();timer?.cancel();super.dispose();}
 void go(String dest){
   questData=null;filmStart=0;
   if(dest=='room')questKey=GlobalKey<_Quest>();
   WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)saveSession();});
   timer?.cancel();
   if(dest=='map'){
     final next=nextDoor;
     region=(page=='start'||page=='settings'||page=='album')?(next<0?8:next~/11):page=='win'?min(world+1,8):world;
   }
   setState((){pose=0;excluded=null;page=dest;entry=note='';errors=hints=0;busy=false;showCode=false;});
 }
 void play(int i){
   index=i;
   go('room');
   trail=[0];lights=q['type']=='lamps'?q['board']:'';pulse();
   effect('click');
   order=List<String>.from(q['options']??[]);
   if(q['type']=='memory') reveal();
 }
 void reveal(){
   timer?.cancel();
   setState((){showCode=true;entry='';});
   timer=Timer(const Duration(seconds:5),()=>setState(()=>showCode=false));
 }
 Future<void> check(String value,{bool solved=false})async{
   if(busy||page!='room'||showCode)return;
   pose=0;
   if(value!=q['answer']&&!solved){
     pulse(1);effect('retry');
     setState((){errors++;entry='';note='Почти! Попробуй ещё. '+q['hints'][min(2,errors-1)];});
     return;
   }
   timer?.cancel();
   setState((){busy=true;award=solved?1:score(errors,hints);note=['Отлично!','Вот это смекалка!','Точно! Дай пять!'][index%3];});
   pulse(2);effect("click");
   Future<void>.delayed(const Duration(milliseconds:180),()=>effect("door"));
   Future<void>.delayed(const Duration(milliseconds:720),()=>effect("success"));
   final before=total~/9;
   try{
     if(!await store.setInt('room$index',max(award,stars(index)))){throw StateError('save');}
   }catch(_){
     if(mounted)setState((){busy=false;note='Не удалось сохранить. Попробуй ещё.';});
     return;
   }
   await Future<void>.delayed(const Duration(milliseconds:1550));
   if(!mounted)return;
   if(total~/9>before){go('sticker');}else{advance();}
 }
 void advance(){
   if(index==98){go('film');}else if(index%11==10){go('win');}else{play(index+1);}
 }
 Widget pad(void Function(String) submit)=>Column(children:[
   label(entry.isEmpty?'_':entry,30),
   for(final row in ['123','456','789','⌫0✓']) Padding(padding:const EdgeInsets.only(top:5),child:group([
     for(final k in row.split('')) SizedBox(width:76,child:btn(k,(){
       if(busy||showCode)return;
       pulse();effect('click');
       if(k=='✓'){if(entry.isNotEmpty)submit(entry);return;}
       setState((){
         if(k=='⌫'){if(entry.isNotEmpty)entry=entry.substring(0,entry.length-1);}
         else if(entry.length<4){entry+=k;}
       });
     },k=='✓'?mint:gold,26))
   ]))
 ]);
 bool get vibration=>store.getBool('vibration')??true;
 void pulse([int amount=0]){
   if(!vibration)return;
   if(amount==2){HapticFeedback.mediumImpact();}
   else if(amount==1){HapticFeedback.lightImpact();}
   else{HapticFeedback.selectionClick();}
 }
 List<int> trail=[0];
 String lights='';
 Widget board(){
   final mode=q['type'],data=q['board'];
   if(mode=='lamps'){
     return Column(children:[
       label('Меняются выбранная лампа и её соседи',17),
       const SizedBox(height:10),
       Row(children:[for(int i=0;i<5;i++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),child:FilledButton(
         key:ValueKey('lamp$i'),
         style:FilledButton.styleFrom(backgroundColor:lights[i]=='1'?gold:ink,minimumSize:const Size(0,66),padding:EdgeInsets.zero),
         onPressed:(){
           if(busy||entry.length>=q['answer'].length)return;
           pulse();effect('click');
           setState((){
             entry+='${i+1}';
             lights=List.generate(5,(k)=>(k-i).abs()>1?lights[k]:lights[k]=='1'?'0':'1').join();
           });
           if(entry.length==q['answer'].length){
             if(lights=='11111'){check(q['answer']);}else{check('');setState(()=>lights=data);}
           }
         },child:Column(mainAxisSize:MainAxisSize.min,children:[
           Icon(lights[i]=='1'?Icons.lightbulb:Icons.lightbulb_outline,color:lights[i]=='1'?ink:Colors.white,size:28),
           label('${i+1}',17,lights[i]=='1'?ink:Colors.white)
         ])))) ]),
       const SizedBox(height:8),btn('Сначала',(){if(!busy)setState((){lights=data;entry='';});},mint,16)
     ]);
   }
   final maze=mode=='maze';
   Widget tile(int i){
     final pos=trail.last;
     final allowed=!maze||data.contains(i);
     final here=maze&&pos==i;
     return SizedBox(width:68,height:61,child:FilledButton(
       key:ValueKey('tile$i'),style:FilledButton.styleFrom(padding:EdgeInsets.zero,
       disabledBackgroundColor:ink.withAlpha(225),backgroundColor:here?gold:maze&&trail.contains(i)?mint:const Color(0xffd5ecff),
       shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15))),
       onPressed:!allowed?null:(){
         if(busy)return;
         if(!maze){check('$i');return;}
         if(trail.last!=pos||here)return;
         if((pos%3-i%3).abs()+(pos~/3-i~/3).abs()!=1||trail.contains(i)){
           check('');return;
         }
         pulse();effect('click');
         setState((){trail.add(i);note='';});
         if(i==8)check(q['answer']);
       },child:AnimatedSwitcher(duration:const Duration(milliseconds:180),
       child:Text(!maze?data[i]:here?'🤖':i==8?'🔑':trail.contains(i)?'★':'·',key:ValueKey('$here-${trail.contains(i)}'),style:const TextStyle(fontSize:31,color:ink)))));
   }
   return Column(children:[
     if(maze)label('Нажимай соседние плитки. Назад — стрелкой.',16),
     for(int r=0;r<3;r++)Padding(padding:const EdgeInsets.only(top:6),child:group([for(int j=0;j<3;j++)tile(3*r+j)])),
     if(maze)Padding(padding:const EdgeInsets.only(top:5),child:btn('↶ Назад',trail.length>1?(){if(!busy&&trail.length>1)setState(()=>trail.removeLast());}:null,mint,16))
   ]);
 }
 Widget answers(){
   if(q['input']=='quest')return Quest(q,check,(){pulse();effect('click');},key:questKey,initial:questData);
   if(q.containsKey('board'))return board();
   if(showCode)return label(q['answer'],38);
   if(q['input']=='keypad')return pad(check);
   final opts=List<String>.from(q['options']);
   if(q['input']=='drag'){
     return Column(children:[
       label('Тяни за стрелки',18),
       for(int i=0;i<order.length;i++)
         DragTarget<String>(onAcceptWithDetails:(d)=>setState((){
           order.remove(d.data);order.insert(i,d.data);
         }),builder:(context,over,rejected){
            final v=order[i];
            Widget tile(Color c)=>Container(width:200,height:58,alignment:Alignment.center,
              margin:const EdgeInsets.all(2),decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(15)),child:label('↕   $v',28));
            return Draggable<String>(data:v,maxSimultaneousDrags:1,axis:Axis.vertical,
              feedback:Material(color:Colors.transparent,child:tile(gold)),
              child:tile(over.isEmpty?mint:gold));
         }),
       btn('Проверить',()=>check(order.join(' ')))
     ]);
   }
   return Column(children:[
     group([for(final o in opts)SizedBox(width:opts.length==3?74:125,
       child:AnimatedOpacity(opacity:excluded==o ? .24:1,duration:const Duration(milliseconds:370),
         child:btn(o,excluded==o?null:()=>check(o),gold,28)))]),
     if(opts.length==4&&gems>0)Padding(padding:const EdgeInsets.only(top:9),child:
       btn(excluded==null?'✦ Фонарь':'Фонарь светит',excluded!=null?null:(){
         pulse();effect('hint');
         setState(()=>excluded=opts.where((s)=>s!=q['answer']).elementAt(index%3));
       },mint,17))
   ]);
 }
 bool get sound=>store.getBool('sound')??true;
 Future<void> effect(String name)async{
   if(sound){
     try{await const MethodChannel('bip').invokeMethod<void>(name);}
     on MissingPluginException{return;}
     on PlatformException{return;}
   }
 }
 Widget bip(int mood,double width)=>GestureDetector(
   behavior:HitTestBehavior.opaque,
   onTap:(){pulse();effect('hint');setState(()=>pose=pose%5+1);},
   child:TweenAnimationBuilder<double>(
     key:ValueKey('$mood-$pose-$errors-$hints-$index'),duration:const Duration(milliseconds:520),
     curve:Curves.easeOutBack,tween:Tween(begin:0.1,end:1.0),builder:(context,v,child)=>Transform.scale(scale:v,child:child),
     child:hover(clock,0,figurine(4,pose==0||busy?mood:[0,8,5,6,4,3][pose],width))));
 Widget door(double height)=>TweenAnimationBuilder<double>(
   key:ValueKey(index),duration:const Duration(milliseconds:1350),
   tween:Tween(begin:0.0,end:busy?1.0:0.0),
   builder:(context,t,child)=>Container(width:double.infinity,
     height:height,
     decoration:enamel(),child:Stack(children:[
       Positioned.fill(child:Semantics(label:tr('Увеличить дверь'),button:true,child:GestureDetector(
         onTap:(){
           pulse();
           showDialog<void>(context:context,useSafeArea:false,builder:(ctx)=>Material(color:magicNight,
             child:Stack(children:[
               Positioned.fill(child:InteractiveViewer(minScale:1,maxScale:4,child:Center(
                 child:AspectRatio(aspectRatio:1,child:gateScene(index,0,clock,0))))),
               SafeArea(child:Padding(padding:const EdgeInsets.all(14),child:btn('‹ Назад',()=>Navigator.pop(ctx))))
             ])));
         },child:ExcludeSemantics(child:RepaintBoundary(child:gateScene(index,t,clock,award)))))),
       if(!busy&&!showCode)Positioned(left:6,top:5,child:gemButton()),
       if(friend>=0)Positioned(right:4,bottom:4,child:GestureDetector(onTap:celebrate,child:spirit(friend,84))),
       if(burst>0&&friend>=0)Positioned.fill(child:IgnorePointer(child:TweenAnimationBuilder<double>(
         key:ValueKey(burst),duration:const Duration(milliseconds:750),tween:Tween(begin:0.0,end:1.0),
         builder:(c,x,v)=>CustomPaint(painter:x<1?SparkBurst(x):null)))),
       Positioned(left:3,bottom:3,child:bip(busy?[3,7,4][index%3]:note.startsWith('Почти')?2:showCode?5:note.isNotEmpty?1:0,min(94.0,height-75))),
       const Positioned(right:10,top:10,child:IgnorePointer(child:CircleAvatar(radius:17,backgroundColor:magicNight,
         child:Icon(Icons.zoom_in_rounded,color:gold))))
     ])));
 List<Widget> room(double height)=>[
   Row(children:[btn('‹ Карта',()=>go('map'),Colors.white,17),Expanded(child:Column(children:[
     label(worlds[world],15,mint),label('Дверь ${index+1}',23,Colors.white)])),
     SizedBox(width:52,child:hover(clock,world,figurine(6,world,52)))]),
   door(height),
   TweenAnimationBuilder<double>(key:ValueKey(errors),duration:const Duration(milliseconds:350),
     tween:Tween(begin:0.0,end:1.0),builder:(context,t,child)=>Transform.translate(offset:Offset(errors==0?0:sin(t*pi*6)*8*(1-t),0),child:child),
     child:Container(decoration:enamel(light:true),child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
     label(q['prompt'],28),
     const SizedBox(height:12),answers(),
     if(q['type']=='memory'&&!showCode)btn('Ещё раз',reveal,mint),
   ])))),
   Container(key:messageKey,child:note.isEmpty?label(gems==0?'Коснись кристалла у двери!':'Бип рядом!',17,Colors.white):
     TweenAnimationBuilder<double>(key:ValueKey(note),duration:const Duration(milliseconds:310),curve:Curves.easeOutBack,
       tween:Tween(begin:.84,end:1.0),builder:(c,x,v)=>Transform.scale(scale:x,child:v),
       child:Container(decoration:enamel(),padding:const EdgeInsets.all(10),child:Row(children:[
         figurine(4,busy?7:note.startsWith('Почти')?2:1,54),
         Expanded(child:label(note,18,Colors.white))
       ])))),
   group([
     btn('Подсказка ${3-hints}',hints>=3?null:guide,mint,18),
     if(errors>=3)btn('Показать решение',()=>setState(()=>page='solution'),Colors.white,18)
   ])
 ];
 Widget roomView(BoxConstraints b){
   final width=min(410.0,b.maxWidth-16);
   final complex=q['input']=='quest'||q['input']=='drag'||q['input']=='keypad'||q['input']=='maze';
   final height=(b.maxHeight-(complex?555:note.isEmpty?440:520)).clamp(150.0,min(370.0,max(150.0,width))).toDouble();
   final parts=room(height);
   return Center(child:SizedBox(width:width,child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
     parts.first,
     const SizedBox(height:4),
     parts[1],
     const SizedBox(height:6),
     Flexible(child:FittedBox(fit:BoxFit.scaleDown,child:SizedBox(width:max(width,340.0),child:parts[2]))),
     const SizedBox(height:4),
     ConstrainedBox(constraints:BoxConstraints(maxHeight:b.maxHeight*.17),child:FittedBox(fit:BoxFit.scaleDown,
       child:SizedBox(width:width,child:parts[3]))),
     const SizedBox(height:4),
     FittedBox(fit:BoxFit.scaleDown,child:parts.last),
     const SizedBox(height:5)
   ])));
 }
 List<Widget> screen(){
   switch(page){
     case 'pets':return sanctuary();
     case 'settings':return [bip(4,126),crest('Настройки',36),
       btn(english?'Русский':'English',widget.toggle,gold),
       if(stars(98)>0)btn('Фильм про Бипа',(){index=98;go('film');},mint),
       if(total==0&&first==0)btn('Вернуться к двери 90',()=>go('resume90'),Colors.white,18),
       btn(sound?'Звук включён':'Звук выключен',(){setState((){store.setBool('sound',!sound);});},mint),
       btn(music?'Музыка включена':'Музыка выключена',(){setState((){store.setBool('music',!music);});soundtrack();},Colors.white),
       btn(vibration?'Вибрация включена':'Вибрация выключена',(){setState((){store.setBool('vibration',!vibration);});pulse(2);},mint),
       btn('Сбросить прогресс',()=>go('reset')),btn('Карта',()=>go('map'))];
     case 'reset':return [bip(2,118),label('Стереть все звёзды и наклейки?',28,Colors.white),
       btn('Отмена',()=>go('settings'),mint),btn('Да, стереть',()async{
         if(busy)return;
         setState(()=>busy=true);
         final keep=sound,keepMusic=music,keepPulse=vibration;
         await store.clear();
         await store.setBool('english',english);
         await store.setBool('sound',keep);
         await store.setBool('music',keepMusic);
         await store.setBool('vibration',keepPulse);
         index=0;
         if(mounted)go('map');
       })];
     case 'resume90':return [bip(1,110),label('Начать с двери 90 без старых звёзд?',24,Colors.white),
       btn('Отмена',()=>go('settings')),btn('Да, продолжить',(){
         store.setInt('first',89);play(89);
       },mint)];
     case 'solution':return [bip(1,112),label('Разберём вместе',27,Colors.white),label(q['explain'],28,Colors.white),
       btn('Понятно! +1 ⭐',(){page='room';check('',solved:true);})];
     case 'win':return [
       label(index==98?'Все 99 дверей открыты!':'Мир пройден!',31,Colors.white),
       label(worlds[world],23,gold),
       halo(ClipRRect(borderRadius:BorderRadius.circular(26),child:SizedBox.square(dimension:166,
         child:Stack(children:[Positioned(left:-347,top:-519,width:516,height:688,
           child:Image.asset('assets/gates/$world.webp',fit:BoxFit.fill))]))),244),
       label(index==98?'Артём, ты прошёл все девять миров!':'Впереди — ${worlds[world+1]}!',21,Colors.white),
       bip(3,84),if(index==98)btn('Фильм про Бипа',()=>go('film'),mint),btn('Карта',()=>go('map'))];
     case 'sticker':return [crest('Новая наклейка!',32),showcase(total~/9-1),label(names[total~/9-1],26,Colors.white),btn('Дальше',advance)];
     case 'album':return gallery();
     case 'zoom':return [crest(names[selected],36),showcase(selected),label('Коснись ещё раз!',19,Colors.white),btn('В альбом',()=>go('album'))];
     case 'map':
       final next=nextDoor;
       final available=(next<0?99:next)-region*11;
       return [
         Container(padding:const EdgeInsets.all(8),decoration:enamel(),
           child:Row(children:[
             btn('⌂',()=>go('start'),const Color(0xff9edbff),28),
             const SizedBox(width:7),Expanded(child:btn('Альбом',()=>go('album'),mint,16)),
             const SizedBox(width:7),Expanded(child:Container(height:58,alignment:Alignment.center,
               decoration:BoxDecoration(color:gold,borderRadius:BorderRadius.circular(18)),
               child:FittedBox(child:label('$total ★',19)))),
             const SizedBox(width:7),btn('⚙',()=>go('settings'),const Color(0xffffb1d5),25)
           ])),
         Row(children:[
           btn('‹',region>0?(){pulse();setState(()=>region--);}:null,tint(region),31),
           Expanded(child:Column(children:[
             label('МИР ${region+1}  /  9',14,mint),
             AnimatedSwitcher(duration:const Duration(milliseconds:300),child:Text(tr(worlds[region]),
               key:ValueKey(region),textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)))
           ])),
           btn('›',region<8?(){pulse();setState(()=>region++);}:null,tint(region),31)
         ]),
         ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(
           minHeight:7,value:List.generate(11,(j)=>stars(region*11+j)).where((v)=>v>0).length/11,
           color:tint(region),backgroundColor:Colors.white24)),
         SizedBox(width:double.infinity,child:btn(next<0?'Все двери открыты!':'Продолжить • ${next+1}',()=>play(max(0,next)),gold,21)),
         LayoutBuilder(builder:(context,bounds){
           final size=Size(bounds.maxWidth,449);
           final scores=List.generate(11,(j)=>stars(region*11+j));
           return SizedBox.fromSize(size:size,child:Stack(children:[
             Positioned.fill(child:ExcludeSemantics(child:RepaintBoundary(child:AnimatedBuilder(animation:clock,builder:(context,child)=>CustomPaint(painter:RouteScene(region,clock.value,scores,available)))))),
             for(int j=0;j<11;j++)Positioned.fromRect(rect:Rect.fromCenter(center:node(size,j,0),width:min(78.0,size.width*.26),height:85),
               child:Semantics(container:true,button:true,label:tr('Комната ${region*11+j+1}'),enabled:j<=available,
                 child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:j<=available?()=>play(region*11+j):null)))
           ]));
         }),
       ];
     default:return [];
   }
 }
 @override
 Widget build(BuildContext context)=>PopScope(canPop:page=='start',
   onPopInvokedWithResult:(didPop,result){if(!didPop&&!busy&&page!='intro')go(page=='map'||page=='pets'?'start':page=='zoom'?'album':'map');},
   child:Scaffold(backgroundColor:magicNight,body:Stack(children:[
     Positioned.fill(child:Image.asset('assets/magic/5.webp',fit:BoxFit.cover,excludeFromSemantics:true)),
     if(page!='intro'&&page!='start')Positioned.fill(child:ColoredBox(color:magicNight.withAlpha(163))),
     Positioned.fill(child:ExcludeSemantics(child:RepaintBoundary(child:AnimatedBuilder(animation:clock,builder:(context,child)=>
       CustomPaint(painter:Atmosphere(clock.value,page=='room'?world:page=='map'?region:7)))))),
     SafeArea(child:IgnorePointer(ignoring:busy,child:LayoutBuilder(builder:(context,bounds)=>
       page=='start'||page=='intro'?front(bounds):
       page=='film'?BipFilm(()=>go('win'),effect,key:filmKey,start:filmStart):
       page=='room'?roomView(bounds):
       page=='map'?Center(child:FittedBox(fit:BoxFit.scaleDown,child:SizedBox(width:min(406.0,bounds.maxWidth-16),
         child:Column(mainAxisSize:MainAxisSize.min,children:[
           for(final item in screen())Padding(padding:const EdgeInsets.symmetric(vertical:4),child:item)
         ])))):
       SingleChildScrollView(key:page=='album'?const PageStorageKey('album'):ValueKey('$page$index'),child:ConstrainedBox(constraints:BoxConstraints(minHeight:bounds.maxHeight),
         child:Center(child:TweenAnimationBuilder<double>(
           duration:const Duration(milliseconds:330),curve:Curves.easeOutCubic,tween:Tween(begin:0.0,end:1.0),
           builder:(context,v,body)=>Transform.translate(offset:Offset(0,18*(1-v)),child:body),
           child:Container(width:420,padding:const EdgeInsets.all(12),child:Column(mainAxisSize:MainAxisSize.min,children:[
             for(final item in screen())Padding(padding:const EdgeInsets.symmetric(vertical:5),child:item)
           ]))))))))),
   ])));
}
