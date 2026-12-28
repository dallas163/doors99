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
 Widget splash()=>TweenAnimationBuilder<double>(
   duration:const Duration(seconds:5),tween:Tween(begin:0.0,end:1.0),
   onEnd:(){if(mounted&&page=='intro')go('start');},
   builder:(c,x,v)=>Column(children:[
     crest('99 комнат',44),crest('Артёма',50),
     SizedBox(height:MediaQuery.sizeOf(c).height*.18),
     bip(6,122),
     Container(decoration:enamel(),padding:const EdgeInsets.all(18),child:Column(children:[
       label('Игра для Першина Артёма от папы',26,Colors.white),
       const SizedBox(height:18),
       ClipRRect(borderRadius:BorderRadius.circular(20),child:LinearProgressIndicator(
         value:x,minHeight:15,backgroundColor:Colors.white24,color:gold)),
       const SizedBox(height:12),label('Загружаем приключение  ${(100*x).floor()}%',17,mint)
     ]))
   ]));
 List<Widget> lobby(){
   final done=widget.levels.where((e)=>stars(e['id']-1)>0).length;
   return [
     crest('99 комнат',46),crest('Артёма',52),
     SizedBox(height:MediaQuery.sizeOf(context).height*.16),
     bip(0,125),
     Container(padding:const EdgeInsets.all(15),decoration:enamel(),
       child:Column(children:[
         Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Flexible(child:FittedBox(fit:BoxFit.scaleDown,child:label('Пройдено $done из 99',17,Colors.white))),const SizedBox(width:8),label('$total ★',19,gold)]),
         const SizedBox(height:10),ClipRRect(borderRadius:BorderRadius.circular(10),child:LinearProgressIndicator(value:done/99,minHeight:9,color:mint,backgroundColor:Colors.white24)),
         const SizedBox(height:17),
         SizedBox(width:double.infinity,child:btn('Играть',(){pulse();go('map');},gold,28)),
         if(done>0&&done<99)Padding(padding:const EdgeInsets.only(top:9),child:SizedBox(width:double.infinity,child:btn('Сразу в комнату ${done+1}',()=>play(done),mint,19))),
       ])),
     Row(children:[Expanded(child:btn('Наклейки',()=>go('album'),Colors.white,17)),const SizedBox(width:10),Expanded(child:btn('Настройки',()=>go('settings'),mint,17))])
   ];
 }
}
