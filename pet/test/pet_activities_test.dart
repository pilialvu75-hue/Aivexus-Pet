import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/pet_activities.dart';
void main(){
 test('all arithmetic operations produce valid unique options',(){
  final r=Random(81);
  for(final op in MathOperation.values){
   for(var i=0;i<100;i++){
    final q=MathQuestion.next(r,operation:op);
    expect(q.operation,op);
    expect(q.answer,greaterThanOrEqualTo(0));
    if(op==MathOperation.divide){expect(q.b,greaterThan(0));expect(q.a%q.b,0);}
    final choices=q.options(r);
    expect(choices.toSet().length,3);
    expect(choices,contains(q.answer));
   }
  }
 });
 test('local arithmetic questions are bounded and correct',(){
  final r=Random(42);
  for(var i=0;i<100;i++){
   final q=MathQuestion.next(r);
   expect(q.a,inInclusiveRange(1,20));
   expect(q.b,inInclusiveRange(1,20));
   expect(q.answer,q.a+q.b);
   final options=q.options(r);
   expect(options.toSet().length,3);
   expect(options,contains(q.answer));
  }
 });
}
