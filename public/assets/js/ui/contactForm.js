import { sendContactMessage } from '../api/contactApi.js';

const TEXT = {
  sending: 'Sending...',
  success: 'Thank you! Your message has been sent.',
  failure: 'Something went wrong. Please try again.',
  network: 'Could not reach the server. Please try again.',
};

export function initContactForm() {
  const form = document.getElementById('contact-form');
  const statusEl = document.getElementById('status');
  const sendBtn = document.getElementById('send');

  const setStatus = (text, kind = '') => {
    statusEl.textContent = text;
    statusEl.className = kind;
  };

  async function handleSubmit(event) {
    event.preventDefault();
    const data = Object.fromEntries(new FormData(form));
    sendBtn.disabled = true;
    setStatus(TEXT.sending);

    try {
      const result = await sendContactMessage(data);
      if (result.ok) {
        form.reset();
        setStatus(TEXT.success, 'ok');
      } else {
        setStatus(result.error || TEXT.failure, 'err');
      }
    } catch {
      setStatus(TEXT.network, 'err');
    } finally {
      sendBtn.disabled = false;
    }
  }

  form.addEventListener('submit', handleSubmit);
}
