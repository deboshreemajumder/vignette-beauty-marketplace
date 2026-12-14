import { element } from './navigation.js';
import { bagMatches, checkoutSnapshot, clearOrderedBag } from './bag.js';
import { money } from './product-utils.js';

const form = document.querySelector('#delivery');
const submit = form.querySelector('button');
const notice = document.querySelector('#notice');
const error = document.querySelector('#order-error');
const summary = document.querySelector('#summary');
const review = document.querySelector('#review');
const retryKey = 'vignette-checkout-key';
let snapshot;
let sending = false;

async function reviewBag() {
  submit.disabled = true;
  notice.textContent = 'Checking your bag…';
  try {
    snapshot = await checkoutSnapshot();
    if (!snapshot.length) {
      review.hidden = true;
      notice.textContent = 'Your bag is empty.';
      return;
    }
    summary.replaceChildren();
    let total = 0;
    for (const line of snapshot) {
      const row = element('div');
      const price = Math.round(Number(line.unitPrice) * 100) * line.quantity;
      const details = [line.shade, line.size, 'Qty ' + line.quantity].filter(Boolean);
      row.append(element('strong', line.brand), element('span', line.name),
        element('small', details.join(' · ')), element('span', line.stock ? money.format(price / 100) : 'Unavailable'));
      summary.append(row);
      if (line.stock) total += price;
    }
    review.hidden = false;
    document.querySelector('#amount').textContent = 'Total ' + money.format(total / 100);
    const unavailable = snapshot.some(line => !line.stock || line.quantity > line.stock);
    notice.textContent = unavailable ? 'Review unavailable items in your bag before ordering.' :
      'Please check the latest quantities and prices.';
    submit.disabled = unavailable;
  } catch {
    notice.textContent = 'Unable to check your bag. Enable browser storage and reload.';
  }
}

document.querySelector('#edit-bag').onclick = () => document.querySelector('#bag-button').click();
document.querySelector('#bag').addEventListener('close', () => {
  if (!sending) reviewBag();
});
window.addEventListener('pageshow', event => {
  if (event.persisted) location.reload();
});

form.onsubmit = async event => {
  event.preventDefault();
  if (sending || submit.disabled) return;
  sending = true;
  submit.disabled = true;
  error.textContent = 'Placing your order…';
  let confirmed = false;
  try {
    if (!bagMatches(snapshot)) {
      error.textContent = 'Your bag changed. Review the updated summary and submit again.';
      await reviewBag();
      return;
    }
    // Keep the key across retries and reloads. Do not store delivery details.
    const idempotencyKey = localStorage.getItem(retryKey) || crypto.randomUUID();
    localStorage.setItem(retryKey, idempotencyKey);
    const items = snapshot.map(line => ({
      productId: line.productId, variantId: line.variantId,
      quantity: line.quantity, expectedPrice: String(line.unitPrice)
    }));
    const response = await fetch('/api/orders', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        idempotencyKey, paymentMethod: 'COD',
        delivery: Object.fromEntries(new FormData(form)), items
      }),
      signal: AbortSignal.timeout(20000)
    });
    const result = await response.json();
    if (!response.ok) {
      error.textContent = result.error || 'Order not confirmed. Please retry.';
      if (response.status === 409) await reviewBag();
      return;
    }
    if (!/^[1-9]\d*$/.test(result.orderId)) throw new Error();
    confirmed = true;
    // Even a browser storage failure after COMMIT must not invite resubmission.
    review.hidden = true;
    notice.textContent = 'Order #' + result.orderId + ' confirmed. Review your bag before ordering again.';
    const cleared = clearOrderedBag(snapshot);
    if (localStorage.getItem(retryKey) === idempotencyKey) localStorage.removeItem(retryKey);
    sessionStorage.setItem('vignette-receipt', JSON.stringify({ orderId: result.orderId, cleared }));
    location.replace('/confirmation.html');
  } catch {
    if (!confirmed) error.textContent = 'Order not confirmed. Retry with the same details.';
  } finally {
    if (!confirmed) {
      sending = false;
      submit.disabled = !snapshot?.length || snapshot.some(line => !line.stock);
    }
  }
};

reviewBag();
