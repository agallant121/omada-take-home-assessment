require "test_helper"

class CheckoutsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @account = accounts(:acme_corp)
    @monthly_subscription = @account.subscriptions.create!(
      plan: plans(:starter),
      billing_frequency: billing_frequencies(:monthly),
      status: "pending",
      start_date: Date.today
    )
    @annual_subscription = @account.subscriptions.create!(
      plan: plans(:professional),
      billing_frequency: billing_frequencies(:annual),
      status: "pending",
      start_date: Date.today
    )
  end

  test "should get new for monthly subscription" do
    get new_checkout_path(subscription_id: @monthly_subscription.id)
    assert_response :success

    assert assigns(:subscription)
    assert assigns(:account)
    assert assigns(:plan)
    assert assigns(:billing_frequency)
    assert assigns(:amount)

    # Should show monthly price (no discount)
    expected_amount = @monthly_subscription.plan.base_price
    assert_equal expected_amount, assigns(:amount)
  end

  test "should get new for annual subscription" do
    get new_checkout_path(subscription_id: @annual_subscription.id)
    assert_response :success

    # Should show annual discounted price (20% off)
    plan = @annual_subscription.plan
    expected_amount = (plan.base_price * 12 * 0.8).round(2)
    assert_equal expected_amount, assigns(:amount)
  end

  test "should handle invalid subscription_id for new" do
    begin
      get new_checkout_path(subscription_id: 999)
      assert_response :not_found
    rescue ActiveRecord::RecordNotFound
      assert true
    end
  end

  test "should create checkout for monthly subscription" do
    assert_difference "@monthly_subscription.invoices.count", 1 do
      post checkouts_path(subscription_id: @monthly_subscription.id)
    end

    @monthly_subscription.reload
    assert_equal "active", @monthly_subscription.status

    invoice = @monthly_subscription.invoices.last
    assert_equal @monthly_subscription.plan.base_price, invoice.amount
    assert_equal "paid", invoice.status
    assert_equal Date.today, invoice.due_date
    assert_equal Date.today, invoice.paid_date

    assert_redirected_to success_checkout_path(@monthly_subscription)
  end

  test "should create checkout for annual subscription with discount" do
    assert_difference "@annual_subscription.invoices.count", 1 do
      post checkouts_path(subscription_id: @annual_subscription.id)
    end

    @annual_subscription.reload
    assert_equal "active", @annual_subscription.status

    invoice = @annual_subscription.invoices.last
    expected_amount = (@annual_subscription.plan.base_price * 12 * 0.8).round(2)
    assert_equal expected_amount, invoice.amount
    assert_equal "paid", invoice.status

    assert_redirected_to success_checkout_path(@annual_subscription)
  end

  test "should get success page" do
    # First create an invoice
    post checkouts_path(subscription_id: @monthly_subscription.id)

    get success_checkout_path(@monthly_subscription.id)
    assert_response :success

    assert assigns(:subscription)
    assert assigns(:account)
    assert assigns(:invoice)

    # Should show the most recent invoice
    assert_equal @monthly_subscription.invoices.order(created_at: :desc).first, assigns(:invoice)
  end

  test "should handle invalid subscription_id for create" do
    begin
      post checkouts_path(subscription_id: 999)
      assert_response :not_found
    rescue ActiveRecord::RecordNotFound
      assert true
    end
  end

  test "should handle invalid subscription_id for success" do
    begin
      get success_checkout_path(999)
      assert_response :not_found
    rescue ActiveRecord::RecordNotFound
      assert true
    end
  end

  test "calculate_price should apply monthly pricing correctly" do
    controller = CheckoutsController.new
    plan = plans(:starter)
    billing_frequency = billing_frequencies(:monthly)

    result = controller.send(:calculate_price, plan, billing_frequency)

    assert_equal plan.base_price, result
  end

  test "calculate_price should apply annual discount correctly" do
    controller = CheckoutsController.new
    plan = plans(:professional)
    billing_frequency = billing_frequencies(:annual)

    result = controller.send(:calculate_price, plan, billing_frequency)
    expected = (plan.base_price * 12 * 0.8).round(2)

    assert_equal expected, result
  end
end
