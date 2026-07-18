/**
 * Smooth-scroll to an element by id, accounting for the sticky header height.
 */
export function scrollToId(id: string, offset = 80): void {
  const el = document.getElementById(id);
  if (!el) return;
  window.scrollTo({
    top: el.getBoundingClientRect().top + window.scrollY - offset,
    behavior: "smooth",
  });
}
