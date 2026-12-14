import './navigation.js';

const receipt = JSON.parse(sessionStorage.getItem('vignette-receipt') || 'null');
if (receipt && /^[1-9]\d*$/.test(receipt.orderId)) {
  document.querySelector('h1').textContent = 'Thank you for your order';
  document.querySelector('#receipt').textContent =
    'Order #' + receipt.orderId + ' · Simulated Cash on Delivery. No payment or shipment will be made.' +
    (receipt.cleared ? '' : ' Your bag was kept. Review it before submitting another order.');
}
