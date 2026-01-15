# Omada – Take-Home Assessment

This README documents **only the changes I made** to the provided codebase in order to implement the billing and subscription requirements described in the prompt. Each section is organized **by file path**, with a brief explanation of what was added or modified, why it exists, and how it would be extended in a production system.

---

## Summary

The changes introduced:
- Explicit billing windows and anniversary logic
- Clear separation between billing, usage reporting, and enforcement
- Simulated but realistic payment and usage boundaries
- A service-oriented design that can be extended with background jobs and external integrations

All core requirements of the take-home prompt are addressed while keeping the implementation intentionally scoped, testable, and extensible.

## Personal Note
- I really enjoyed working on this and spent a fair amount of time digging into how billing and subscription systems are typically designed.
- When things got subtle or easy to overthink, using ChatGPT as a way to talk through ideas helped me stay unblocked and focused.
- I could have easily kept iterating on this past the suggested time window, but I made a conscious effort to focus on getting the core mechanics right.
- Overall, this was a fun challenge and something I’d be happy to continue refining or experimenting with further.

## AI / LLM Usage

- For this exercise, I used ChatGPT to bounce ideas around, clarify requirements, and help with explanations and documentation.
- I did not use Codex to generate business logic, as I wanted the implementation decisions and structure to come from me.
- I did use GitHub Copilot occasionally while typing, especially when writing a couple of Minitest tests (RSpec is what I’ve used most in production).
- I also kept notes as I worked through changes and had ChatGPT help turn those into clean markdown, which is reflected above when showing changes to each file.
- In my own projects, I do utilize tools like Codex with very targeted prompts and constraints to speed things up, while still reviewing and owning the final output.
- Chat history: `https://chatgpt.com/share/6968f49f-d258-8006-9780-c8b17c950961`

---

## app/models/subscription.rb

**What changed**
- Added billing window and anniversary logic:
  - `billing_window`
  - `billing_start_date`
  - `current_window_end`
- Added widget usage calculations for the current billing window:
  - `widgets_used_this_window`
  - `purchased_widgets_remaining`
  - `any_purchased_widgets_remaining?`
  - `widget_usage_overage_in_current_window?`
- Added hard enforcement entry point:
  - `consume_widget`
- Added invoice reconciliation helper:
  - `update_last_invoice_to_paid`

**Why**
- Encapsulates subscription-specific business logic in one place
- Ensures billing windows roll forward correctly based on invoice start/end dates
- Separates reporting (remaining widgets, overage detection) from enforcement

**How this would continue**
- `consume_widget` would be called by controllers or background jobs when widget usage events occur
- `update_last_invoice_to_paid` could be triggered by webhook callbacks in a real payment integration

---

## app/models/invoice.rb

**What changed**
- Added validations for billing period fields and payment consistency
- Added `mark_as_paid!` helper method
- Enforced rules around `paid_date` only being set when status is `paid`

**Why**
- Keeps invoice lifecycle rules self-contained
- Prevents invalid invoice states (e.g. paid date without paid status)
- Simplifies payment reconciliation logic for callers

**How this would continue**
- Additional invoice states (refunded, partially paid) could be added
- Line-item support could be introduced for usage overages
- Payment gateway callbacks could call `mark_as_paid!` after successful charges

---

## app/models/plan.rb

**What changed**
- Added `widget_limit` attribute and validation

**Why**
- Plans define the base allocation of widgets per billing period
- Keeps usage limits declarative and tied to the pricing model

**How this would continue**
- Per-widget overage pricing could be added to the plan
- Multiple usage dimensions could be supported by adding additional limits

---

## app/controllers/checkouts_controller.rb

**What changed**
- Updated checkout flow to:
  - Create the initial invoice
  - Immediately mark it as paid (simulated payment)
  - Activate the subscription

**Why**
- Demonstrates how subscription activation, billing, and payment reconciliation fit together
- Avoids external payment gateways per the prompt

**How this would continue**
- Payment processing would be replaced by a real gateway integration
- Failed payments could leave invoices pending or overdue
- Checkout logic could move into a dedicated service object

---

## app/services/billing/create_recurring_invoice.rb

**What changed**
- Introduced a dedicated service to generate recurring invoices
- Computes billing start/end dates based on subscription state
- Creates a pending invoice for the next billing window

**Why**
- Keeps billing logic out of controllers and models
- Makes invoice generation reusable and testable
- Provides a single entry point for recurring billing

**How this would continue**
- This service would be executed by a scheduled background job
- Idempotency checks could be added to avoid duplicate invoices
- Usage overage line items could be appended during invoice creation

---

## app/services/usage/widget_usage.rb

**What changed**
- Added a mocked usage service interface:
  - `call(account:, start_date:, end_date:)`

**Why**
- Represents an external usage tracking system
- Keeps usage concerns decoupled from billing logic

**How this would continue**
- Replace mock implementation with:
  - API calls
  - Event aggregation
  - Database-backed usage tables
- Could support near-real-time usage queries

---

## app/services/usage/consume_widget.rb

**What changed**
- Added a hard enforcement service:
  - Raises `LimitExceeded` when widget limits are reached

**Why**
- The prompt explicitly requires preventing usage beyond plan limits
- Centralizes enforcement in one clear location

**How this would continue**
- Could record usage events before allowing consumption
- Could be extended to support soft limits or warnings

---

## db/migrate/* (billing and widget-related migrations)

**What changed**
- Added billing period fields and description to invoices
- Added `widget_limit` to plans

**Why**
- Supports accurate billing window calculations
- Enables usage enforcement at the plan level

**How this would continue**
- Additional indices for billing queries
- Line-item tables for detailed invoice breakdowns
- Usage event persistence if usage tracking moved in-house

---

## test/models/subscription_test.rb

**What changed**
- Added tests for:
  - Billing window calculations
  - Widget usage reporting
  - Overage detection
  - Hard enforcement via `Usage::ConsumeWidget`

**Why**
- Validates critical billing logic
- Ensures enforcement for usage
- Keeps external dependencies stubbed and deterministic

**How this would continue**
- Integration tests covering full billing cycles
- Job tests for recurring invoice generation
- Payment failure and retry scenarios

---

## test/models/invoice_test.rb / test/models/plan_test.rb

**What changed**
- Added validations and lifecycle tests for invoices and plans

**Why**
- Ensures data integrity at the model level
- Prevents invalid billing and pricing states

**How this would continue**
- Tests for refunds, partial payments, and overages
- Different currencies



