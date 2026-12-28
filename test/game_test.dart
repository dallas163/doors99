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
   for(final name in ['Играть','Продолжить • 1']){
     await t.tap(find.text(name));await t.pumpAndSettle();
   }
   return p;
 }
 test('Оценка',(){
   expect(score(1,0),3);expect(score(3,1),2);expect(score(4,0),1);
 });
 testWidgets('Двойное нажатие',(t)async{
   final p=await start(t);
   await t.tap(find.text('8'));await t.tap(find.text('8'));
   await t.pump();await t.pump(const Duration(seconds:2));await t.pumpAndSettle();
   expect(p.getInt('room0'),3);expect(find.text('Дверь 2'),findsOneWidget);
 });
 testWidgets('Подсказка',(t)async{
   await start(t);
   await t.ensureVisible(find.text('Подсказка 3'));
   await t.tap(find.text('Подсказка 3'));await t.pumpAndSettle();
   expect(find.text('Подсказка 2'),findsOneWidget);
 });
 testWidgets('Разбор',(t)async{
   final p=await start(t);
   for(int i=0;i<3;i++){await t.tap(find.text('4'));await t.pumpAndSettle();}
   final solve=find.text('Показать решение');
   await t.ensureVisible(solve);await t.tap(solve);await t.pumpAndSettle();
   await t.tap(find.text('Понятно! +1 ⭐'));await t.pump();
   await t.pump(const Duration(seconds:2));await t.pumpAndSettle();
   expect(p.getInt('room0'),1);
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
     if(level['input']=='keypad'){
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
     await t.pumpAndSettle();
     expect(p.getInt('room${n-1}'),3,reason:'Дверь $n');
     if(n%3==0)await press('Дальше');
     if(n%11==0&&n<99){
       await press('Карта');
       await press('Продолжить • ${n+1}');
     }
   }
   expect(find.text('Все 99 дверей открыты!'),findsOneWidget);
 },timeout:const Timeout(Duration(minutes:4)));
}
