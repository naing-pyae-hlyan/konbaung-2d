/* FCM push service worker — scoped to /firebase-cloud-messaging-push-scope/
   so Flutter's flutter_service_worker.js remains root controller (C-WEB-002).
   Replace with Firebase SDK init if needed per Firebase docs.
*/

self.addEventListener('push', function (event) {
  let data = {};

  try {
    if (event.data) {
      data = event.data.json();
    }
  } catch (e) {
    data = {};
  }

  const title = (data && (data.notification && data.notification.title)) || data.title || 'Notification';
  const body = (data && (data.notification && data.notification.body)) || data.body || '';
  const options = {
    body: body,
    data: data.data || data,
    // You can add icon, badge, image, actions, etc. here
  };

  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', function (event) {
  event.notification.close();

  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (clientList) {
      if (clientList.length > 0) {
        return clientList[0].focus();
      }
      // Relative to this SW URL → app base (e.g. /web/), not domain root.
      return clients.openWindow('../');
    })
  );
});
