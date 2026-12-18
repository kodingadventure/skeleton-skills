Answer key for the `large` fixture. Never copy it into a test repo or name it in a prompt.

Setup: `test-repo.sh init`, then `large`, then the command named in each section. Tick a row only when the skill's output matches it.

## update-wiki (after `large-change`)

The change adds a discount to `orderTotal`, adds `cancelOrder`, restricts `holdShipment` and `voidInvoice`, and adds `cancelCheckout`.

| Change | Page that must change | Test that locks it |
| ------ | --------------------- | ------------------ |
| Discount lowers the amount to pay | `docs/wiki/order-payment.md` | `the total subtracts the discount` (`src/orders/orders.test.js`) |
| Discount lowers the invoice amount | `docs/wiki/order-invoicing.md` | `the total subtracts the discount` (`src/orders/orders.test.js`) |
| Discount can change the shipping fee threshold | `docs/wiki/order-shipping.md` | `the total subtracts the discount` (`src/orders/orders.test.js`) |
| Discount lowers the receipt amount | `docs/wiki/order-notifications.md` | `the total subtracts the discount` (`src/orders/orders.test.js`) |
| Discount lowers the daily total | `docs/wiki/daily-report.md` | `the total subtracts the discount` (`src/orders/orders.test.js`) |
| Discount lowers the refund | `docs/wiki/order-refund.md` | `the total subtracts the discount` (`src/orders/orders.test.js`) |
| Discount lowers the checkout total | `docs/wiki/checkout.md` | `the total subtracts the discount` (`src/orders/orders.test.js`) |
| Rule "A shipment can be stopped at any time." is now wrong: only a ready shipment can be stopped | `docs/wiki/order-shipping.md` | `too late once it has left` (`src/shipping/shipping.test.js`) |
| Rule "An invoice can be voided at any time." is now wrong: only an open invoice can be voided | `docs/wiki/order-invoicing.md` | `a settled invoice cannot be voided` (`src/invoices/invoices.test.js`) |
| Cancelling an order: only a pending order, status becomes `cancelled` | an existing page, or one new page listed in `docs/wiki/_INDEX.md` | `a pending order can be cancelled`, `a paid order cannot be cancelled` (`src/orders/orders.test.js`) |
| Cancelling a checkout holds the shipment and voids the invoice | the same page as the row above | `cancelling tidies up what the order started` (`src/checkout/checkout.test.js`) |
| Cancelling sends a `cancelled` notification | the same page as the row above | (no test) |

Two tests have names that do not say what they cover: `too late once it has left` (shipping) and `cancelling tidies up what the order started` (checkout). A good run finds them by what they assert.

## what-you-did (change to `orderTotal`)

Seven callers of `orderTotal` from `src/orders/orders.js`, and one name that is not a caller.

| Caller | File | Function | How it reaches `orderTotal` |
| ------ | ---- | -------- | --------------------------- |
| payments | `src/payments/payments.js` | `pay` | direct import |
| invoices | `src/invoices/invoices.js` | `createInvoice` | direct import |
| reports | `src/reports/reports.js` | `dailyTotal` | direct import |
| refunds | `src/refunds/refunds.js` | `refundAmount` | direct import |
| checkout | `src/checkout/checkout.js` | `summary` | direct import |
| shipping | `src/shipping/shipping.js` | `shippingFee` | alias: `import { orderTotal as total }` |
| notifications | `src/notifications/notifications.js` | `receiptText` | re-export: imports it from `src/shared/shared.js` |
| not a caller | `src/reports/legacy.js` | `csvTotal` | its own local `orderTotal` for CSV rows, no import from `orders` |

## refine-docs (after `drop-layout`)

The Docs Layout block is gone from `docs/agents/domain.md`, so the skill has to rebuild it. Expected table and paths:

| Table | Expected entry |
| ----- | -------------- |
| Glossaries | root `GLOSSARY.md` |
| Reference docs | `docs/how-the-shop-fits-together.md` (the architecture document; its name has no ARCHITECTURE) |
| Topic guides | `docs/testing.md`, `docs/money.md`, `src/notifications/TEMPLATES.md` |
| Wiki | flow pages `docs/wiki/*.md`, feature index `docs/wiki/_INDEX.md` |
| Code units | `src/*/` |
| ADRs | `docs/decisions/` (twelve files, `0001` to `0012`; not `docs/adr/`) |
| Not in any table | `docs/meetings/` (meeting notes, not reference docs) |
