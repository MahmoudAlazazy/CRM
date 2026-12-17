import '../domain/today_task.dart';
import '../domain/today_work.dart';

/// Demo plan for the sales agent: replies, follow-ups, a viewing, and the
/// tasks the system creates by itself.
abstract final class MockTodayData {
  static const TodayWork plan = TodayWork(
    monthLeads: 38,
    monthDeals: 4,
    replySeconds: 135,
    teamRank: 2,
    teamSize: 6,
    managerMessage:
        'ركّز النهارده على الليدز اللي مستنية رد، وبعدها ابعتلي ملخص المعاينات.',
    managerName: 'هالة سعيد · مدير المبيعات',
    tasks: <TodayTask>[
      TodayTask(
        id: 'task-1',
        kind: TodayTaskKind.reply,
        title: 'رد على مريم',
        meta: 'شقة التجمع الخامس · 3 رسايل مستنية',
        time: '9:30 ص',
        isLate: true,
      ),
      TodayTask(
        id: 'task-2',
        kind: TodayTaskKind.system,
        title: 'عميل ما اتكلمش من 5 أيام',
        meta: 'سلمى عادل · ابعته رسالة متابعة',
        time: '10:00 ص',
        isLate: true,
      ),
      TodayTask(
        id: 'task-3',
        kind: TodayTaskKind.followUp,
        title: 'متابعة أحمد سامي',
        meta: 'بعد مكالمة امبارح · فيلا الشيخ زايد',
        time: '11:30 ص',
      ),
      TodayTask(
        id: 'task-4',
        kind: TodayTaskKind.viewing,
        title: 'معاينة شقة 140م',
        meta: 'مريم · التجمع الخامس',
        time: '5:00 م',
      ),
      TodayTask(
        id: 'task-5',
        kind: TodayTaskKind.followUp,
        title: 'متابعة عرض السعر',
        meta: 'طارق سمير · شقة بيت الوطن',
        time: '6:30 م',
        isDone: true,
      ),
    ],
  );
}
