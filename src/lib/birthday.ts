import { format, isValid, parse } from "date-fns";

// Date-only values avoid a birthday shifting when the customer's timezone changes.
export function birthdayDate(value: string): Date | undefined {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) return undefined;
  const date = parse(value, "yyyy-MM-dd", new Date(2000, 0, 1));
  return isValid(date) && format(date, "yyyy-MM-dd") === value ? date : undefined;
}

export function validBirthday(value: string, today = new Date()): boolean {
  if (!value) return true;
  const date = birthdayDate(value);
  return !!date && value <= format(today, "yyyy-MM-dd");
}