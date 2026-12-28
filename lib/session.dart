part of 'main.dart';

extension Session on _Home {
 int get first=>store.getInt('first')??0;
 int get nextDoor=>widget.levels.indexWhere((q)=>stars(q['id']-1)==0,first);
 Future<void> saveSession()async{
   if(!mounted||busy||page=='intro')return;
   final data={
     'page':page,'index':index,'region':region,'errors':errors,'hints':hints,
     'lights':lights,'entry':entry,'trail':trail,'note':note,'order':order,'excluded':excluded,
     'selected':selected,'showCode':showCode,'en':english,
     'quest':questKey.currentState?.snapshot(),
     'film':filmKey.currentState?.time.value??0.0
   };
   await store.setString('session',jsonEncode(data));
 }
 void restoreSession(){
   try{
     final saved=store.getString('session');
     if(saved==null)return;
     final d=jsonDecode(saved);
     if(d['en']!=english)return;
     index=d['index'];region=d['region'];errors=d['errors'];hints=d['hints'];
     lights=d['lights'];entry=d['entry'];note=d['note'];excluded=d['excluded'];
     trail=List<int>.from(d['trail']);order=List<String>.from(d['order']);
     selected=d['selected'];questData=d['quest'];filmStart=d['film'];
     page=d['page'];
     if(page=='room'&&d['showCode']==true)reveal();
   }catch(_){page='intro';index=region=0;store.remove('session');}
 }
}
