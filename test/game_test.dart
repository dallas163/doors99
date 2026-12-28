import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doors99/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main(){
 Future<SharedPreferences> start(WidgetTester t)async{
   SharedPreferences.setMockInitialValues({});
   final p=await SharedPreferences.getInstance();
   final levels=(jsonDecode(File('assets/levels/levels.json').readAsStringSync()) as List).cast<Level>();
   await t.pumpWidget(Game(levels,p));
   expect(find.textContaining('от папы'),findsOneWidget);
   await t.pump(const Duration(milliseconds:4900));
   expect(find.text('Играть'),findsNothing);
   await t.pump(const Duration(milliseconds:100));
   await t.pump();
   await t.pump(const Duration(milliseconds:400));
   for(final name in ['Играть','Продолжить • 1']){
     await t.ensureVisible(find.text(name));await t.tap(find.text(name));await t.pump();await t.pump(const Duration(milliseconds:600));
   }
   return p;
 }
 testWidgets('Наклейка оживает, настройки открываются сразу, отмена сохраняет звёзды',(t)async{
   await t.binding.setSurfaceSize(const Size(360,780));
   addTearDown(()=>t.binding.setSurfaceSize(null));
   SharedPreferences.setMockInitialValues({'room0':3,'room1':3,'room2':3});
   final p=await SharedPreferences.getInstance();
   final levels=(jsonDecode(File('assets/levels/levels.json').readAsStringSync()) as List).cast<Level>();
   await t.pumpWidget(Game(levels,p));
   await t.pump(const Duration(seconds:5));
   await t.pump();
   await t.pump(const Duration(milliseconds:600));
   Future<void> tap(Finder item)async{
     await t.ensureVisible(item);
     await t.tap(item);
     await t.pump();
     await t.pump(const Duration(milliseconds:650));
   }
   await tap(find.text('Наклейки'));
   await tap(find.byKey(const ValueKey('sticker0')));
   expect(find.text('Динозаврик'),findsOneWidget);
   await tap(find.byKey(const ValueKey('show0')));
   await tap(find.text('В альбом'));
   await tap(find.text('‹ Карта'));
   await tap(find.text('⚙'));
   expect(find.text('Звук включён'),findsOneWidget);
   await tap(find.text('Сбросить прогресс'));
   await tap(find.text('Отмена'));
   expect(p.getInt('room0'),3);
 });
 testWidgets('Кристалл даётся один раз, фонарь оставляет верный ответ',(t)async{
   await t.binding.setSurfaceSize(const Size(360,780));
   addTearDown(()=>t.binding.setSurfaceSize(null));
   final p=await start(t);
   Future<void> tap(Finder f)async{
     await t.ensureVisible(f);
     await t.tap(f);
     await t.pump();
     await t.pump(const Duration(milliseconds:500));
   }
   for(int n=0;n<2;n++){
     await tap(find.byKey(const ValueKey('gem')));
     final row=find.descendant(of:find.byType(RuneGame),matching:find.byType(AnimatedScale));
     final pattern=t.widgetList<Text>(find.descendant(of:row,matching:find.byType(Text))).map((w)=>w.data!).toList();
     expect(pattern.length,3);
     for(final rune in pattern){await tap(find.widgetWithText(FilledButton,rune));}
     await tap(find.text('К двери'));
     expect(p.getBool('gem0'),isTrue);
     expect(find.text('1/11'),findsOneWidget);
   }
   await tap(find.text('✦ Фонарь'));
   expect(t.widget<FilledButton>(find.widgetWithText(FilledButton,'8')).onPressed,isNotNull);
   expect(t.widget<FilledButton>(find.widgetWithText(FilledButton,'4')).onPressed,isNull);
 });
 testWidgets('Меню помещается без прокрутки даже с продолжением',(t)async{
   await t.binding.setSurfaceSize(const Size(320,568));
   addTearDown(()=>t.binding.setSurfaceSize(null));
   SharedPreferences.setMockInitialValues({'room0':3});
   final levels=(jsonDecode(File('assets/levels/levels.json').readAsStringSync()) as List).cast<Level>();
   await t.pumpWidget(Game(levels,await SharedPreferences.getInstance()));
   await t.pump(const Duration(seconds:5));await t.pump();await t.pump(const Duration(seconds:1));
   expect(find.byType(SingleChildScrollView),findsNothing);
   for(final name in ['Хранители  •  0 ♦','Играть','Сразу в комнату 2','Настройки']){
     expect(find.text(name).hitTestable(),findsOneWidget);
   }
 });
 testWidgets('Дверь 90 в один экран, восстановление хода и выбор языка',(t)async{
   await t.binding.setSurfaceSize(const Size(360,748));
   addTearDown(()=>t.binding.setSurfaceSize(null));
   SharedPreferences.setMockInitialValues({'first':89});
   final p=await SharedPreferences.getInstance();
   final levels=(jsonDecode(File('assets/levels/levels.json').readAsStringSync()) as List).cast<Level>();
   Future<void> tap(Finder f)async{
     await t.ensureVisible(f);await t.tap(f);await t.pump();await t.pump(const Duration(milliseconds:600));
   }
   await t.pumpWidget(Game(levels,p));await t.pump(const Duration(seconds:5));await t.pump();await t.pump(const Duration(seconds:1));
   await tap(find.text('Сразу в комнату 90'));
   expect(find.byType(SingleChildScrollView),findsNothing);
   expect(find.text('Подсказка 3').hitTestable(),findsOneWidget);
   Finder lamp(int i)=>find.byKey(ValueKey('lamp$i'));
   expect(t.getCenter(lamp(0)).dy,t.getCenter(lamp(4)).dy);
   await tap(lamp(2));
   t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
   await t.pump();
   t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
   await t.pumpWidget(const SizedBox());
   await t.pumpWidget(Game(levels,p));await t.pump(const Duration(milliseconds:500));
   expect(find.text('Дверь 90'),findsOneWidget);
   await tap(lamp(3));await t.pump(const Duration(seconds:2));await t.pump();
   expect(p.getInt('room89'),3);
   await tap(find.text('‹ Карта'));await tap(find.text('⚙'));
   await tap(find.text('English'));
   await t.runAsync(()async{await Future<void>.delayed(const Duration(milliseconds:300));});
   await t.pump();await t.pump(const Duration(milliseconds:500));
   expect(find.text('Settings'),findsOneWidget);
   await tap(find.text('Map'));await tap(find.text('Continue • 91'));
   expect(find.text('Door 91'),findsOneWidget);
   await t.pump(const Duration(seconds:6));
 });
 test('Оценка',(){
   expect(score(1,0),3);expect(score(3,1),2);expect(score(4,0),1);
 });
 testWidgets('Двойное нажатие',(t)async{
   final p=await start(t);
   await t.tap(find.text('8'));await t.tap(find.text('8'));
   await t.pump();await t.pump(const Duration(seconds:2));await t.pump();await t.pump(const Duration(milliseconds:600));
   expect(p.getInt('room0'),3);expect(find.text('Дверь 2'),findsOneWidget);
 });
 testWidgets('Подсказка',(t)async{
   await start(t);
   await t.ensureVisible(find.text('Подсказка 3'));
   await t.tap(find.text('Подсказка 3'));await t.pump();await t.pump(const Duration(milliseconds:600));
   expect(find.text('Подсказка 2'),findsOneWidget);
 });
 testWidgets('Разбор',(t)async{
   final p=await start(t);
   for(int i=0;i<3;i++){await t.tap(find.text('4'));await t.pump();await t.pump(const Duration(milliseconds:600));}
   final solve=find.text('Показать решение');
   await t.ensureVisible(solve);await t.tap(solve);await t.pump();await t.pump(const Duration(milliseconds:600));
   await t.tap(find.text('Понятно! +1 ⭐'));await t.pump();
   await t.pump(const Duration(seconds:2));await t.pump();await t.pump(const Duration(milliseconds:600));
   expect(p.getInt('room0'),1);
 });
 testWidgets('Путь по островам и закрытые двери',(t)async{
   await t.binding.setSurfaceSize(const Size(390,900));
   addTearDown(()=>t.binding.setSurfaceSize(null));
   await start(t);
   await t.tap(find.text('‹ Карта'));
   await t.pump();
   await t.tap(find.text('›'));
   await t.pump(const Duration(milliseconds:500));
   expect(find.text('Долина лиан'),findsOneWidget);
   await t.tap(find.bySemanticsLabel('Комната 12'));
   await t.pump();
   expect(find.text('Долина лиан'),findsOneWidget);
   await t.tap(find.text('‹'));
   await t.pump(const Duration(milliseconds:650));
   await t.tap(find.bySemanticsLabel('Комната 1'));
   await t.pump();
   expect(find.text('Дверь 1'),findsOneWidget);
 });
 testWidgets('Прохождение всех дверей без подсказок',(t)async{
   await t.binding.setSurfaceSize(const Size(390,980));
   addTearDown(()=>t.binding.setSurfaceSize(null));
   final p=await start(t);
   final levels=t.widget<Game>(find.byType(Game)).levels;
   Future<void> press(String s)async{
     final hit=find.widgetWithText(FilledButton,s);
     expect(hit,findsOneWidget,reason:'Нет кнопки $s');
     await t.ensureVisible(hit);
     await t.tap(hit);
     await t.pump();
   }
   for(final level in levels){
     final int n=level['id'];
     final String a=level['answer'];
     expect(find.text('Дверь $n'),findsOneWidget);
     if(level['type']=='memory')await t.pump(const Duration(seconds:6));
     Future<void> tapKey(String key)async{
       final item=find.byKey(ValueKey(key));
       await t.ensureVisible(item);
       await t.tap(item);
       await t.pump();
     }
     if(level['input']=='quest'){
       if(level['type']=='echo')await t.pump(const Duration(seconds:6));
       for(final i in level['steps']){await tapKey('move$i');await t.pump(const Duration(milliseconds:240));}
       await press(level['type']=='program'?'Запуск':'Проверить');
       if(level['type']=='program'){
         for(final _ in level['steps']){await t.pump(const Duration(milliseconds:300));}
       }
     }else if(level['input']=='maze'){
       int pos=0;
       for(final ch in a.split('')){
         pos+=const {'↑':-3,'→':1,'↓':3,'←':-1}[ch]!;
         await tapKey('tile$pos');
       }
     }else if(level['input']=='lamps'){
       for(final ch in a.split('')){await tapKey('lamp${int.parse(ch)-1}');}
     }else if(level['input']=='odd'){
       await tapKey('tile$a');
     }else if(level['input']=='keypad'){
       for(final ch in a.split('')){await press(ch);}
       await press('✓');
     }else if(level['input']=='drag'){
       final numbers=a.split(' ');
       for(int i=0;i<numbers.length;i++){
         final from=t.getCenter(find.text('↕   ${numbers[i]}'));
         final to=t.getCenter(find.byType(Draggable<String>).at(i));
         if(from!=to){
           final gesture=await t.startGesture(from);
           await gesture.moveBy(const Offset(0,-24));
           await t.pump();
           await gesture.moveTo(to);
           await t.pump();
           await gesture.up();
           await t.pump();
         }
       }
       await press('Проверить');
     }else{
       await press(a);
     }
     await t.pump(const Duration(seconds:2));
     await t.pump();await t.pump(const Duration(milliseconds:600));
     expect(p.getInt('room${n-1}'),3,reason:'Дверь $n');
     if(n%3==0)await press('Дальше');
     if(n%11==0&&n<99){
       await press('Карта');
       await press('Продолжить • ${n+1}');
     }
   }
   expect(find.byType(BipFilm),findsOneWidget);
   await t.pump(const Duration(seconds:6));
   await t.tap(find.text('На паузу'));await t.pump();
   await t.pump(const Duration(seconds:31));
   expect(find.text('Продолжить'),findsOneWidget);
   await t.tap(find.text('Продолжить'));await t.pump();
   for(int i=0;i<6;i++){await t.pump(const Duration(seconds:5));}
   await t.pump();
   expect(find.text('Все 99 дверей открыты!'),findsOneWidget);
 },timeout:const Timeout(Duration(minutes:4)));
}
