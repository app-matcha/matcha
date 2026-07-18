/**
 * Smooth-scroll to an element by id, accounting for the sticky header height.
 */
export function scrollToId(id: string, offset = 80): void {
  const el = document.getElementById(id);
  if (!el) return;
  const prefersReduced = window.matchMedia(
    "(prefers-reduced-motion: reduce)",
  ).matches;
  window.scrollTo({
    top: el.getBoundingClientRect().top + window.scrollY - offset,
    behavior: prefersReduced ? "auto" : "smooth",
  });
}
