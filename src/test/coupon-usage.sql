-- Isolated regression fixture only. Never run this on the store database.
-- Harness creates mock tables/auth.uid(), then runs supabase-coupon-usage.sql.
INSERT INTO public.store_settings VALUES ('coupons_json', '[
  {"code":"GUEST","type":"percent","value":10,"active":true,"usageLimit":"everyone_once"},
  {"code":"OTHER","type":"percent","value":10,"active":true,"usageLimit":"everyone_once"},
  {"code":"OPEN","type":"percent","value":10,"active":true,"usageLimit":"unlimited"},
  {"code":"LEGACY","type":"percent","value":10,"active":true,"oncePerCustomer":true}
]');

CREATE FUNCTION pg_temp.attempt(code text, phone text, expected_ok boolean, amount numeric DEFAULT 90, owner uuid DEFAULT NULL) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE accepted boolean := false;
BEGIN
  BEGIN
    INSERT INTO public.orders VALUES (owner, phone,
      jsonb_build_array(jsonb_build_object('kind','single','qty',1,'pieces',jsonb_build_array(jsonb_build_object('productId','tee'))),
                       jsonb_build_object('kind','coupon','code',code)), amount, 'Pending');
    accepted := true;
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM NOT LIKE 'COUPON_INVALID%' AND SQLERRM NOT LIKE 'PRICE_MISMATCH%' THEN RAISE; END IF;
  END;
  IF accepted <> expected_ok THEN RAISE EXCEPTION 'Incorrect outcome for %, %, expected %', code, phone, expected_ok; END IF;
END $$;

-- Run real customer roles too: owner-only tests miss expression-index privileges.
GRANT USAGE ON SCHEMA public, auth TO anon, authenticated;
GRANT INSERT ON public.orders TO anon, authenticated;
SELECT set_config('test.uid', '', false);
SET ROLE anon;
INSERT INTO public.orders VALUES (NULL, '0955555555',
  '[{"kind":"single","qty":1,"pieces":[{"productId":"tee"}]}]',100,'Pending');
DO $$
BEGIN
  BEGIN
    INSERT INTO public.orders VALUES (NULL, '0955555555',
      '[{"kind":"single","qty":1,"pieces":[{"productId":"tee"}]}]',1,'Pending');
    RAISE EXCEPTION 'Incorrect total was accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM NOT LIKE 'PRICE_MISMATCH%' THEN RAISE; END IF;
  END;
END $$;
RESET ROLE;
SELECT set_config('test.uid','11111111-1111-1111-1111-111111111111',false);
SET ROLE authenticated;
INSERT INTO public.orders VALUES ('11111111-1111-1111-1111-111111111111','0966666666',
  '[{"kind":"single","qty":1,"pieces":[{"productId":"tee"}]}]',100,'Pending');
RESET ROLE;
SELECT set_config('test.uid', '', false);

DO $$ BEGIN
  IF public.coupon_phone('+963912345678') <> '0912345678'
     OR public.coupon_phone('0912345678') <> '0912345678'
     OR public.coupon_phone('123') IS NOT NULL THEN RAISE EXCEPTION 'Phone normalization failed'; END IF;
END $$;
SELECT pg_temp.attempt('GUEST','0912345678',true);
SELECT pg_temp.attempt('guest','+963912345678',false);
SELECT pg_temp.attempt('OTHER','0912345678',true);
SELECT pg_temp.attempt('OPEN','0912345678',true);
SELECT pg_temp.attempt('OPEN','0912345678',true);
SELECT pg_temp.attempt('LEGACY','0912345678',false);
SELECT pg_temp.attempt('GUEST','123',false);
SELECT pg_temp.attempt('GUEST','0999999999',false,1);
UPDATE public.orders SET status='Canceled' WHERE items->1->>'code'='GUEST';
SELECT pg_temp.attempt('GUEST','0912345678',true);
UPDATE public.orders SET status='Declined' WHERE items->1->>'code'='GUEST';
SELECT pg_temp.attempt('GUEST','0912345678',true);
SELECT set_config('test.uid','11111111-1111-1111-1111-111111111111',false);
SELECT pg_temp.attempt('GUEST','0912345678',false,90,'11111111-1111-1111-1111-111111111111');
SELECT pg_temp.attempt('GUEST','0922222222',true,90,'11111111-1111-1111-1111-111111111111');
SELECT pg_temp.attempt('GUEST','0933333333',false,90,'11111111-1111-1111-1111-111111111111');
SELECT pg_temp.attempt('LEGACY','0922222222',true,90,'11111111-1111-1111-1111-111111111111');
SELECT pg_temp.attempt('LEGACY','0933333333',false,90,'11111111-1111-1111-1111-111111111111');
SELECT pg_temp.attempt('OPEN','0933333333',false,90,'22222222-2222-2222-2222-222222222222');
DO $$
DECLARE accepted boolean := false;
BEGIN
  BEGIN
    INSERT INTO public.orders VALUES ('11111111-1111-1111-1111-111111111111','0944444444',
      '[{"kind":"single","qty":1,"pieces":[{"productId":"tee"}]},{"kind":"coupon","code":"OPEN"},{"kind":"coupon","code":"GUEST"}]',90,'Pending');
    accepted := true;
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM NOT LIKE 'COUPON_INVALID%' THEN RAISE; END IF;
  END;
  IF accepted THEN RAISE EXCEPTION 'Duplicate coupon lines accepted'; END IF;
END $$;