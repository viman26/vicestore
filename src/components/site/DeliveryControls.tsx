import { ChevronDown, X } from "lucide-react";
import type { ReactNode } from "react";
import type { Customer } from "@/lib/cart";

const ARABIC_GOVERNORATES: Record<string, string> = {
  Damascus: "دمشق", "Rif Dimashq": "ريف دمشق", Aleppo: "حلب", Homs: "حمص",
  Hama: "حماة", Latakia: "اللاذقية", Tartus: "طرطوس", Daraa: "درعا",
  Idlib: "إدلب", "As-Suwayda": "السويداء", Quneitra: "القنيطرة",
  "Deir ez-Zor": "دير الزور", Raqqa: "الرقة", "Al-Hasakah": "الحسكة",
};

export const deliveryGovernorateName = (value: string) => ARABIC_GOVERNORATES[value] ?? value;

export function changeDelivery(form: Customer, key: "company" | "governorate" | "area" | "branch", value: string): Customer {
  const next = { ...form, [key]: value };
  if (key === "company") next.governorate = "";
  if (key === "company" || key === "governorate") next.area = "";
  if (key !== "branch") next.branch = "";
  if (key !== "branch" || value === "") next.shipDetails = "";
  return next;
}

export function DeliverySelect({ label, value, onChange, children }: {
  label: string; value: string; onChange: (value: string) => void; children: ReactNode;
}) {
  return (
    <div className="relative min-w-0">
      <select aria-label={label} className="field min-w-0 text-right" style={{ appearance: "none", paddingLeft: "2.75rem", paddingRight: "2.75rem" }} dir="rtl" lang="ar" value={value} onChange={(e) => onChange(e.target.value)}>
        <option value="" hidden disabled />
        {children}
      </select>
      <ChevronDown size={16} aria-hidden="true" className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-muted-foreground" />
      <button type="button" aria-label={`Clear ${label}`} title={`Clear ${label}`} disabled={!value} onClick={() => onChange("")}
        className="absolute right-0 top-0 grid h-11 w-11 place-items-center text-muted-foreground transition-colors hover:text-foreground focus-visible:outline-2 focus-visible:outline-ring disabled:pointer-events-none disabled:opacity-0">
        <X size={16} strokeWidth={1.5} aria-hidden="true" />
      </button>
    </div>
  );
}

export function DeliveryNotes({ value, onChange }: { value: string; onChange: (value: string) => void }) {
  return (
    <label className="block">
      <span className="nav-link mb-2 block">Notes (optional)</span>
      <textarea aria-label="Notes (optional)" className="field min-h-16 py-3" dir="auto" maxLength={200} value={value} onChange={(e) => onChange(e.target.value.slice(0, 200))} />
      <span className="mt-1 block text-right text-xs text-muted-foreground">{value.length}/200</span>
    </label>
  );
}