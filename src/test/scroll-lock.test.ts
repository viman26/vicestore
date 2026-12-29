import { afterEach, describe, expect, it, vi } from "vitest";
import { lockPageScroll } from "@/lib/scroll-lock";

afterEach(() => {
  vi.restoreAllMocks();
  document.body.removeAttribute("style");
  document.documentElement.removeAttribute("style");
  window.history.replaceState(null, "", "/");
});

describe("cart page scroll lock", () => {
  it("holds the background at its offset and restores it even if the browser resets to zero", () => {
    vi.spyOn(window, "scrollX", "get").mockReturnValue(0);
    const scrollY = vi.spyOn(window, "scrollY", "get").mockReturnValue(1390);
    const scrollTo = vi.spyOn(window, "scrollTo");
    const unlock = lockPageScroll();
    expect(document.body.style.position).toBe("fixed");
    expect(document.body.style.top).toBe("-1390px");
    expect(document.documentElement.style.overflow).toBe("hidden");
    scrollY.mockReturnValue(0);
    unlock();
    expect(scrollTo).toHaveBeenCalledWith({ left: 0, top: 1390, behavior: "instant" });
    expect(document.body.style.position).toBe("");
    expect(document.documentElement.style.overflow).toBe("");
  });

  it("restores pre-existing styles and leaves unrelated styles untouched", () => {
    document.body.style.setProperty("position", "relative", "important");
    document.body.style.width = "90%";
    document.body.style.color = "red";
    document.documentElement.style.setProperty("overflow", "auto", "important");
    const unlock = lockPageScroll();
    unlock();
    expect(document.body.style.position).toBe("relative");
    expect(document.body.style.getPropertyPriority("position")).toBe("important");
    expect(document.body.style.width).toBe("90%");
    expect(document.body.style.color).toBe("red");
    expect(document.documentElement.style.overflow).toBe("auto");
    expect(document.documentElement.style.getPropertyPriority("overflow")).toBe("important");
  });

  it("does not restore the old offset after navigating to another page", () => {
    const scrollTo = vi.spyOn(window, "scrollTo");
    const unlock = lockPageScroll();
    window.history.pushState(null, "", "/shipping");
    unlock();
    expect(scrollTo).not.toHaveBeenCalled();
    expect(document.body.style.position).toBe("");
  });

  it("only releases once", () => {
    const scrollTo = vi.spyOn(window, "scrollTo");
    const unlock = lockPageScroll();
    unlock();
    unlock();
    expect(scrollTo).toHaveBeenCalledTimes(1);
  });
});