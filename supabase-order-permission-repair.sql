-- Run in the ORIGINAL store database SQL Editor, not the separate Cloud database.
-- Restores the pure normalizer required by orders_coupon_phone_idx on every insert.
-- Does not grant access to customer records or bypass order validation / RLS.
GRANT EXECUTE ON FUNCTION public.coupon_phone(text) TO anon, authenticated;