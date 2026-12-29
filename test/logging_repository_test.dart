import 'package:flutter_test/flutter_test.dart';
import 'package:solarcrm/data/demo_repository.dart';
import 'package:solarcrm/data/logging_repository.dart';
import 'package:solarcrm/data/models.dart';

class _BrokenRepository extends DemoRepository {
  @override
  Future<Complaint?> findByNumber(int number) => throw StateError('offline');

  @override
  Stream<Profile?> profile(String uid) => Stream.error(StateError('denied'));
}

void main() {
  test('logs requests and responses without changing them', () async {
    final lines = <String>[];
    final repo = LoggingRepository(DemoRepository(), log: lines.add);

    final all = await repo.allComplaints().first;
    final found = await repo.findByNumber(all.first.number);
    await repo.config().first;
    expect(found?.id, all.first.id);

    final text = lines.join('\n');
    printOnFailure(text);
    expect(text, contains('📡 LISTEN complaints (all)'));
    expect(text, contains('${all.length} items'));
    expect(text, contains('… ${all.length - 3} more'));
    expect(text, contains('🚀 GET complaints (number = ${found!.number})'));
    expect(text, contains('"ticket": "${found.ticket}"'));
    expect(text, contains('✅ settings'));
    expect(text, isNot(contains('Instance of')));
  });

  test('logs errors and still passes them on', () async {
    final lines = <String>[];
    final repo = LoggingRepository(_BrokenRepository(), log: lines.add);

    await expectLater(repo.findByNumber(1), throwsStateError);
    await expectLater(repo.profile('u1').first, throwsStateError);

    final text = lines.join('\n');
    expect(text, contains('❌ GET complaints (number = 1)'));
    expect(text, contains('❌ users/u1'));
    expect(text, contains('denied'));
  });
}
