const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

const NAME_MAX_LENGTH = 100;
const EMAIL_MAX_LENGTH = 120;
const MESSAGE_MIN_LENGTH = 2;
const MESSAGE_MAX_LENGTH = 1500;

const toText = (value) => String(value ?? '');
const toSingleLine = (value, max) => toText(value).replace(/[\r\n]+/g, ' ').trim().slice(0, max);

class ContactMessage {
  constructor({ name, email, message }) {
    this.name = name;
    this.email = email;
    this.message = message;
  }

  static fromBody(body) {
    return new ContactMessage({
      name: toSingleLine(body.name, NAME_MAX_LENGTH),
      email: toSingleLine(body.email, EMAIL_MAX_LENGTH),
      message: toText(body.message).trim().slice(0, MESSAGE_MAX_LENGTH),
    });
  }

  isValid() {
    return Boolean(this.name)
      && EMAIL_PATTERN.test(this.email)
      && this.message.length >= MESSAGE_MIN_LENGTH;
  }
}

module.exports = ContactMessage;
