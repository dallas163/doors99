part of 'main.dart';

class Atmosphere extends CustomPainter {
 final double t;
 final int w;
 Atmosphere(this.t,this.w);
 @override
 void paint(Canvas c,Size s){
   final a=t*2*pi, col=tint(w);
   for(int i=0;i<3;i++){
     final x=s.width*(.45+.53*sin(a+i*2)),y=s.height*(.5+.4*cos(a+i*2));
     c.drawCircle(Offset(x,y),220,Paint()..shader=RadialGradient(colors:[col.withAlpha(36),col.withAlpha(0)])
        .createShader(Rect.fromCircle(center:Offset(x,y),radius:220)));
   }
   for(int j=0;j<3;j++){
     final path=Path()..moveTo(0,s.height);
     for(double x=0;x<=s.width+8;x+=8){
       path.lineTo(x,s.height*(.78+j*.07)+28*sin(x*.013+a+j*1.7));
     }
     path.lineTo(s.width,s.height);
     c.drawPath(path,Paint()..color=col.withAlpha(10+j*4));
   }
   for(int i=0;i<49;i++){
     final p=Offset((i*71.37)%s.width+sin(a+i)*14,(s.height+90)*((i*.317-t*(1+i%2))%1)-45);
     final radius=1.6+i%4+1.3*sin(a+i);
     final paint=Paint()..color=Colors.white.withAlpha(90+i%5*20);
     if(i%8==0){
       c.save();c.translate(p.dx,p.dy);c.rotate(a+i);
       final path=Path();
       for(int k=0;k<8;k++){
         final r=k.isEven?radius*2.7:radius*.74;
         path.lineTo(r*cos(k*pi/4),r*sin(k*pi/4));
       }
       c.drawPath(path..close(),paint);c.restore();
     }else{
       if(w==6||i%4==0){paint.style=PaintingStyle.stroke;paint.strokeWidth=1.5;}
       c.drawCircle(p,radius,paint);
     }
   }
 }
 @override
 bool shouldRepaint(Atmosphere old)=>old.t!=t||old.w!=w;
}

extension Adventure on _Home {
 Widget halo(Widget child,double size)=>SizedBox.square(dimension:size,child:Stack(alignment:Alignment.center,children:[
   Positioned.fill(child:ExcludeSemantics(child:AnimatedBuilder(animation:clock,builder:(c,v)=>Transform.rotate(
     angle:clock.value*pi*2,child:Stack(alignment:Alignment.center,children:[
       Container(width:size*.84,height:size*.84,decoration:BoxDecoration(shape:BoxShape.circle,
         border:Border.all(width:3,color:Colors.white38),
         gradient:const RadialGradient(colors:[mint,Color(0x0013dcee)]))),
       for(int k=0;k<8;k++)Transform.translate(offset:Offset(cos(k*pi/4),sin(k*pi/4))*size*.42,child:label(k.isEven?'★':'●',k.isEven?23:12,k.isEven?gold:mint))
     ]))))),
   child
 ]));
 Widget title()=>Semantics(label:tr('99 комнат Артёма'),child:ExcludeSemantics(
   child:RepaintBoundary(child:AnimatedBuilder(animation:clock,builder:(c,v){
     final phase=clock.value*4*pi;
     return Transform.translate(offset:Offset(0,3*sin(phase)),child:FittedBox(
       fit:BoxFit.contain,child:Column(mainAxisSize:MainAxisSize.min,children:[
         Row(mainAxisSize:MainAxisSize.min,children:[
           for(int i=0;i<2;i++)...[
             Transform.rotate(angle:phase+i*pi/4,child:Transform.scale(scale:1+.15*cos(phase+i),child:const Icon(Icons.auto_awesome,size:32,color:mint))),
             if(i==0)crest(' 99 комнат ',45)
           ]]),
         Transform.scale(scale:1+.028*sin(phase),child:Text(tr('Артёма'),style:TextStyle(
           color:Color.lerp(gold,Colors.white,.5+.5*sin(phase)),height:1.04,fontSize:61,fontWeight:FontWeight.w900,
           shadows:const [Shadow(color:Color(0xff994014),offset:Offset(0,3)),Shadow(color:magicNight,blurRadius:6,offset:Offset(0,5))]))),
         const SizedBox(height:6),
         Container(width:240,height:3,decoration:const BoxDecoration(gradient:LinearGradient(colors:[Colors.transparent,gold,Colors.white,gold,Colors.transparent])))
       ])));
   }))));
 Widget front(BoxConstraints b){
   final intro=page=='intro';
   final done=widget.levels.where((e)=>stars(e['id']-1)>0).length;
   final width=min(410.0,b.maxWidth-24);
   final small=b.maxHeight<650;
   final panel=Container(width:width,padding:EdgeInsets.all(small?9:14),decoration:enamel(),
     child:Column(mainAxisSize:MainAxisSize.min,children:[
       Row(children:[Expanded(child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:label('Пройдено $done из 99',17,Colors.white))),
         const SizedBox(width:8),label('$total ★',18,gold)]),
       const SizedBox(height:8),
       ClipRRect(borderRadius:BorderRadius.circular(10),child:LinearProgressIndicator(value:done/99,minHeight:7,color:mint,backgroundColor:Colors.white24)),
       const SizedBox(height:10),
       SizedBox(width:double.infinity,child:btn('Играть',(){pulse();go('map');},gold,26)),
       if((done>0||first>0)&&nextDoor>=0)Padding(padding:const EdgeInsets.only(top:7),child:SizedBox(width:double.infinity,child:btn('Сразу в комнату ${nextDoor+1}',()=>play(nextDoor),mint,17))),
       const SizedBox(height:7),
       Row(children:[Expanded(child:btn('Наклейки',()=>go('album'),Colors.white,16)),const SizedBox(width:7),Expanded(child:btn('Настройки',()=>go('settings'),mint,16))]),
       const SizedBox(height:7),
       SizedBox(width:double.infinity,child:btn('Хранители  •  $gems ♦',()=>go('pets'),const Color(0xffe6c6ff),18))
     ]));
   return SizedBox.expand(child:Column(children:[
     SizedBox(height:b.maxHeight*.015),
     SizedBox(width:width,height:min(140,b.maxHeight*.21),child:title()),
     Expanded(child:Align(alignment:Alignment.bottomCenter,child:FittedBox(fit:BoxFit.scaleDown,
       child:Row(mainAxisSize:MainAxisSize.min,children:[
         bip(intro?6:0,small?90:133),
         if(friend>=0)hover(clock,friend,figurine(6,friend,104))
       ])))),
     const SizedBox(height:6),
     ConstrainedBox(constraints:BoxConstraints(maxHeight:b.maxHeight*.61),child:FittedBox(fit:BoxFit.scaleDown,
       child:intro?TweenAnimationBuilder<double>(
         duration:const Duration(seconds:5),tween:Tween(begin:0.0,end:1.0),
         onEnd:(){if(mounted&&page=='intro')go('start');},
         builder:(c,x,v)=>Container(width:width,decoration:enamel(),padding:const EdgeInsets.all(18),child:Column(mainAxisSize:MainAxisSize.min,children:[
           label('Игра для Першина Артёма от папы',25,Colors.white),
           const SizedBox(height:18),
           ClipRRect(borderRadius:BorderRadius.circular(20),child:LinearProgressIndicator(value:x,minHeight:15,backgroundColor:Colors.white24,color:gold)),
           const SizedBox(height:12),label('Загружаем приключение  ${(100*x).floor()}%',17,mint)
         ]))):panel)),
     SizedBox(height:small?8:22)
   ]));
 }
}
