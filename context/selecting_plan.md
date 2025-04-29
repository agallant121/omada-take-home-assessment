# Billing System for SaaS Rails App - Implementation Checklist

## Database Models
1. Create Plan model (name, description, features, base_price)
2. Create BillingFrequency model (monthly, annual)
3. Create Subscription model (account reference, plan, billing_frequency, status, start_date, end_date)
4. Create Invoice model (subscription, amount, status, due_date, paid_date)
5. Create Account model (subscriptions, invoices, business name, business address)

## Plan Selection
6. Seed database with initial plans
7. Create plans controller and views
8. Implement plan comparison UI
9. Add ability for users to select a plan for an account

## Billing Frequency
9. Implement billing frequency selection UI
10. Add discount calculation logic (20% for annual billing)
11. Update pricing display based on selected frequency

## Checkout Process
12. Create checkout controller and views
13. Implement invoice generation for first payment

## Subscription Management
16. Update subscription status when invoice is paid
17. Implement webhooks for payment processor callbacks
18. Add subscription dashboard for users
19. Build subscription status indicators

## Testing
20. Unit tests for models and business logic
21. Integration tests for checkout flow
22. Test discount calculations
