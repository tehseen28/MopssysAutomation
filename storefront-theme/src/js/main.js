import Alpine from 'alpinejs';

// Alpine components are registered here as they're built in later phases.
// import cartDrawer from './modules/cart-drawer.js';
// Alpine.data('cartDrawer', cartDrawer);

window.Alpine = Alpine;
Alpine.start();

function whenIdle(fn) {
  if ('requestIdleCallback' in window) {
    requestIdleCallback(fn, { timeout: 2000 });
  } else {
    setTimeout(fn, 1500);
  }
}

whenIdle(() => {
  // Deferred third-party loaders (GA, Meta Pixel) attach here in Phase 5.
});
