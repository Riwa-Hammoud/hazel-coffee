const ACTIVE_CLASS = 'is-active';
// Shrinks the viewport to a thin band so a section counts as "in view" near the middle of the screen.
const OBSERVER_MARGIN = '-40% 0px -55% 0px';

// Highlights the nav link of the section currently in view.
export function initNavHighlight() {
  if (!('IntersectionObserver' in window)) return;

  const navLinks = [...document.querySelectorAll('.site-nav a')];
  const sections = navLinks
    .map((link) => document.querySelector(link.getAttribute('href')))
    .filter(Boolean);

  const setActive = (sectionId) => {
    navLinks.forEach((link) => {
      link.classList.toggle(ACTIVE_CLASS, link.getAttribute('href') === `#${sectionId}`);
    });
  };

  const observer = new IntersectionObserver((entries) => {
    entries.filter((entry) => entry.isIntersecting).forEach((entry) => setActive(entry.target.id));
  }, { rootMargin: OBSERVER_MARGIN });

  sections.forEach((section) => observer.observe(section));
}
