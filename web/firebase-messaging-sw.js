
importScripts(
  'https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js'
);

importScripts(
  'https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js'
);

firebase.initializeApp({
  apiKey: "AIzaSyBAci_ZMHdhb_yg1HQimyrP8CFqHMfTG38",
  authDomain: "splitflow-766.firebaseapp.com",
  projectId: "splitflow-766",
  storageBucket: "splitflow-766.firebasestorage.app",
  messagingSenderId: "528957627653",
  appId: "1:528957627653:web:9988bdaa9c6d458890eb6c",
  measurementId: "G-RFYBXG65XT"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const title = payload.notification?.title || "SplitFlow";

  const options = {
    body: payload.notification?.body || "Tienes una nueva notificación",
    icon: "/icons/Icon-192.png"
  };

  self.registration.showNotification(title, options);
});