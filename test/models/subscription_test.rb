require "test_helper"
require "minitest/mock"

class SubscriptionTest < ActiveSupport::TestCase
  def setup
    @subscription = Subscription.new(
      account: accounts(:acme_corp),
      plan: plans(:starter),
      billing_frequency: billing_frequencies(:monthly),
      status: "active",
      start_date: Date.today,
    )
  end

  test "should be valid with valid attributes" do
    assert @subscription.valid?
  end

  test "should belong to account" do
    assert_respond_to @subscription, :account
    subscription = subscriptions(:acme_subscription)
    assert_kind_of Account, subscription.account
  end

  test "should belong to plan" do
    assert_respond_to @subscription, :plan
    subscription = subscriptions(:acme_subscription)
    assert_kind_of Plan, subscription.plan
  end

  test "should belong to billing_frequency" do
    assert_respond_to @subscription, :billing_frequency
    subscription = subscriptions(:acme_subscription)
    assert_kind_of BillingFrequency, subscription.billing_frequency
  end

  test "should have many invoices" do
    subscription = subscriptions(:acme_subscription)
    assert_respond_to subscription, :invoices
    assert_kind_of ActiveRecord::Associations::CollectionProxy, subscription.invoices
  end

  test "should require status" do
    @subscription.status = nil
    assert_not @subscription.valid?
    assert_includes @subscription.errors[:status], "can't be blank"
  end

  test "should only allow valid status values" do
    valid_statuses = %w[pending active cancelled expired]

    valid_statuses.each do |status|
      @subscription.status = status
      assert @subscription.valid?, "#{status} should be valid"
    end

    # Rails 7+ raises ArgumentError for invalid enum values
    assert_raises(ArgumentError) do
      @subscription.status = "invalid_status"
    end
  end

  test "should require start_date" do
    @subscription.start_date = nil
    assert_not @subscription.valid?
    assert_includes @subscription.errors[:start_date], "can't be blank"
  end

  test "should validate end_date is after start_date when present" do
    @subscription.start_date = Date.today
    @subscription.end_date = Date.today - 1.day

    assert_not @subscription.valid?
    assert_includes @subscription.errors[:end_date], "must be after the start date"
  end

  test "should allow end_date to be nil" do
    @subscription.end_date = nil
    assert @subscription.valid?
  end

  test "should allow end_date to be after start_date" do
    @subscription.start_date = Date.today
    @subscription.end_date = Date.today + 1.month
    assert @subscription.valid?
  end

  test "should not allow end_date equal to start_date" do
    @subscription.start_date = Date.today
    @subscription.end_date = Date.today

    assert_not @subscription.valid?
    assert_includes @subscription.errors[:end_date], "must be after the start date"
  end

  test "should destroy associated invoices when deleted" do
    # Create a fresh subscription to avoid fixture interference
    account = Account.create!(business_name: "Test Account")
    subscription = account.subscriptions.create!(
      plan: plans(:starter),
      billing_frequency: billing_frequencies(:monthly),
      status: "active",
      start_date: Date.today,
    )

    # Create an invoice specifically for this subscription
    invoice = subscription.invoices.create!(
      amount: 29.00,
      status: "paid",
      due_date: Date.today,
      paid_date: Date.today,
      billing_start_date: Date.today,
      billing_end_date: Date.today + 1.month,
      description: "Monthly subscription invoice"
    )

    total_invoices_before = Invoice.count
    subscription_invoices_before = subscription.invoices.count

    subscription.destroy

    # Should have deleted only this subscription's invoice(s)
    assert_equal total_invoices_before - subscription_invoices_before, Invoice.count
    assert_not Invoice.exists?(invoice.id)
  end

  test "billing_window returns correct billing window" do
    assert_equal 1.month - 1.day, @subscription.billing_window

    subscription_annual = subscriptions(:tech_solutions_subscription)
    assert_equal 1.year - 1.day, subscription_annual.billing_window
  end

  test "billing_start_date returns correct date" do
    subscription = subscriptions(:acme_subscription)
    last_invoice = subscription.invoices.order(billing_end_date: :desc).first
    expected_date = last_invoice.billing_end_date + 1.day
    
    assert_equal expected_date, subscription.billing_start_date

    new_subscription = Subscription.create!(
      account: accounts(:acme_corp),
      plan: plans(:starter),
      billing_frequency: billing_frequencies(:monthly),
      status: "active",
      start_date: Date.today,
    )

    assert_equal new_subscription.start_date, new_subscription.billing_start_date
  end

  test "any_purchased_widgets_remaining? returns correct boolean" do
    subscription = subscriptions(:acme_subscription)
    plan_widget_limit = subscription.plan.widget_limit

    # Simulate usage less than limit
    Usage::WidgetUsage.stub :call, ->(**) { plan_widget_limit - 1 } do
      assert subscription.any_purchased_widgets_remaining?
    end

    # Simulate usage equal to limit
    Usage::WidgetUsage.stub :call, ->(**) { plan_widget_limit } do
      assert_not subscription.any_purchased_widgets_remaining?
    end

    # Simulate usage greater than limit and that overage is present
    Usage::WidgetUsage.stub :call, ->(**) { plan_widget_limit + 5 } do
      assert_not subscription.any_purchased_widgets_remaining?
      assert subscription.widget_usage_overage_in_current_window?
    end
  end

  test " update_last_invoice_to_paid marks last invoice as paid" do
    subscription = subscriptions(:acme_subscription)
    last_invoice = subscription.invoices.order(billing_end_date: :desc).first

    # Ensure last invoice is pending with no paid date
    last_invoice.update!(status: "pending", paid_date: nil)

    subscription.update_last_invoice_to_paid

    last_invoice.reload

    assert last_invoice.status_paid?
    assert_not_nil last_invoice.paid_date
  end

  test "consume_widget calls Usage::ConsumeWidget service" do
    subscription = subscriptions(:acme_subscription)
    subscription.plan.update!(widget_limit: 0)

    Usage::WidgetUsage.stub :call, 0 do
      assert_raises(Usage::ConsumeWidget::LimitExceeded) do
        subscription.consume_widget
      end
    end

    subscription.plan.update!(widget_limit: 10)

    Usage::WidgetUsage.stub :call, 1 do
      assert_equal true, subscription.consume_widget
    end
  end
end
