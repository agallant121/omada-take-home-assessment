require "test_helper"

class SubscriptionTest < ActiveSupport::TestCase
  def setup
    @subscription = Subscription.new(
      account: accounts(:acme_corp),
      plan: plans(:starter),
      billing_frequency: billing_frequencies(:monthly),
      status: "active",
      start_date: Date.today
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
      start_date: Date.today
    )

    # Create an invoice specifically for this subscription
    invoice = subscription.invoices.create!(
      amount: 29.00,
      status: "paid",
      due_date: Date.today,
      paid_date: Date.today
    )

    total_invoices_before = Invoice.count
    subscription_invoices_before = subscription.invoices.count

    subscription.destroy

    # Should have deleted only this subscription's invoice(s)
    assert_equal total_invoices_before - subscription_invoices_before, Invoice.count
    assert_not Invoice.exists?(invoice.id)
  end
end
