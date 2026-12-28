part of 'main.dart';

class BipFilm extends StatefulWidget {
 final VoidCallback done;
 final ValueChanged<String> sound;
 final double start;
 const BipFilm(this.done,this.sound,{super.key,this.start=0});
 @override
 State<BipFilm> createState()=>_Film();
}

class _Film extends State<BipFilm> with SingleTickerProviderStateMixin,WidgetsBindingObserver{
 late final AnimationController time;
 bool paused=false;
 int last=-1;
 @override
 void initState(){
   super.initState();
   WidgetsBinding.instance.addObserver(this);
   time=AnimationController(vsync:this,duration:const Duration(seconds:30),value:widget.start);
   time.addListener((){
     final scene=(time.value*6).floor();
     if(last!=scene&&scene<6){
       last=scene;
       widget.sound(['door','hint','click','hint','success','success'][scene]);
     }
   });
   time.addStatusListener((s){if(s==AnimationStatus.completed&&mounted)widget.done();});
   time.forward();
 }
 @override
 void didChangeAppLifecycleState(AppLifecycleState state){
   if(state!=AppLifecycleState.resumed){time.stop();}
   else if(!paused){time.forward();}
 }
 @override
 void dispose(){WidgetsBinding.instance.removeObserver(this);time.dispose();super.dispose();}
 @override
 Widget build(BuildContext context)=>LayoutBuilder(builder:(c,b)=>AnimatedBuilder(animation:time,builder:(c,v){
   final t=time.value*30,w=b.maxWidth,h=b.maxHeight;
   final scene=min(5,t~/5);
   final captions=english?[
     'Beyond door 99, Bip found a sky with one missing star.',
     'A tiny light had fallen asleep at his feet.',
     'Bip shared the last spark from his antenna.',
     'Nine guardians flew in to help carry the light home.',
     'Up it went! The stars drew a heart above the castle.',
     '“We did it, Artyom!” A hug from Bip and Dad.'
   ]:[
     'За дверью №99 Бип заметил, что с неба пропала звезда.',
     'А вот и она! Крошка уснула у самых его ног.',
     'Бип отдал ей последнюю искорку из своей антенны.',
     'Девять хранителей прилетели помочь звёздочке вернуться домой.',
     'Взлетела! Звёзды сложились в сердце над замком.',
     '«Артём, мы справились!» Обнимаем тебя. Бип и папа.'
   ];
   double step(double start,double length)=>Curves.easeInOut.transform(((t-start)/length).clamp(0.0,1.0).toDouble());
   final rise=step(16,6),lift=step(10,4);
   final robot=Offset(w*(.48-.23*step(3,3)+.25*step(22,4)),h*.68+6*sin(3*t)-h*.27*step(14,5)*(1-step(21,3)));
   final star=Offset(w*(.64-.14*rise)+sin(4*t)*18*rise*(1-rise),h*(.74-.18*lift-.31*rise)+4*sin(t*4));
   Widget at(Offset p,double size,Widget child)=>Positioned(left:p.dx-size/2,top:p.dy-size/2,width:size,height:size,child:child);
   final r=w*(.38+.12*step(24,2));
   final z=w*(.13+.14*lift-.11*rise);
   return Stack(fit:StackFit.expand,children:[
     ExcludeSemantics(child:Stack(fit:StackFit.expand,children:[
       Transform.scale(scale:1.13-.12*step(0,25),child:Image.asset('assets/magic/7.webp',fit:BoxFit.cover)),
       CustomPaint(painter:NightSky(t,star,robot)),
       if(t>=15)for(int i=0;i<9;i++)
         at(star+Offset(w*.35*cos(t*.85+2*pi*i/9),w*.32*sin(t*.85+2*pi*i/9))*(2.5-1.5*step(15,2)),
           w*.16*step(15,1)*(1-.99*step(21,2)),figurine(6,i,w*.16*step(15,1)*(1-.99*step(21,2)))),
       if(t>3)at(star,z,Opacity(opacity:.42+.58*lift,child:Transform.rotate(angle:.23*sin(4*t),child:figurine(1,3,z)))),
       at(robot,r,Transform.rotate(angle:.06*sin(t*3)+.26*step(5,2)*(1-lift),
         child:figurine(4,[5,2,4,3,7,6][scene],r))),
       if(t<3)for(final side in [-1,1])Positioned(top:0,bottom:0,left:side<0?-w*.5*step(0,3):w*(.5+.5*step(0,3)),width:w/2,
         child:Container(decoration:BoxDecoration(gradient:const LinearGradient(colors:[magicNight,Color(0xff4630aa),magicNight]),border:Border.all(color:gold,width:5)),
           child:const Icon(Icons.auto_awesome,color:gold,size:46)))
     ])),
     Positioned(left:12,right:12,bottom:12,child:Container(decoration:enamel(),padding:const EdgeInsets.all(12),
       child:AnimatedSwitcher(duration:const Duration(milliseconds:350),child:KeyedSubtree(key:ValueKey(scene),child:label(captions[scene],19,Colors.white))))),
     Positioned(left:10,right:10,top:8,child:Row(children:[
       Expanded(child:btn(paused?'Продолжить':'На паузу',(){
         setState(()=>paused=!paused);
         if(paused){time.stop();}else{time.forward();}
       },mint,16)),const SizedBox(width:8),Expanded(child:btn('Пропустить',widget.done,gold,16))
     ]))
   ]);
 }));
}

class NightSky extends CustomPainter{
 final double t;
 final Offset star,robot;
 NightSky(this.t,this.star,this.robot);
 @override
 void paint(Canvas c,Size s){
   final p=Paint();
   for(int i=0;i<62;i++){
     c.drawCircle(Offset((i*73.1)%s.width,s.height*(.11+.45*((i*.372)%1))),1.4+sin(i+3*t),p..color=Colors.white70);
   }
   if(t>10&&t<15){
     for(int i=0;i<14;i++){
       final u=(t*.9+i/14)%1;
       final a=Offset.lerp(robot-Offset(0,s.width*.17),star,u)!;
       c.drawCircle(a-Offset(0,65*sin(pi*u)),2+3*u,p..color=gold);
     }
   }
   if(t>=20){
     final n=min(100,((t-20)*24).floor());
     for(int i=0;i<n;i++){
       final a=i*pi/50;
       final point=Offset(16*pow(sin(a),3).toDouble(),-13*cos(a)+5*cos(2*a)+2*cos(3*a)+cos(4*a));
       c.drawCircle(Offset(s.width/2,s.height*.32)+point*(s.width*.021),2.6+sin(t*4+i),p..color=i%3==0?Colors.white:gold);
     }
   }
 }
 @override
 bool shouldRepaint(NightSky old)=>old.t!=t;
}
