require "test_helper"

# This test demonstrates basic money-rails usage for the billing system challenge
# These show realistic scenarios candidates will encounter without overcomplicating
class MoneyHandlingTest < ActiveSupport::TestCase
  test "basic money object creation for plan pricing" do
    # Plans store prices as cents to avoid float precision issues
    monthly_plan = Money.new(2999, "USD")  # $29.99
    annual_plan = Money.new(29990, "USD")  # $299.90 (annual pricing)

    assert_equal 2999, monthly_plan.cents
    assert_equal "USD", monthly_plan.currency.iso_code
    assert_equal "$29.99", monthly_plan.format
    assert_equal "$299.90", annual_plan.format
  end

  test "invoice calculations with multiple line items" do
    subscription_fee = Money.new(4999, "USD")  # $49.99
    setup_fee = Money.new(2500, "USD")         # $25.00

    # Calculate invoice total
    subtotal = subscription_fee + setup_fee
    tax_rate = 0.08                            # 8% tax
    tax_amount = subtotal * tax_rate
    total = subtotal + tax_amount

    assert_equal Money.new(7499, "USD"), subtotal    # $74.99
    assert_equal Money.new(600, "USD"), tax_amount   # $6.00 (rounded)
    assert_equal Money.new(8099, "USD"), total       # $80.99
  end

  test "monthly subscription proration calculations" do
    monthly_price = Money.new(3000, "USD")  # $30.00/month

    # Customer starts mid-month - 15 days remaining in 30-day month
    days_remaining = 15
    days_in_month = 30

    prorated_amount = monthly_price * days_remaining / days_in_month

    assert_equal Money.new(1500, "USD"), prorated_amount  # $15.00
    assert_equal "$15.00", prorated_amount.format
  end

  test "annual vs monthly pricing comparison" do
    monthly_price = Money.new(1999, "USD")  # $19.99/month

    # Calculate what 12 months would cost
    yearly_total = monthly_price * 12

    # Annual discount (typically 2 months free = ~17% off)
    annual_discount = yearly_total * 2 / 12
    annual_price = yearly_total - annual_discount

    assert_equal Money.new(23988, "USD"), yearly_total    # $239.88
    assert_equal Money.new(3998, "USD"), annual_discount  # $39.98
    assert_equal Money.new(19990, "USD"), annual_price    # $199.90
  end

  test "usage overage calculations" do
    # Plan includes 1000 widgets, customer used 1250
    included_widgets = 1000
    actual_usage = 1250
    overage_rate = Money.new(10, "USD")  # $0.10 per extra widget

    overage_quantity = [ actual_usage - included_widgets, 0 ].max
    overage_charge = overage_rate * overage_quantity

    assert_equal 250, overage_quantity
    assert_equal Money.new(2500, "USD"), overage_charge  # $25.00
  end

  test "why money-rails prevents float precision errors" do
    # This is why we use money-rails instead of floats
    price_per_item = Money.new(33, "USD")  # $0.33
    quantity = 3

    total = price_per_item * quantity

    # With money-rails: precise calculation
    assert_equal Money.new(99, "USD"), total
    assert_equal "$0.99", total.format

    # Demonstrate precision with a better example: multiple operations
    # This is why financial calculations need exact precision
    float_total = 0.1 + 0.1 + 0.1
    assert_not_equal 0.3, float_total  # Famous precision error: 0.30000000000000004
  end

  test "subscription upgrade mid-cycle" do
    current_plan = Money.new(1999, "USD")  # $19.99 current plan
    new_plan = Money.new(2999, "USD")      # $29.99 upgraded plan

    # Upgrade on day 15 of 30-day billing cycle
    days_remaining = 15
    days_in_cycle = 30

    # Credit unused portion of current plan
    unused_credit = current_plan * days_remaining / days_in_cycle

    # Charge prorated amount for new plan
    new_plan_charge = new_plan * days_remaining / days_in_cycle

    # Net amount to charge for upgrade
    upgrade_fee = new_plan_charge - unused_credit

    assert_equal Money.new(1000, "USD"), unused_credit   # $10.00 credit
    assert_equal Money.new(1500, "USD"), new_plan_charge # $15.00 for new plan
    assert_equal Money.new(500, "USD"), upgrade_fee      # $5.00 net upgrade
  end

  test "payment validation and invoice balancing" do
    invoice_amount = Money.new(4999, "USD")  # $49.99 invoice
    payment_received = Money.new(4999, "USD") # $49.99 payment

    # Check if payment covers invoice
    assert invoice_amount == payment_received

    remaining_balance = invoice_amount - payment_received
    assert remaining_balance.zero?
    assert_equal "$0.00", remaining_balance.format

    # Partial payment scenario
    partial_payment = Money.new(2500, "USD")  # $25.00
    remaining_after_partial = invoice_amount - partial_payment

    assert_equal Money.new(2499, "USD"), remaining_after_partial  # $24.99 remaining
  end
end
