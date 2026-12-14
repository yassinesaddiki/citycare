// Tests du centre de notifications (NotificationsProvider) avec un faux
// repository : chargement, direct (Realtime), non lues, marquer comme lu.
import 'package:citycare/features/notifications/domain/app_notification.dart';
import 'package:citycare/features/notifications/presentation/notifications_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_notification_repository.dart';

AppNotification notif(String id, {bool read = false}) => AppNotification(
  id: id,
  userId: 'moi',
  title: 'Signalement CC-1',
  body: 'Texte $id',
  isRead: read,
);

void main() {
  late FakeNotificationRepository repo;
  late List<String> shown;
  late NotificationsProvider provider;

  setUp(() {
    repo = FakeNotificationRepository()
      ..mine = [notif('a'), notif('b', read: true)];
    shown = [];
    provider = NotificationsProvider(
      repo,
      showLocal: (id, title, body) async => shown.add(body),
    );
  });

  test('start : charge la liste et compte les non lues', () async {
    await provider.start('moi');
    expect(provider.items.length, 2);
    expect(provider.unreadCount, 1);
    expect(repo.listener, isNotNull); // abonné au direct
  });

  test(
    'nouvelle notification en direct : en haut + notification locale',
    () async {
      await provider.start('moi');
      repo.listener!(notif('c'));
      expect(provider.items.first.id, 'c');
      expect(provider.unreadCount, 2);
      expect(shown, ['Texte c']);
    },
  );

  test('même notification reçue deux fois : ajoutée une seule fois', () async {
    await provider.start('moi');
    repo.listener!(notif('c'));
    repo.listener!(notif('c'));
    expect(provider.items.length, 3);
  });

  test('marquer comme lue', () async {
    await provider.start('moi');
    await provider.markRead(provider.items.first);
    expect(provider.unreadCount, 0);
    expect(repo.readIds, ['a']);
  });

  test('tout marquer comme lu', () async {
    await provider.start('moi');
    expect(await provider.markAllRead(), isNull);
    expect(provider.unreadCount, 0);
    expect(repo.allRead, true);
  });

  test('stop avant la fin du chargement : pas d\'abonnement', () async {
    final starting = provider.start('moi');
    provider.stop();
    await starting;
    expect(repo.listener, isNull);
    expect(repo.unsubscribed, true);
  });
}
