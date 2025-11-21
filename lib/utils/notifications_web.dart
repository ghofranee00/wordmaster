import 'dart:html' as html;

void showWebNotification(String title, String body) {
  // Vérifie si les notifications sont supportées
  if (!html.Notification.supported) return;

  // Demande la permission à l'utilisateur
  html.Notification.requestPermission().then((permission) {
    if (permission == "granted") {
      // Affiche la notification
      html.Notification(title, body: body);
    }
  });
}
