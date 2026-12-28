part of 'main.dart';

const spirits=['Облачко','Листик','Аметист','Капелька','Искорка','Пружинка','Снежок','Лучик','Радуга'];
const runes=['★','◆','●','▲','☾','♥'];

extension Guardians on _Home {
 int jewels(int w)=>List.generate(11,(i)=>store.getBool('gem${11*w+i}')==true?1:0).reduce((a,b)=>a+b);
 int get gems=>List.generate(9,jewels).reduce((a,b)=>a+b);
 int get friend=>store.getInt('friend')??-1;
 bool get found=>store.getBool('gem$index')==true;
 Widget spirit(int w,double size){
   final n=jewels(w);
   final pet=hover(clock,w,figurine(6,w,n>=6?size*.72:size*.94));
   return SizedBox.square(dimension:size,child:Stack(alignment:Alignment.center,children:[
     if(n>=6)halo(pet,size) else pet,
     if(n>=9)const Positioned(top:0,child:Icon(Icons.workspace_premium,color:gold,size:30))
   ]));
 }
 List<Widget> sanctuary()=>[
   btn('‹ Меню',()=>go('start')),crest('Хранители',35),
   label('Нажми на сияющий кристалл у двери и собери узор. В каждой комнате спрятан один кристалл.',18,Colors.white),
   label('Первый кристалл зажигает фонарь. В задачах с четырьмя ответами он убирает один неверный вариант.',17,mint),
   label('В каждом мире за 3 кристалла проснётся друг, за 6 появится сияние, за 9 — орден.',17,Colors.white),
   for(int w=0;w<9;w++)Container(padding:const EdgeInsets.all(9),decoration:enamel(),child:Row(children:[
     Opacity(opacity:jewels(w)>=3?1:.55,child:spirit(w,105)),
     Expanded(child:Column(children:[
       label(worlds[w],15,mint),label('${spirits[w]}  ${jewels(w)}/11',18,gold),
       if(jewels(w)>=3)btn(friend==w?'Отдыхать':'Взять с собой',()=>adopt(w),mint,16)
       else label('Нужно ещё ${3-jewels(w)} ♦',17,Colors.white)
     ]))
   ]))
 ];
 Widget gemButton()=>Semantics(button:true,label:tr('Руны хранителя'),child:GestureDetector(
   key:const ValueKey('gem'),behavior:HitTestBehavior.opaque,onTap:openRunes,
   child:Container(width:67,height:66,decoration:enamel(radius:20),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
     hover(clock,index,Icon(found?Icons.verified:Icons.diamond_rounded,color:found?mint:gold,size:34)),
     label('${jewels(world)}/11',13,Colors.white)
   ]))));
}

class RuneGame extends StatefulWidget {
 final int room;
 final bool collected;
 final VoidCallback tick;
 final Future<String> Function() reward;
 const RuneGame(this.room,this.collected,this.tick,this.reward,{super.key});
 @override
 State<RuneGame> createState()=>_RuneGame();
}

class _RuneGame extends State<RuneGame>{
 late final List<int> tiles;
 late final List<int> pattern;
 int get variant=>widget.room%3;
 List<int> get shown=>variant==1?pattern.reversed.toList():pattern;
 String get instruction=>['Нажимай слева направо','Читай справа налево','Начни со второго знака. Первый нажми в конце.'][variant];
 List<int> get strip=>variant==2?[pattern.last,...pattern.take(pattern.length-1)]:shown;
 int get current=>variant==1?pattern.length-1-step:variant==2?(step+1)%pattern.length:step;
 int step=0;
 bool missed=false,saving=false;
 String prize='';
 @override
 void initState(){
   super.initState();
   final r=Random(139+widget.room);
   tiles=List.generate(6,(i)=>i)..shuffle(r);
   pattern=(List.of(tiles)..shuffle(r)).take(3+widget.room~/33).toList();
 }
 Future<void> tap(int v)async{
   if(saving||step==pattern.length)return;
   widget.tick();
   setState((){
     missed=pattern[step]!=v;
     if(!missed)step++;
     saving=step==pattern.length;
   });
   if(saving){
     final result=await widget.reward();
     if(mounted)setState((){prize=result;saving=false;});
   }
 }
 @override
 Widget build(BuildContext context)=>PopScope(canPop:!saving,child:Dialog(
   backgroundColor:Colors.transparent,insetPadding:const EdgeInsets.all(14),
   child:Container(decoration:enamel(),padding:const EdgeInsets.all(14),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
     crest(spirits[widget.room~/11],30),
     TweenAnimationBuilder<double>(duration:const Duration(milliseconds:390),curve:Curves.easeOutBack,
       key:ValueKey(step),tween:Tween(begin:.72,end:1.0),builder:(c,v,a)=>Transform.scale(scale:v,child:a),
       child:figurine(6,widget.room~/11,108)),
     if(prize!='')...[
       TweenAnimationBuilder<double>(duration:const Duration(milliseconds:900),tween:Tween(begin:0.0,end:1.0),
         builder:(c,v,a)=>CustomPaint(foregroundPainter:v<1?SparkBurst(v):null,child:a),child:label(prize,21,gold))
     ]else ...[
       label(missed?'Посмотри на золотой знак':instruction,18,Colors.white),
       if(widget.collected)label('Кристалл уже твой. Сыграем ещё?',15,mint),
       FittedBox(child:Row(mainAxisSize:MainAxisSize.min,children:[
         for(int i=0;i<pattern.length;i++)AnimatedScale(scale:i==current?1.18:.86,duration:const Duration(milliseconds:210),
           child:Padding(padding:const EdgeInsets.all(7),child:label(pattern.indexOf(strip[i])<step?'✓':runes[strip[i]],31,pattern.indexOf(strip[i])<step?mint:i==current?gold:Colors.white)))
       ])),
       for(int r=0;r<2;r++)Padding(padding:const EdgeInsets.only(top:8),child:group([
         for(final n in tiles.skip(r*3).take(3))btn(runes[n],()=>tap(n),const Color(0xffffebbc),28)
       ]))
     ],
     const SizedBox(height:12),btn('К двери',saving?null:()=>Navigator.pop(context),mint,18)
   ])))));
}
