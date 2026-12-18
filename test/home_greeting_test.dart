import 'package:flutter_test/flutter_test.dart';

import 'package:sakna_crm/features/home/domain/home_greeting.dart';

DateTime at(int hour, int minute) => DateTime(2026, 12, 19, hour, minute);

void main() {
  test('the small hours are evening, not morning', () {
    expect(greetingFor(at(0, 17), 'محمود'), 'مساء الخير يا محمود');
    expect(greetingFor(at(3, 0), 'محمود'), 'مساء الخير يا محمود');
    expect(greetingFor(at(4, 59), 'محمود'), 'مساء الخير يا محمود');
  });

  test('morning runs from dawn to noon', () {
    expect(greetingFor(at(5, 0), 'محمود'), 'صباح الخير يا محمود');
    expect(greetingFor(at(9, 30), 'محمود'), 'صباح الخير يا محمود');
    expect(greetingFor(at(11, 59), 'محمود'), 'صباح الخير يا محمود');
  });

  test('noon and after is evening', () {
    expect(greetingFor(at(12, 0), 'محمود'), 'مساء الخير يا محمود');
    expect(greetingFor(at(18, 0), 'محمود'), 'مساء الخير يا محمود');
    expect(greetingFor(at(23, 59), 'محمود'), 'مساء الخير يا محمود');
  });

  test('the name comes from the signed-in user, first name only', () {
    expect(greetingFor(at(9, 0), 'محمود محمد العزازي'), 'صباح الخير يا محمود');
    expect(greetingFor(at(9, 0), '  محمود  '), 'صباح الخير يا محمود');
  });

  test('no name means no «يا»', () {
    expect(greetingFor(at(9, 0), null), 'صباح الخير');
    expect(greetingFor(at(9, 0), ''), 'صباح الخير');
    expect(greetingFor(at(20, 0), '   '), 'مساء الخير');
  });

  test('the date line is the real day', () {
    expect(dateLabelFor(DateTime(2026, 12, 19)), 'السبت، 19 ديسمبر');
    expect(dateLabelFor(DateTime(2026, 1, 1)), 'الخميس، 1 يناير');
  });
}
