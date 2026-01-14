require "test_helper"

class InvoiceTest < ActiveSupport::TestCase
  def setup
    @invoice = Invoice.new(
      subscription: subscriptions(:acme_subscription),
      amount: 29.00,
      status: "pending",
      due_date: Date.today + 1.month,
      billing_start_date: Date.today,
      billing_end_date: Date.today + 1.month,
      description: "Monthly subscription invoice"
    )
  end

  test "should be valid with valid attributes" do
    assert @invoice.valid?
  end

  test "should belong to subscription" do
    assert_respond_to @invoice, :subscription
    invoice = invoices(:acme_invoice_january)
    assert_kind_of Subscription, invoice.subscription
  end

  test "should require amount" do
    @invoice.amount = nil
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:amount], "can't be blank"
  end

  test "should require billing_start_date" do
    @invoice.billing_start_date = nil
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:billing_start_date], "can't be blank"
  end

  test "should require billing_end_date" do
    @invoice.billing_end_date = nil
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:billing_end_date], "can't be blank"
  end

  test "should require description" do
    @invoice.description = nil
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:description], "can't be blank"
  end

  test "should require positive amount" do
    @invoice.amount = 0
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:amount], "must be greater than 0"

    @invoice.amount = -5.00
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:amount], "must be greater than 0"
  end

  test "should allow positive amounts" do
    @invoice.amount = 0.01
    assert @invoice.valid?

    @invoice.amount = 999.99
    assert @invoice.valid?
  end

  test "should require status" do
    @invoice.status = nil
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:status], "can't be blank"
  end

  test "should only allow valid status values" do
    valid_statuses = %w[pending paid overdue cancelled]

    valid_statuses.each do |status|
      @invoice.status = status
      assert @invoice.valid?, "#{status} should be valid"
    end

    # Rails 7+ raises ArgumentError for invalid enum values
    assert_raises(ArgumentError) do
      @invoice.status = "invalid_status"
    end
  end

  test "should require due_date" do
    @invoice.due_date = nil
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:due_date], "can't be blank"
  end

  test "should validate paid_date when present" do
    # Should not set paid_date unless status is paid
    @invoice.status = "pending"
    @invoice.paid_date = Date.today
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:paid_date], "should not be set unless status is paid"
  end

  test "should allow paid_date when status is paid" do
    @invoice.status = "paid"
    @invoice.paid_date = Date.today
    assert @invoice.valid?
  end

  test "should not allow future paid_date" do
    @invoice.status = "paid"
    @invoice.paid_date = Date.today + 1.day
    assert_not @invoice.valid?
    assert_includes @invoice.errors[:paid_date], "cannot be in the future"
  end

  test "should allow paid_date in the past or today" do
    @invoice.status = "paid"

    @invoice.paid_date = Date.today
    assert @invoice.valid?

    @invoice.paid_date = Date.today - 1.day
    assert @invoice.valid?
  end

  test "should allow nil paid_date for non-paid statuses" do
    %w[pending overdue cancelled].each do |status|
      @invoice.status = status
      @invoice.paid_date = nil
      assert @invoice.valid?, "#{status} status should allow nil paid_date"
    end
  end
end
