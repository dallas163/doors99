import 'package:flutter_test/flutter_test.dart';
import 'package:doors99/main.dart' as app;
void main(){testWidgets('Старт',(t)async{app.main();await t.pump();expect(find.text('99 дверей'),findsOneWidget);});}
