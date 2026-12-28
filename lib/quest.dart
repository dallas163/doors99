part of 'main.dart';

class Quest extends StatefulWidget {
 final Level data;
 final ValueChanged<String> submit;
 final VoidCallback tick;
 final Level? initial;
 const Quest(this.data,this.submit,this.tick,{super.key,this.initial});
 @override
 State<Quest> createState()=>_Quest();
}

class _Quest extends State<Quest>{
 Level get q=>widget.data;
 String get mode=>q['type'];
 String get goal=>q['answer'];
 List get raw=>q['board'] is String?(q['board'] as String).split(''):q['board'];
 late List<String> cells;
 final List<int> taps=[];
 final Set<int> marked={};
 int pick=-1,flash=-1,bot=0,epoch=0;
 bool playing=false;
 Timer? timer;
 @override
 void initState(){
   super.initState();
   reset();
   final d=widget.initial;
   if(d==null)return;
   cells=List<String>.from(d['cells']);
   taps..clear()..addAll(List<int>.from(d['taps']));
   marked.addAll(List<int>.from(d['marked']));
   pick=d['pick'];bot=d['bot'];
   if(mode=='echo'&&d['playing']==false){timer?.cancel();playing=false;flash=-1;}
 }
 Level snapshot()=>{'cells':cells,'taps':taps,'marked':marked.toList(),'pick':pick,'bot':bot,'playing':playing};
 @override
 void dispose(){timer?.cancel();super.dispose();}
 void reset(){
   epoch++;
   timer?.cancel();
   taps.clear();marked.clear();pick=flash=-1;bot=0;playing=false;
   cells=raw.map<String>((e)=>e.toString()).toList();
   if(mode=='line')taps.add(q['start']);
   if(mode=='echo')demo();
 }
 void demo(){
   playing=true;
   int n=0;
   timer=Timer.periodic(const Duration(milliseconds:365),(t){
     if(!mounted){t.cancel();return;}
     setState((){
       if(n>=raw.length*2){flash=-1;playing=false;t.cancel();}
       else{flash=n.isEven?raw[n~/2]:-1;if(flash>=0)widget.tick();n++;}
     });
   });
 }
 int get weight=>marked.fold<int>(0,(sum,i)=>sum+int.parse(cells[i]));
 bool near(int i,int j)=>(i%3-j%3).abs()+(i~/3-j~/3).abs()==1;
 void swap(int a,int b){final val=cells[a];cells[a]=cells[b];cells[b]=val;}
 void rotate(int i)=>cells[i]=((int.parse(cells[i])+1)%4).toString();
 void tap(int i){
   if(playing)return;
   widget.tick();
   setState((){
     switch(mode){
       case 'pairs':
         if(marked.contains(i)||pick==i)return;
         if(pick<0){pick=i;return;}
         if(cells[i]==cells[pick]){marked.addAll([i,pick]);pick=-1;}
         else{
           flash=i;playing=true;
           timer=Timer(const Duration(milliseconds:720),(){
             if(mounted)setState((){flash=pick=-1;playing=false;});
           });
         }
         break;
       case 'word':
         if(!taps.contains(i))taps.add(i);
         break;
       case 'slide':
         final hole=cells.indexOf('0');
         if(near(hole,i))swap(hole,i);
         break;
       case 'swap':
         if(pick<0){pick=i;}else{swap(pick,i);pick=-1;}
         break;
       case 'line':
         if(taps.length>1&&taps[taps.length-2]==i){taps.removeLast();}
         else if(!taps.contains(i)&&near(taps.last,i)&&raw.contains(i)) {taps.add(i);}
         break;
       case 'program':
       case 'vault':
       case 'echo':
         if(taps.length<goal.length)taps.add(i);
         break;
       case 'mosaic':
         if((q['holes'] as List).contains(i))cells[i]=((int.parse(cells[i])+1)%3).toString();
         break;
       case 'arrows':rotate(i);break;
       case 'cogs':rotate(i);if(i<2)rotate(i+1);break;
       case 'dial':
         cells[i]=i==0?(int.parse(cells[i])%12+1).toString():((int.parse(cells[i])+5)%60).toString();
         break;
       default:if(!marked.add(i))marked.remove(i);
     }
   });
 }
 String get value{
   switch(mode){
     case 'pairs':return List.generate(cells.length,(i)=>marked.contains(i)?'1':'0').join();
     case 'word':return taps.map((i)=>cells[i]).join();
     case 'line':
     case 'echo':return taps.join();
     case 'balance':return '$weight';
     case 'program':return taps.map((i)=>'↑→↓←'[i]).join();
     case 'vault':return taps.map((i)=>i+1).join();
     case 'dial':return cells.join(':');
     case 'pixels':
     case 'mirrorart':return List.generate(9,(i)=>marked.contains(i)?'1':'0').join();
     default:return cells.join();
   }
 }
 Future<void> verify()async{
   if(playing)return;
   if(mode=='program'){
     final stamp=epoch;
     setState((){playing=true;bot=0;});
     final seen={0};
     for(final i in taps.toList()){
       await Future<void>.delayed(const Duration(milliseconds:280));
       if(!mounted||epoch!=stamp)return;
       final next=bot+[-3,1,3,-1][i];
       if(!near(next,bot)||!raw.contains(next)||!seen.add(next))break;
       widget.tick();
       setState(()=>bot=next);
     }
     if(!mounted||epoch!=stamp)return;
     setState(()=>playing=false);
   }
   if(mode=='program'&&bot!=raw.last){widget.submit('');return;}
   widget.submit(value);
 }
 Widget keyTile(int i,String s,{bool on=false,bool fixed=false,double width=60,Widget? art}){
   return Semantics(label:tr('Плитка ${i+1}'),child:GestureDetector(
     key:ValueKey('move$i'),onTap:fixed||playing?null:()=>tap(i),
     child:AnimatedContainer(duration:const Duration(milliseconds:155),width:width,height:56,
       alignment:Alignment.center,
       decoration:BoxDecoration(
         color:fixed?ink:on?gold:const Color(0xffc7efff),
         borderRadius:BorderRadius.circular(14),
         boxShadow:[BoxShadow(offset:const Offset(0,3),color:on?const Color(0xffd68227):const Color(0xff679dce))]),
       child:art??AnimatedSwitcher(duration:const Duration(milliseconds:150),
         transitionBuilder:(child,a)=>ScaleTransition(scale:a,child:child),
         child:Text(tr(s),key:ValueKey(s),style:TextStyle(fontSize:s.length>4?17:25,fontWeight:FontWeight.w900,color:fixed?Colors.white:ink))))));
 }
 Widget grid(int n,int cols,Widget Function(int) make)=>Column(children:[
   for(int row=0;row*cols<n;row++) Padding(padding:const EdgeInsets.only(bottom:8),child:group([
     for(int i=row*cols;i<min(n,(row+1)*cols);i++)make(i)
   ]))
 ]);
 String get progressText{
   switch(mode){
     case 'pairs':return 'Найдено пар: ${marked.length~/2} из ${cells.length~/2}';
     case 'line':return 'Путь: ${taps.length} из ${raw.length}';
     case 'program':return playing?'Бип выполняет команды':'Команды: ${taps.length} из ${goal.length}';
     case 'mosaic':return 'Светлые клетки можно менять';
     default:return '';
   }
 }
 Widget get board{
   switch(mode){
     case 'pairs':
       return grid(cells.length,cells.length==6?3:4,(i){
         final up=marked.contains(i)||i==pick||i==flash;
         return keyTile(i,up?cells[i]:'?',on:up);
       });
     case 'slide':
       return SizedBox(width:198,height:130,child:Stack(children:[
         for(final n in ['1','2','3','4','5'])
           AnimatedPositioned(key:ValueKey('number$n'),duration:const Duration(milliseconds:170),curve:Curves.easeOut,
             left:(cells.indexOf(n)%3)*68.0,top:(cells.indexOf(n)~/3)*64.0,
             child:keyTile(cells.indexOf(n),n,on:cells.indexOf(n)==int.parse(n)-1))
       ]));
     case 'word':
     case 'vault':
       return Column(children:[label(value.padRight(goal.length,'_').split('').join(' '),24),const SizedBox(height:8),
         grid(mode=='word'?cells.length:5,mode=='word'?4:3,(i)=>keyTile(i,mode=='word'?cells[i]:'${i+1}',on:taps.contains(i)))]);
     case 'balance':
       return Column(children:[
         TweenAnimationBuilder<double>(tween:Tween(end:(weight-int.parse(goal)).clamp(-8,8)/35),duration:const Duration(milliseconds:310),
           builder:(c,x,v)=>Transform.rotate(angle:-x,child:v),
           child:Container(width:218,padding:const EdgeInsets.symmetric(vertical:6),decoration:BoxDecoration(border:Border(bottom:BorderSide(width:5,color:ink))),
             child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Flexible(child:FittedBox(fit:BoxFit.scaleDown,child:label('$weight кг',19))),const SizedBox(width:12),Flexible(child:FittedBox(fit:BoxFit.scaleDown,child:label('$goal кг',19)))]))),
         label('▲',20),grid(cells.length,3,(i)=>keyTile(i,cells[i],on:marked.contains(i)))]);
     case 'line':
     case 'program':
       final plan=mode=='program';
       return Column(children:[
         grid(9,3,(i){
           final allowed=raw.contains(i),at=plan?bot:taps.last;
           final end=plan?raw.last:q['end'];
           final s=!allowed?'':at==i?'🤖':i==end?'🏁':!plan&&taps.contains(i)?'✓':'✦';
           if(plan)return AnimatedContainer(duration:const Duration(milliseconds:160),width:46,height:39,alignment:Alignment.center,
             decoration:BoxDecoration(borderRadius:BorderRadius.circular(10),color:!allowed?ink:at==i?gold:mint),child:label(s,20));
           return keyTile(i,s,fixed:!allowed,on:taps.contains(i));
         }),
         if(plan)...[label(value.isEmpty?'···':value),group([for(int i=0;i<4;i++)keyTile(i,'↑→↓←'[i])])]
       ]);
     case 'mirrorart':
     case 'pixels':
       final pixel=mode=='pixels';
       return Column(children:[
         if(!pixel)for(int j=0;j<3;j++)label(cells.sublist(j*3,j*3+3).map((x)=>x=='1'?'■':'□').join(' '),20),
         if(pixel)Row(mainAxisSize:MainAxisSize.min,children:[const SizedBox(width:32),for(int j=3;j<6;j++)SizedBox(width:68,child:label(cells[j]))]),
         for(int j=0;j<3;j++) Padding(padding:const EdgeInsets.only(top:7),child:group([
           if(pixel)SizedBox(width:24,height:56,child:Center(child:label(cells[j]))),
           for(int i=j*3;i<j*3+3;i++)keyTile(i,marked.contains(i)?'■':'',on:marked.contains(i))
         ]))
       ]);
     case 'swap':return Column(children:[label(goal,25),const SizedBox(height:8),grid(6,3,(i)=>keyTile(i,cells[i],on:i==pick))]);
     case 'mosaic':return grid(9,3,(i)=>keyTile(i,q['pieces'][int.parse(cells[i])],fixed:!(q['holes'] as List).contains(i)));
     case 'echo':return Column(children:[
       label(playing?'Смотри внимательно':taps.isEmpty?'Твой ход':taps.map((i)=>i+1).join(' · '),19),
       const SizedBox(height:8),grid(4,2,(i)=>keyTile(i,'${i+1}',on:flash==i||(!playing&&taps.isNotEmpty&&taps.last==i),width:85))]);
     case 'dial':return Column(children:[
       CustomPaint(size:const Size(124,124),painter:DialFace(int.parse(cells[0]),int.parse(cells[1]))),
       const SizedBox(height:10),group([keyTile(0,'+1 ч',width:95),keyTile(1,'+5 мин',width:95)])]);
     default:return grid(cells.length,3,(i)=>keyTile(i,'',art:AnimatedRotation(
       turns:int.parse(cells[i])/4,duration:const Duration(milliseconds:220),child:const Icon(Icons.arrow_upward_rounded,color:ink,size:34))));
   }
 }
 @override
 Widget build(BuildContext context)=>Column(children:[
   label(q['rule'],17),const SizedBox(height:10),board,const SizedBox(height:12),
   if(progressText.isNotEmpty)Padding(padding:const EdgeInsets.only(bottom:8),child:label(progressText,15)),
   group([btn('↻',(){setState(reset);},const Color(0xffffd9d4)),
     if(['program','vault','word','echo'].contains(mode))btn('⌫',playing||taps.isEmpty?null:(){if(taps.isNotEmpty)setState(()=>taps.removeLast());},gold),
     btn(mode=='program'?'Запуск':'Проверить',playing?null:verify,mint,18)])
 ]);
}

class DialFace extends CustomPainter{
 final int h,m;
 DialFace(this.h,this.m);
 @override
 void paint(Canvas c,Size s){
   final center=s.center(Offset.zero);
   c.drawCircle(center,62,Paint()..color=ink);
   Offset end(double turn,double r)=>center+Offset(sin(turn*2*pi),-cos(turn*2*pi))*r;
   for(int i=1;i<=12;i++){words(c,'$i',end(i/12,51),13,Colors.white);}
   c.drawLine(center,end((h+m/60)/12,27),Paint()..color=gold..strokeWidth=6..strokeCap=StrokeCap.round);
   c.drawLine(center,end(m/60,41),Paint()..color=mint..strokeWidth=3..strokeCap=StrokeCap.round);
 }
 @override
 bool shouldRepaint(DialFace old)=>old.h!=h||old.m!=m;
}
