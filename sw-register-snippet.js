  // Service worker registreren
  if ('serviceWorker' in navigator) {
    window.addEventListener('load', () => {
      navigator.serviceWorker.register('/sw.js')
        .then(reg => console.log('SW geregistreerd:', reg.scope))
        .catch(err => console.warn('SW registratie mislukt:', err));
    });
  }