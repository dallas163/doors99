part of 'main.dart';

Widget figurine(int sheet, int slot, double side) => SizedBox.square(
  dimension: side,
  child: Stack(clipBehavior: Clip.hardEdge, children: [
    Positioned(
      left: -(slot % 3) * side,
      top: -(slot ~/ 3) * side,
      width: side * 3, height: side * 3,
      child: Image.asset('assets/magic/$sheet.webp', fit: BoxFit.fill,
        excludeFromSemantics: true, gaplessPlayback: true),
    ),
  ]),
);

Widget collectible(int i, double size) {
  final set = min(3, i ~/ 8);
  return figurine(set, i - set * 8, size);
}

Widget hover(Animation<double> clock, int seed, Widget art) =>
  ExcludeSemantics(child: RepaintBoundary(child: AnimatedBuilder(
    animation: clock, child: art, builder: (_, child) {
      final wave = clock.value * pi * 4 + seed * 1.8;
      return Transform.translate(offset: Offset(0, 3 * sin(wave)),
        child: Transform(alignment: Alignment.center,
          transform: Matrix4.identity()..setEntry(3,2,.001)..rotateY(.24*cos(wave))..rotateZ(.048*sin(wave)),
          child: child));
    })));

const magicNight = Color(0xff242060);
BoxDecoration enamel({bool light = false, double radius = 26}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: light ? const [Colors.white,Color(0xfffff1cd)] :
    const [Color(0xf35044ae), Color(0xf71c205c)]),
  border: Border.all(color: const Color(0xffffda74),width: 2.5),
  boxShadow: const [BoxShadow(color: Color(0x80200056), offset: Offset(0,4), blurRadius: 4)],
);

const names = [
 'Динозаврик','Тираннозавр','Трицератопс','Малыш в яйце','Стегозавр','Крокодил','Дракон','Птеродактиль',
 'Ракета','Месяц','Земля','Звёздочка','Комета','Летающая тарелка','Спутник','Солнце',
 'Робот','Шестерёнка','Механик','Батарейка','Лампочка','Антенна','Магнит','Паучок',
 'Щенок','Котёнок','Тигрёнок','Лягушонок','Кролик','Обезьянка','Медвежонок','Панда','Коала',
];

extension Gallery on _Home {
 Widget showcase(int i) => GestureDetector(
   key:ValueKey('show$i'),behavior:HitTestBehavior.opaque,
   onTap:celebrate,
   child:TweenAnimationBuilder<double>(
     key:ValueKey(burst),duration:const Duration(milliseconds:960),tween:Tween(begin:0.0,end:1.0),
     child:halo(hover(clock,i,collectible(i,218)),270),
     builder:(c,x,v)=>CustomPaint(foregroundPainter:x<1?SparkBurst(x):null,
       child:Transform.scale(scale:.53+.47*Curves.elasticOut.transform(x),
         child:Transform.rotate(angle:sin(2*pi*x)*(1-x)*.65,child:v)))));

 List<Widget> gallery()=>[
   Row(children:[btn('‹ Карта',()=>go('map'),gold,16),
     Expanded(child:label('Альбом • ${total~/9} из 33',20,Colors.white))]),
   label(total==297?'Коллекция собрана!':'До новой наклейки ещё ${9-total%9} ★',18,gold),
   for(int j=0;j<4;j++)...[
     label(['Динозавры','Космос','Роботы','Животные'][j],24,Colors.white),
     LayoutBuilder(builder:(c,b){
       final side=(b.maxWidth-10)/2;
       return group([for(int i=j*8;i<(j==3?33:j*8+8);i++)
         Semantics(button:true,label:tr(i<total~/9?names[i]:'Откроется за ${(i+1)*9} звёзд'),
           child:GestureDetector(key:ValueKey('sticker$i'),onTap:()=>inspect(i),
             child:Container(width:side,height:side,decoration:enamel(light:i<total~/9),
               alignment:Alignment.center,
               child:i<total~/9?hover(clock,i,collectible(i,side*.88)):
                 Column(mainAxisSize:MainAxisSize.min,children:[
                   Icon(Icons.lock_rounded,color:gold,size:side*.31),
                   label('${(i+1)*9} ★',18,Colors.white)
                 ]))))
       ]);
     })
   ]
 ];
}

Widget crest(String title,double size)=>FittedBox(fit:BoxFit.scaleDown,child:Text(tr(title),
  style:TextStyle(fontSize:size,height:1.1,fontWeight:FontWeight.w900,
    color:const Color(0xffffe578),shadows:const [
      Shadow(color:Color(0xffaf5011),offset:Offset(0,3)),
      Shadow(color:magicNight,offset:Offset(0,5),blurRadius:3),
      Shadow(color:magicNight,blurRadius:12)
    ])));
