# Roadmap

- [x] Verify compact inline promo entry on mobile and desktop (44px unchanged height at 393/1280px)
- [x] Diagnose live order saving: coupon_phone execute permission blocks the orders expression index; reproduce and verify repair with guest/member SQL tests
- [x] Preserve receipt/cart and reset checkout after permission errors; isolated browser checks and 24 checkout regression tests passed
- [ ] Apply supabase-order-permission-repair.sql in the original store database (owner SQL access required; this project's connected database is separate and empty)
- [ ] Verify a real order after the owner applies the repair (test-order permission unanswered)

- [x] Update cart Delivery branch label, blank dropdowns with trash clear buttons, and 200-character Notes limit
- [x] Verify delivery clearing and dependent resets with tests and actual mobile-sized checkout (9 tests passed)

- [x] Add a floating product purchase bar with current price and selections, keeping the inline button
- [x] Verify top/bottom purchases, size prompt, selected quantity, cart/size-guide hiding, footer clearance and navigation cleanup at 320/393/679/1280px

- [x] Keep the shop in place while the cart is open and restore its position on close
- [x] Verify cart close by outside tap, close button and Escape on mobile and desktop (320/393/1280px Chromium checks passed)
- [x] Run scroll-lock regression tests (4 passed, including simulated browser scroll reset and navigation)

- [x] Display admin order and receipt amounts in the selected storefront currency, preserving USD storage
- [x] Show My orders together by default with All/Active/History filtering and finished-status glows
- [x] Verify these displays with isolated data, without creating or changing live orders (admin display tests and desktop/mobile browser checks passed)

- [x] Replace the full-page storefront spinner with a neutral branded shell and progressive live content
- [x] Start catalog/settings together, reuse in-flight reads, and refresh in-memory content on navigation/focus/reconnection
- [x] Verify delayed settings, hidden sections, fresh content and refresh behavior with tests and browser checks (60 tests passed; live and delayed-network Chromium checks passed)

- [x] Verify listed-size ordering with tests and live/isolated product browser checks; bundle selectors share the same helper
- [x] Verify homepage/logo and product sharing tags, server-rendered product metadata, and product image accessibility (actual WhatsApp preview requires publishing)

- [x] Improve Shipping & FAQ mobile native typing and caret visibility; isolated light/dark mobile browser checks passed for editing, FAQ Save/Discard and shipping Save (real phone/admin session remains unverified below)

- [x] Add automatic profile repair and deleted-account session checks
- [ ] Verify account lifecycle tests and isolated browser behavior
- [ ] Apply supabase-account-lifecycle.sql to the original store database (requires owner's SQL Editor)
- [ ] Verify real signup, customer visibility and account deletion with the owner’s Supabase admin access

- [ ] Add optional weight in grams to admin and storefront size guides
- [ ] Add saved FAQ management with add/edit/remove/reorder controls
- [ ] Replace the normal call card with WhatsApp contact and verify the changes

- [x] Prevent hidden sections and navigation flashing on refresh for first-time visitors
- [x] Fix mobile dashboard text focus and price entry
- [x] Make visibility controls complete and clearly labelled, including Bundles
- [x] Verify these changes with tests and isolated browser checks
- [ ] Verify real-device mobile typing and live admin saves (requires owner’s phone and admin session)

- [x] Fix banner upload staging, validation and persistent failure feedback (automated tests passed)
- [x] Add saved admin controls for Singles and Bundles headings (automated tests passed)
- [ ] Verify banner and heading changes (live admin verification requires an admin session)

- [x] Confirm official social links and remove Our Story everywhere
- [x] Seamless right-to-left announcement ticker
- [x] Add light/dark switch and verify both versions

- [x] Fix logos (re-uploaded, loading correctly)
- [x] Verify whole site loads without errors (all routes clean, build OK)
- [x] Phone-screen review of all pages (no overflow, spacing fine)
- [x] WhatsApp order number set to +963 962 460 418 (from Ahmad)
- [x] Test order flow end to end: cart → checkout → WhatsApp opens with correct number
- [x] Admin Sections tab + Bundles in navigation
- [x] Admin Drops tab: covers, products, archive, close timer + blur
- [x] Product star ratings (sign-in required) — needs ratings SQL run on database
- [x] Crew banner between Drops and Singles

- [ ] Add staged homepage section ordering in Admin Sections and render it on the storefront
- [ ] Verify ordering, Save/Discard and unchanged default layout without live writes

- [ ] Add manual USD/SYP display controls in Admin Payment without changing USD calculations
- [ ] Add optional selected-color info in Admin Designs and product pages
- [ ] Verify currency switching, discounts, pending display, saved settings, and color notes without live writes

- [x] Remove coupon customer-number placeholder and add individual unlimited/member-only/everyone usage controls
- [x] Update shared checkout validation and prepare server-enforced guest coupon SQL; 19 targeted tests, isolated SQL regressions, and desktop/mobile admin checks passed
- [ ] Apply supabase-coupon-usage.sql to the original store database (requires owner's SQL Editor)
- [x] Confirm birthday remains optional in manual signup/profile; birthday validation tests and mobile signup picker check passed (no SQL needed)
- [ ] Update pre-existing share-image tests for the configured domain (2 unrelated full-suite failures; no sharing code changed)
