import { describe, expect, it } from "vitest";
import { birthdayDate, validBirthday } from "@/lib/birthday";

describe("account birthday", () => {
  const today = new Date(2026, 11, 28);
  it("is optional", () => { expect(validBirthday("", today)).toBe(true); });
  it("accepts real date-only birthdays including leap days", () => {
    expect(validBirthday("2000-02-29", today)).toBe(true);
    expect(birthdayDate("2000-02-29")?.getDate()).toBe(29);
  });
  it("rejects invalid dates", () => {
    for (const value of ["2001-02-29", "2000-13-01", "not a date", "01/02/2000"]) expect(validBirthday(value, today)).toBe(false);
  });
  it("rejects future birthdays but accepts today", () => {
    expect(validBirthday("2026-12-29", today)).toBe(false);
    expect(validBirthday("2026-12-28", today)).toBe(true);
  });
});