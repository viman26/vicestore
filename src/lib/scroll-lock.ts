/** Call from an effect or event handler, never during rendering. */
export function lockPageScroll(): () => void {
  const { body, documentElement: root } = document;
  const x = window.scrollX;
  const y = window.scrollY;
  const page = window.location.href;
  const properties = ["position", "top", "left", "width", "overflow"] as const;
  const previous = properties.map((property) => ({
    property,
    value: body.style.getPropertyValue(property),
    priority: body.style.getPropertyPriority(property),
  }));
  const rootOverflow = root.style.getPropertyValue("overflow");
  const rootPriority = root.style.getPropertyPriority("overflow");
  body.style.position = "fixed";
  body.style.top = `-${y}px`;
  body.style.left = `-${x}px`;
  body.style.width = "100%";
  body.style.overflow = "hidden";
  root.style.overflow = "hidden";

  let released = false;
  return () => {
    if (released) return;
    released = true;
    for (const { property, value, priority } of previous) {
      if (value) body.style.setProperty(property, value, priority);
      else body.style.removeProperty(property);
    }
    if (rootOverflow) root.style.setProperty("overflow", rootOverflow, rootPriority);
    else root.style.removeProperty("overflow");
    // Navigation owns its new position; do not restore the previous page's offset.
    if (window.location.href === page) {
      window.scrollTo({ left: x, top: y, behavior: "instant" });
    }
  };
}