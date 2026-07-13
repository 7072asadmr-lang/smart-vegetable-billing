# Database

The app uses one local SQLite database named `smart_vegetable_billing.db`.

## Tables

- `categories`: product groups with display order and active status
- `products`: prices, category, stock-ready fields, image path, favorites and archive status
- `customers`: optional customer details, purchase count, total spending and last purchase date
- `invoices`: invoice header, totals, customer snapshot and unique invoice number
- `invoice_items`: normalized line items with product snapshot, quantity, unit, rate and discounts
- `settings`: single-row shop configuration
- `app_events`: audit-ready local event log for future undo and sync features

## Indexes

- Product search index on name and keywords
- Invoice date index for reports
- Invoice search index for invoice number, customer name and phone
- Invoice item product index for history search and top-product reports

## Safety

- Foreign keys enabled
- WAL mode enabled for better durability
- Invoice numbers are unique
- Negative prices, quantities and discounts are blocked
- Invoice items cascade-delete with their invoice
