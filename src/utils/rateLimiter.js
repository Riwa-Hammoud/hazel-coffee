const withinWindow = (timestamps, now, windowMs) => timestamps.filter((t) => now - t < windowMs);

// In-memory sliding-window limiter: a cap per key (IP) plus a cap across all keys.
class RateLimiter {
  #perKey;
  #global;
  #keyHits = new Map();
  #globalHits = [];

  constructor({ perIp, global }) {
    this.#perKey = perIp;
    this.#global = global;
  }

  allow(key) {
    const now = Date.now();

    this.#globalHits = withinWindow(this.#globalHits, now, this.#global.windowMs);
    this.#forgetIdleKeys(now);
    const hits = withinWindow(this.#keyHits.get(key) ?? [], now, this.#perKey.windowMs);

    const allowed = hits.length < this.#perKey.limit && this.#globalHits.length < this.#global.limit;
    if (allowed) {
      hits.push(now);
      this.#globalHits.push(now);
    }
    this.#keyHits.set(key, hits);
    return allowed;
  }

  // Forget visitors whose last hit is outside the window.
  #forgetIdleKeys(now) {
    for (const [key, hits] of this.#keyHits) {
      const lastHit = hits[hits.length - 1];
      if (lastHit === undefined || now - lastHit >= this.#perKey.windowMs) this.#keyHits.delete(key);
    }
  }
}

module.exports = RateLimiter;
