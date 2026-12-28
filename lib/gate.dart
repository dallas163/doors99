part of 'main.dart';

Widget gateScene(int index,double progress,Animation<double> clock,int award){
 final world=index~/11,slot=index%11;
 final col=tint(world);
 final opening=Curves.easeInOutCubic.transform(progress);
 return LayoutBuilder(builder:(context,b){
   final w=b.maxWidth,h=b.maxHeight;
   final tw=w*1.048,th=h*1.048;
   return ClipRRect(borderRadius:BorderRadius.circular(22),child:Stack(alignment:Alignment.center,children:[
     Positioned.fill(child:AnimatedBuilder(animation:clock,builder:(c,v)=>CustomPaint(painter:GateLight(clock.value,opening,col)))),
     if(progress>.2)Transform.scale(scale:opening,child:label('★'*award,38,gold)),
     for(int side=0;side<2;side++)Positioned.fill(child:Transform.translate(
       offset:Offset((side*2-1)*opening*w*.51,0),
       child:ClipRect(clipper:GatePanel(side),child:Stack(children:[
         Positioned(left:-(slot%3)*tw-(tw-w)/2,top:-(slot~/3)*th-(th-h)/2,width:3*tw,height:4*th,
           child:Image.asset('assets/gates/$world.webp',fit:BoxFit.fill,excludeFromSemantics:true,filterQuality:FilterQuality.medium))
       ])))),
     if(progress>0)Positioned.fill(child:CustomPaint(painter:SparkBurst(progress)))
   ]));
 });
}

class GatePanel extends CustomClipper<Rect>{
 final int side;
 GatePanel(this.side);
 @override
 Rect getClip(Size s)=>Rect.fromLTWH(side*s.width/2,0,s.width/2,s.height);
 @override
 bool shouldReclip(GatePanel old)=>side!=old.side;
}
class GateLight extends CustomPainter{
 final double t,p;
 final Color color;
 GateLight(this.t,this.p,this.color);
 @override
 void paint(Canvas canvas,Size s){
   sky(canvas,s,t,color);
   final centre=s.center(Offset.zero);
   for(int i=0;i<24;i++){
     final a=t*2*pi+i*pi/12;
     final r=78+(i%4)*19+8*sin(a*4)+p*60;
     final dir=Offset(cos(a),sin(a));
     canvas.drawLine(centre+dir*r,centre+dir*(r+13+p*19),Paint()..color=color.withAlpha(135)..strokeCap=StrokeCap.round..strokeWidth=4);
   }
   for(int i=0;i<3;i++){
     final r=(t*3+i)%3;
     canvas.drawCircle(centre,87+r*31+p*62,Paint()..color=Colors.white.withAlpha(((3-r)*40).toInt())..style=PaintingStyle.stroke..strokeWidth=2);
   }
 }
 @override
 bool shouldRepaint(GateLight old)=>true;
}
class SparkBurst extends CustomPainter{
 final double p;
 SparkBurst(this.p);
 @override
 void paint(Canvas c,Size s){
   for(int i=0;i<50;i++){
     final a=i*2.4,r=p*(100+i%7*27);
     c.save();
     c.translate(s.width/2+r*cos(a),s.height/2+r*sin(a)+p*p*70);
     c.rotate(a+p*9);
     c.drawRect(const Rect.fromLTWH(-3,-6,6,12),Paint()..color=[gold,mint,Colors.white,Colors.pinkAccent][i%4]);
     c.restore();
   }
 }
 @override
 bool shouldRepaint(SparkBurst old)=>p!=old.p;
}
