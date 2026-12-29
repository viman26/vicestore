import { afterEach, describe, expect, it, vi } from "vitest";
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { useState } from "react";
import { changeDelivery, DeliveryNotes, DeliverySelect } from "@/components/site/DeliveryControls";
import type { Customer } from "@/lib/cart";

afterEach(cleanup);
const form: Customer = { name: "", first: "", father: "", family: "", phone: "", address: "", notes: "Keep me", company: "qadmous", governorate: "Homs", area: "حمص", branch: "الحضارة", shipDetails: "Old details" };

describe("cart delivery controls", () => {
  it.each([
    ["company", "", "", ""],
    ["governorate", "Homs", "", ""],
    ["area", "Homs", "حمص", ""],
    ["branch", "Homs", "حمص", "الحضارة"],
  ] as const)("clears %s and dependent selections without losing customer notes", (key, governorate, area, branch) => {
    const next = changeDelivery(form, key, "");
    expect(next[key]).toBe("");
    if (key !== "governorate") expect(next.governorate).toBe(governorate);
    if (key !== "area") expect(next.area).toBe(area);
    if (key !== "branch") expect(next.branch).toBe(branch);
    expect(next.shipDetails).toBe("");
    expect(next.notes).toBe("Keep me");
    expect(form.branch).toBe("الحضارة");
  });
  it("changes company without retaining its old delivery destination", () => {
    expect(changeDelivery(form, "company", "new")).toMatchObject({ company: "new", governorate: "", area: "", branch: "", shipDetails: "" });
  });
  it("starts blank, allows selection, and clears with its inline button", () => {
    const changed = vi.fn();
    function Control() {
      const [value, setValue] = useState("");
      return <DeliverySelect label="Governorate" value={value} onChange={(v) => { setValue(v); changed(v); }}><option value="Homs">Homs</option></DeliverySelect>;
    }
    render(<Control />);
    const select = screen.getByRole("combobox", { name: "Governorate" });
    expect(select).toHaveValue("");
    expect(screen.getByRole("button", { name: "Clear Governorate" })).toBeDisabled();
    fireEvent.change(select, { target: { value: "Homs" } });
    expect(select).toHaveValue("Homs");
    fireEvent.click(screen.getByRole("button", { name: "Clear Governorate" }));
    expect(select).toHaveValue("");
    expect(changed).toHaveBeenLastCalledWith("");
  });
  it("limits typed or pasted notes to 200 characters", () => {
    const changed = vi.fn();
    render(<DeliveryNotes value="" onChange={changed} />);
    const notes = screen.getByRole("textbox", { name: "Notes (optional)" });
    expect(notes).toHaveAttribute("maxlength", "200");
    fireEvent.change(notes, { target: { value: "ا".repeat(205) } });
    expect(changed).toHaveBeenLastCalledWith("ا".repeat(200));
  });
});