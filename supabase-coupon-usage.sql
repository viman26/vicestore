-- Coupon usage + server-side order total check. Run once in the ORIGINAL store SQL Editor.
-- SQL tab title: coupon-usage. No birthday SQL is needed (account metadata).
-- Guests are identified by checkout phone, not a verified personal identity.
BEGIN;
CREATE OR REPLACE FUNCTION public.coupon_phone(raw text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT CASE WHEN digits ~ '^09[0-9]{8}$' THEN digits
              WHEN digits ~ '^9639[0-9]{8}$' THEN '0' || substr(digits, 4)
              ELSE NULL END
  FROM (SELECT regexp_replace(coalesce(raw, ''), '[^0-9]', '', 'g') AS digits) p;
$$;
REVOKE ALL ON FUNCTION public.coupon_phone(text) FROM public, anon, authenticated;
-- The expression index evaluates this pure helper as the inserting customer.
-- It only normalizes its argument; it cannot read orders or other stored data.
GRANT EXECUTE ON FUNCTION public.coupon_phone(text) TO anon, authenticated;
CREATE INDEX IF NOT EXISTS orders_coupon_phone_idx ON public.orders (public.coupon_phone(phone));
CREATE INDEX IF NOT EXISTS orders_coupon_user_idx ON public.orders (user_id);
-- Every new order's total is recomputed from the real product/bundle prices and the
-- coupon rules in store_settings.coupons_json; a mismatching total is rejected.
CREATE OR REPLACE FUNCTION public.verify_order_total() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  it jsonb; c jsonb; cats jsonb; sg jsonb;
  unit numeric; qty int; cat text;
  subtotal numeric := 0; elig_items int := 0; elig_total numeric := 0; all_items int := 0;
  discount numeric := 0; code text; cust int; expected numeric;
  usage text; phone_key text;
BEGIN
  PERFORM set_config('vice.lines', '', true);
  FOR it IN SELECT * FROM jsonb_array_elements(COALESCE(NEW.items, '[]'::jsonb)) LOOP
    IF it->>'kind' = 'coupon' THEN
      IF code IS NOT NULL THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
      code := upper(trim(it->>'code')); CONTINUE;
    END IF;
    IF it->>'kind' NOT IN ('single', 'bundle') THEN CONTINUE; END IF;
    qty := GREATEST(1, COALESCE((it->>'qty')::int, 1));
    IF it->>'kind' = 'bundle' THEN
      SELECT price INTO unit FROM bundles WHERE id = it->>'bundleId';
      cat := 'bundle';
    ELSE
      SELECT CASE WHEN sale_price IS NOT NULL AND sale_price < price THEN sale_price ELSE price END, category
        INTO unit, cat FROM products WHERE id = it->'pieces'->0->>'productId';
      IF it->>'suggestionId' IS NOT NULL AND unit IS NOT NULL THEN
        SELECT e INTO sg FROM store_settings s, jsonb_array_elements(s.value::jsonb) e
          WHERE s.key = 'suggestions_json' AND e->>'id' = it->>'suggestionId'
            AND e->>'productId' = it->'pieces'->0->>'productId'
            AND COALESCE((e->>'active')::boolean, false) LIMIT 1;
        IF sg IS NOT NULL AND sg->>'price' IS NOT NULL AND (sg->>'price')::numeric > 0
           AND (sg->>'price')::numeric < unit
           AND EXISTS (SELECT 1 FROM jsonb_array_elements(NEW.items) o, jsonb_array_elements(o->'pieces') pc
                       WHERE o->>'kind' IN ('single','bundle') AND o->>'suggestionId' IS NULL
                         AND (sg->'triggerIds') ? (pc->>'productId')) THEN
          unit := (sg->>'price')::numeric;
        END IF;
        sg := NULL;
      END IF;
    END IF;
    IF unit IS NULL THEN RAISE EXCEPTION 'PRICE_MISMATCH: unknown item'; END IF;
    subtotal := subtotal + unit * qty;
    all_items := all_items + qty;
    it := jsonb_set(it, '{cat}', to_jsonb(cat));
    -- remember lines for coupon eligibility
    PERFORM set_config('vice.lines', COALESCE(current_setting('vice.lines', true), '') || cat || ':' || qty || ':' || (unit * qty) || ';', true);
  END LOOP;

  IF code IS NOT NULL THEN
    SELECT e INTO c FROM store_settings s, jsonb_array_elements(s.value::jsonb) e
      WHERE s.key = 'coupons_json' AND upper(e->>'code') = code LIMIT 1;
    IF c IS NULL OR NOT COALESCE((c->>'active')::boolean, false) THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
    IF c->>'startsAt' IS NOT NULL AND now() < (c->>'startsAt')::timestamptz THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
    IF c->>'endsAt' IS NOT NULL AND now() > (c->>'endsAt')::timestamptz THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
    IF auth.uid() IS NOT NULL THEN
      cust := (('x' || substr(replace(auth.uid()::text, '-', ''), 1, 8))::bit(32)::bigint & 4294967295) % 90000 + 10000;
    END IF;
    IF c->>'audience' = 'members' AND auth.uid() IS NULL THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
    IF jsonb_array_length(COALESCE(c->'customerIds', '[]')) > 0 AND (cust IS NULL OR NOT (c->'customerIds') @> to_jsonb(cust)) THEN
      RAISE EXCEPTION 'COUPON_INVALID';
    END IF;
    usage := COALESCE(c->>'usageLimit', CASE WHEN COALESCE((c->>'oncePerCustomer')::boolean, false) THEN 'members_once' ELSE 'unlimited' END);
    IF usage NOT IN ('unlimited', 'members_once', 'everyone_once') THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
    IF NEW.user_id IS DISTINCT FROM auth.uid() THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
    IF usage <> 'unlimited' THEN
      -- Serialize attempts for this code, including simultaneous member/guest orders.
      PERFORM pg_advisory_xact_lock(hashtextextended('vice.coupon:' || code, 0));
      phone_key := public.coupon_phone(NEW.phone);
      IF usage = 'members_once' AND auth.uid() IS NULL THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
      IF usage = 'everyone_once' AND phone_key IS NULL THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
      IF EXISTS (SELECT 1 FROM public.orders o, jsonb_array_elements(o.items) x
          WHERE lower(trim(o.status)) NOT IN ('canceled', 'cancelled', 'declined')
            AND x->>'kind' = 'coupon' AND upper(trim(x->>'code')) = code
            AND ((auth.uid() IS NOT NULL AND o.user_id = auth.uid())
                 OR (usage = 'everyone_once' AND public.coupon_phone(o.phone) = phone_key))) THEN
        RAISE EXCEPTION 'COUPON_INVALID';
      END IF;
    END IF;
    cats := COALESCE(c->'categories', '[]');
    SELECT COALESCE(sum(split_part(l, ':', 2)::int), 0), COALESCE(sum(split_part(l, ':', 3)::numeric), 0)
      INTO elig_items, elig_total
      FROM unnest(string_to_array(current_setting('vice.lines', true), ';')) l
      WHERE l <> '' AND (jsonb_array_length(cats) = 0 OR cats ? split_part(l, ':', 1));
    IF elig_items = 0 OR elig_items < COALESCE((c->>'minItems')::int, 0)
       OR subtotal < COALESCE((c->>'minSpend')::numeric, 0) THEN RAISE EXCEPTION 'COUPON_INVALID'; END IF;
    IF c->>'type' = 'percent' THEN discount := round(elig_total * LEAST(100, (c->>'value')::numeric) / 100);
    ELSE discount := LEAST(elig_total, (c->>'value')::numeric); END IF;
  END IF;
  PERFORM set_config('vice.lines', '', true);

  expected := GREATEST(0, subtotal - GREATEST(0, discount));
  IF abs(COALESCE(NEW.total, -1) - expected) > 0.01 THEN
    RAISE EXCEPTION 'PRICE_MISMATCH: expected %', expected;
  END IF;
  NEW.total := expected;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS verify_order_total ON public.orders;
CREATE TRIGGER verify_order_total BEFORE INSERT ON public.orders
  FOR EACH ROW EXECUTE FUNCTION public.verify_order_total();

REVOKE ALL ON FUNCTION public.verify_order_total() FROM public, anon, authenticated;
COMMIT;
