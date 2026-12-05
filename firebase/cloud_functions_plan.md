# Cloud Functions implementation plan

Implement these server-side functions before production:

1. `createOrder`
   - Validate Firebase ID token and buyer approval.
   - Load products/offers from Firestore; never trust client prices.
   - Verify each seller, MOQ, availability, and quantity.
   - Use a Firestore transaction to reserve/decrement stock and create order.
   - Calculate totals and delivery quote from trusted data.
   - Make requests idempotent to prevent duplicate orders.

2. `approveBusiness`
   - Callable only by an administrator verified through a custom claim.
   - Update approval status and record who approved it and when.

3. `submitDeliveryQuote`
   - Validate transporter approval, vehicle capacity, coverage area, and quote expiry.

4. `updateDeliveryStatus`
   - Allow only the assigned transporter or authorized admin to transition status.
   - Record timestamps and audit history.

5. `sendOrderNotification`
   - Trigger on status changes and send Firebase Cloud Messaging messages.

6. `generateInvoice`
   - Produce an immutable order snapshot with line items, tax/fees if applicable,
     delivery charge, payment state, and invoice number.

The starter Flutter order service is explicitly not a secure production stock reservation system.
