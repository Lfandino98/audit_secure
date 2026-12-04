import 'package:flutter_test/flutter_test.dart';
import 'package:audit_secure/audit.dart';
void main(){
  test('Puntuación ponderada, pendientes y no aplica',(){
    final qs=<Obj>[{'id':'a','weight':4},{'id':'b','weight':2},{'id':'c','weight':3},{'id':'d','weight':1}];
    final p=<String,dynamic>{'answers':{'a':{'status':'partial','note':'e'},'b':{'status':'yes','note':'e'},'c':{'status':'na','note':'e'}}};
    final m=Metrics(qs,p);
    expect(m.score,closeTo(66.6667,0.001));expect(m.coverage,closeTo(66.6667,0.001));expect(m.critical,1);expect(m.closed,3);
  });
  test('Sin respuestas no existe puntuación',(){expect(Metrics([{'id':'a','weight':4}],{'answers':{}}).score,isNull);});
}
