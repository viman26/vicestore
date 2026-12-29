import { useState } from "react";
import { format } from "date-fns";
import { CalendarIcon } from "lucide-react";
import { Calendar } from "@/components/ui/calendar";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { birthdayDate } from "@/lib/birthday";

export function BirthdayField({ value, onChange }: { value: string; onChange: (value: string) => void }) {
  const [open, setOpen] = useState(false);
  const selected = birthdayDate(value);
  const today = new Date();
  return (
    <div className="space-y-1.5">
      <Popover open={open} onOpenChange={setOpen}>
        <PopoverTrigger asChild>
          <button type="button" aria-label="Birthday (optional)" className="flex w-full items-center gap-2 border border-border bg-background px-3 py-2 text-left text-sm text-foreground">
            <CalendarIcon size={16} className="shrink-0 text-muted-foreground" />
            {selected ? format(selected, "d MMM yyyy") : <span className="text-muted-foreground">Birthday (optional)</span>}
          </button>
        </PopoverTrigger>
        <PopoverContent align="start" className="w-auto max-w-[calc(100vw-2rem)] p-0">
          <Calendar mode="single" captionLayout="dropdown" startMonth={new Date(1900, 0)} endMonth={today} defaultMonth={selected ?? new Date(2000, 0)} selected={selected} disabled={{ after: today }} onSelect={(date) => { onChange(date ? format(date, "yyyy-MM-dd") : ""); setOpen(false); }} className="pointer-events-auto" />
        </PopoverContent>
      </Popover>
      {value && <button type="button" onClick={() => onChange("")} className="text-xs text-muted-foreground underline">Remove birthday</button>}
    </div>
  );
}