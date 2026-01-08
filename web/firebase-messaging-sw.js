/* Simple service worker to show notifications sent via Push (FCM). If you use the Firebase SDK,
   you can replace this with the recommended firebase-messaging-sw.js from Firebase docs and
   initialize firebase in the SW using your web config.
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
      return clients.openWindow('/');
    })
  );
});
