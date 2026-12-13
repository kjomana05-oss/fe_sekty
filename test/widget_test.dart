// هذا widget test أساسي في Flutter.
//
// للتفاعل مع widget داخل الاختبار، استخدم الأداة WidgetTester من الحزمة
// flutter_test. مثلًا يمكنك إرسال إيماءات tap وscroll. ويمكنك أيضًا استخدام
// WidgetTester للعثور على widgets فرعية في الـ widget tree، وقراءة النصوص،
// والتحقق من صحة قيم خصائص الـ widgets.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fe_sekty/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // بناء التطبيق وتشغيل frame.
    await tester.pumpWidget(const MyApp());

    // التحقق من أن العدّاد يبدأ من 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // الضغط على أيقونة '+' وتشغيل frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // التحقق من أن العدّاد قد زاد.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
