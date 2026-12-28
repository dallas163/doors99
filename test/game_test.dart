import 'dart:convert';
import 'dart:io';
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
}
