part of 'main.dart';

const colors=[0xff32daca,0xffff995a,0xffab8dff,0xff41cbff,0xffffce54,0xff71de77,0xff32e3fa,0xfff580bc,0xffff774f];
Color tint(int w)=>Color(colors[w]);
Color shade(Color c,double a)=>Color.lerp(c,a<0?ink:Colors.white,a.abs())!;

// Camera space: y up, z toward the viewer. Project only after rotating.
typedef V=({double x,double y,double z});
class Model{
 final Canvas canvas;
 final Offset centre;
 final double scale,yaw,tilt;
 Model(this.canvas,this.centre,this.scale,this.yaw,this.tilt);
 V camera(double x,double y,double z){
   final d=z*cos(yaw)-x*sin(yaw);
   return (x:x*cos(yaw)+z*sin(yaw),y:y*cos(tilt)-d*sin(tilt),z:y*sin(tilt)+d*cos(tilt));
 }
 Offset project(V p)=>centre+Offset(p.x,-p.y)*(scale*900/(900-p.z));
 Offset point(double x,double y,double z)=>project(camera(x,y,z));
 void box(double x,double y,double z,double w,double h,double depth,Color color,{double angle=0}){
   final v=List.generate(8,(i){
     final u=i.isOdd?w/2:-w/2,d=(i&4)==0?-depth/2:depth/2;
     return camera(x+u*cos(angle)-d*sin(angle),y+((i&2)==0?-h/2:h/2),z+u*sin(angle)+d*cos(angle));
   });
   final faces=[[0,1,3,2],[4,5,7,6],[0,2,6,4],[1,3,7,5],[2,3,7,6],[0,1,5,4]];
   faces.sort((a,b)=>a.fold<double>(0,(s,i)=>s+v[i].z).compareTo(b.fold<double>(0,(s,i)=>s+v[i].z)));
   for(final f in faces.skip(3)){
     final top=f.every((i)=>(i&2)!=0);
     final side=f.every((i)=>i.isEven)||f.every((i)=>i.isOdd);
     final c=shade(color,top ? .30 : side ? -.32 : 0);
     final path=Path()..addPolygon(f.map((i)=>project(v[i])).toList(),true);
     canvas.drawPath(path,Paint()..color=c);
     canvas.drawPath(path,Paint()..style=PaintingStyle.stroke..strokeWidth=.7..color=shade(c,.17));
   }
 }
}
void words(Canvas c,String s,Offset p,double size,Color color){
 final text=TextPainter(text:TextSpan(text:s,style:TextStyle(color:color,fontSize:size,fontWeight:FontWeight.w900)),textDirection:TextDirection.ltr)..layout();
 text.paint(c,p-Offset(text.width/2,text.height/2));
 text.dispose();
}
void sky(Canvas c,Size s,double t,Color col){
 final rect=Offset.zero&s;
 c.drawRRect(RRect.fromRectAndRadius(rect,const Radius.circular(26)),Paint()..shader=RadialGradient(radius:.85,colors:[shade(col,-.32),ink]).createShader(rect));
 for(int i=0;i<38;i++){
   final p=Offset((i*97.31+t*40)%s.width,12+(i*61.73)%(s.height-24));
   c.drawCircle(p,1+sin(t*2*pi+i)*.8,Paint()..color=Colors.white70);
 }
}
class Portal extends CustomPainter{
 final double t,open;
 final int w,id,award;
 Portal(this.t,this.open,this.w,this.id,this.award);
 @override
 void paint(Canvas c,Size s){
   final col=tint(w),theta=t*2*pi;
   sky(c,s,t,col);
   final m=Model(c,Offset(s.width*.52,s.height*.53),min(s.width/356,s.height/198),.18*sin(theta)-.12,.24-.12*open);
   m.box(0,-65,0,254,15,123,shade(col,-.55));
   m.box(0,-54,0,262,8,128,col);
   for(int i=-2;i<=2;i++){m.box(i*48,-49,28,44,2,52,shade(col,.3));}
   for(final k in [-1.0,1.0]){
     m.box(96*k,-23,-30,29,60,28,shade(col,-.34));
     m.box(96*k,10,-30,35,7,35,gold);
     m.box(96*k,34+sin(theta+k)*5,-30,21,21,21,Colors.white,angle:theta*k);
     words(c,icons[w],m.point(96*k,35+sin(theta+k)*5,-15),18,Colors.white);
   }
   m.box(0,7,-9,116,118,22,ink);
   m.box(0,7,3,96,108,5,mint);
   for(final k in [-1.0,1.0]){
     m.box(k*54,7,7,12,116,22,Colors.white);
     m.box(k*54,7,20,5,92,4,col);
   }
   m.box(0,69,4,125,14,30,gold);
   final a=open*1.72;
   void panel(double u,double y,double v,double width,double height,double depth,Color color){
     m.box(-46+u*cos(a)-v*sin(a),y,11+u*sin(a)+v*cos(a),width,height,depth,color,angle:a);
   }
   panel(46,6,0,92,108,8,const Color(0xfffc634b));
   panel(46,18,5,72,65,4,const Color(0xffb63664));
   panel(78,-19,8,10,10,9,gold);
   if(open<.65){
     c.save();
     c.translate(m.point(-46+46*cos(a)-8*sin(a),17,11+46*sin(a)+8*cos(a)).dx,m.point(0,17,20+46*sin(a)).dy);
     c.scale(cos(a),1);
     words(c,'$id',Offset.zero,31,Colors.white);
     c.restore();
   }else{words(c,'★'*award,m.point(0,8,16),21,ink);}
   if(open>0)for(int i=0;i<44;i++){
     c.drawCircle(Offset((i*37.2)%s.width,(i*71+open*220)%s.height),3,Paint()..color=[gold,mint,Colors.pinkAccent][i%3]);
   }
 }
 @override
 bool shouldRepaint(Portal old)=>true;
}

Offset node(Size s,int j,double t){
 final row=j~/3;
 final col=row.isEven?j%3:2-j%3;
 return Offset(s.width*(.5+(col-1)*(.265+row*.012)+.014*sin(t*2*pi+row)),66+row*104+4*sin(t*2*pi+j));
}
class RouteScene extends CustomPainter{
 final int w;
 final double t;
 final List<int> scores;
 final int unlocked;
 RouteScene(this.w,this.t,this.scores,this.unlocked);
 @override
 void paint(Canvas c,Size s){
   sky(c,s,t,tint(w));
   for(int j=1;j<11;j++){
     final a=node(s,j-1,t),b=node(s,j,t);
     c.drawLine(a,b,Paint()..color=ink..strokeWidth=13);
     c.drawLine(a,b,Paint()..color=j<=unlocked?gold:Colors.white38..strokeWidth=6);
     if(j<=unlocked)c.drawCircle(Offset.lerp(a,b,t*4%1)!,4,Paint()..color=Colors.white);
   }
   for(int j=0;j<11;j++){
     final p=node(s,j,t),locked=j>unlocked,current=j==unlocked;
     final m=Model(c,p+const Offset(0,23),min(1.0,s.width/345),.29+.12*sin(2*pi*t+j),.39);
     final col=locked?const Color(0xff797aa0):current?gold:tint(w);
     m.box(0,-5,0,63,18,49,shade(col,-.32));
     m.box(0,6,0,72,8,56,col);
     m.box(0,36,-4,45,54,13,ink);
     m.box(0,36,5,39,49,7,col);
     if(current)m.box(0,72+sin(t*pi*4)*4,0,10,10,10,gold,angle:t*2*pi);
     words(c,'${w*11+j+1}',m.point(0,40,11),19,locked?Colors.white:ink);
     words(c,locked?'🔒':scores[j]==0?'▶':'★'*scores[j],m.point(0,18,16),13,ink);
   }
   words(c,icons[w],Offset(s.width*.2,380),40,Colors.white);
 }
 @override
 bool shouldRepaint(RouteScene old)=>true;
}

class Bip extends CustomPainter{
 final double t;
 final int mood;
 Bip(this.t,this.mood);
 @override
 void paint(Canvas c,Size s){
   c.translate(s.width/2,s.height/2+3*sin(t*pi*4));
   c.scale(s.width/100);
   c.rotate(.08*sin(t*2*pi)+(mood==2?-.22:0));
   void pill(double x,double y,double width,double height,Color col){
     final r=Rect.fromCenter(center:Offset(x,y),width:width,height:height);
     c.drawRRect(RRect.fromRectAndRadius(r,Radius.circular(height*.45)),Paint()..shader=LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[shade(col,.25),col,shade(col,-.22)]).createShader(r));
   }
   pill(0,-32,5,20,Colors.white);
   pill(0,-41,13,13,gold);
   pill(0,27,42,30,Colors.white);
   pill(0,29,16,10,mint);
   for(final k in [-1.0,1.0]){
     pill(k*39,-2,18,28,gold);
     pill(k*32,26+(mood==3?-13:3*sin(t*4*pi+k)),14,19,Colors.white);
   }
   pill(0,-3,79,58,Colors.white);
   pill(0,-2,67,43,ink);
   final paint=Paint()..style=PaintingStyle.stroke..strokeWidth=4..strokeCap=StrokeCap.round..color=mint;
   for(final k in [-1.0,1.0]){
     if(mood==3){c.drawArc(Rect.fromCenter(center:Offset(k*15,-2),width:15,height:14),pi,pi,false,paint);}
     else{pill(k*15,-5+(mood==2?3*k:0),8,t>.97?3:mood==1?18:13,mint);}
   }
   if(mood==1){pill(0,10,8,8,gold);}else{c.drawArc(const Rect.fromLTWH(-7,4,14,9),0,pi,false,paint..strokeWidth=2.7);}
 }
 @override
 bool shouldRepaint(Bip old)=>true;
}
