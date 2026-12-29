import { afterEach, describe, expect, it, vi } from "vitest";
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { CouponsTab } from "@/components/admin/CouponsTab";
import type { Coupon } from "@/lib/coupons";

const db = vi.hoisted(() => ({ read: vi.fn(), write: vi.fn() }));
vi.mock("@/lib/store-client", () => ({ storeClient: { from: () => ({ select: () => ({ eq: () => ({ maybeSingle: db.read }) }), upsert: db.write }) } }));
afterEach(() => { cleanup(); vi.clearAllMocks(); });

describe("individual coupon controls", () => {
  it("stages per-coupon limits and keeps other coupons unchanged through Save and Discard", async () => {
    const original: Coupon[] = [
      { code: "ONE", type: "percent", value: 10, active: true, oncePerCustomer: true },
      { code: "TWO", type: "fixed", value: 5, active: true },
    ];
    db.read.mockResolvedValue({ data: { value: JSON.stringify(original) } });
    db.write.mockResolvedValue({ error: null });
    render(<CouponsTab />);
    await screen.findByText("ONE");
    expect(screen.getByLabelText("Only for customer numbers (optional)")).not.toHaveAttribute("placeholder");
    fireEvent.click(screen.getAllByRole("button", { name: "Edit" })[0]!);
    expect(screen.getByLabelText("Usage limit")).toHaveValue("members_once");
    fireEvent.change(screen.getByLabelText("Usage limit"), { target: { value: "everyone_once" } });
    fireEvent.click(screen.getByRole("button", { name: "Update coupon" }));
    expect(db.write).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Discard" }));
    expect(screen.getByText(/once per signed-in customer/)).toBeVisible();
    fireEvent.click(screen.getAllByRole("button", { name: "Edit" })[0]!);
    fireEvent.change(screen.getByLabelText("Usage limit"), { target: { value: "everyone_once" } });
    fireEvent.click(screen.getByRole("button", { name: "Update coupon" }));
    fireEvent.click(screen.getByRole("button", { name: "Save changes" }));
    await screen.findByText("Saved ✓");
    const row = db.write.mock.calls[0]?.[0] as { value: string };
    const saved = JSON.parse(row.value) as Coupon[];
    expect(saved[0]?.usageLimit).toBe("everyone_once");
    expect(saved[1]).toEqual(original[1]);
  });
});