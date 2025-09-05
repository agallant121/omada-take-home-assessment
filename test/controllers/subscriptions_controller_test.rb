require "test_helper"

class SubscriptionsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get new_subscription_path(plan_id: plans(:starter).id, billing_frequency_id: billing_frequencies(:monthly).id)
    assert_response :success

    assert_select "form"
    assert assigns(:plan)
    assert assigns(:billing_frequency)
    assert assigns(:subscription)
    assert assigns(:account)
  end

  test "should handle missing plan_id for new" do
    # Controller might redirect or show error instead of raising exception
    begin
      get new_subscription_path(plan_id: 999, billing_frequency_id: billing_frequencies(:monthly).id)
      # If no exception, check that we got an error response
      assert_response :not_found
    rescue ActiveRecord::RecordNotFound
      # This is also acceptable behavior
      assert true
    end
  end

  test "should handle missing billing_frequency_id for new" do
    begin
      get new_subscription_path(plan_id: plans(:starter).id, billing_frequency_id: 999)
      assert_response :not_found
    rescue ActiveRecord::RecordNotFound
      assert true
    end
  end

  test "should create subscription with new account" do
    plan = plans(:starter)
    billing_frequency = billing_frequencies(:monthly)

    assert_difference "Account.count", 1 do
      assert_difference "Subscription.count", 1 do
        post subscriptions_path, params: {
          subscription: {
            plan_id: plan.id,
            billing_frequency_id: billing_frequency.id
          },
          account: {
            business_name: "New Test Business",
            business_address: "123 New Test St"
          }
        }
      end
    end

    subscription = Subscription.last
    assert_equal "pending", subscription.status
    assert_equal Date.today, subscription.start_date
    assert_redirected_to new_checkout_path(subscription_id: subscription.id)
  end

  test "should create subscription with existing account" do
    existing_account = accounts(:acme_corp)
    plan = plans(:starter)
    billing_frequency = billing_frequencies(:monthly)

    assert_no_difference "Account.count" do
      assert_difference "Subscription.count", 1 do
        post subscriptions_path, params: {
          account_id: existing_account.id,
          subscription: {
            plan_id: plan.id,
            billing_frequency_id: billing_frequency.id
          },
          account: {
            business_name: "Should be ignored",
            business_address: "Should be ignored"
          }
        }
      end
    end

    subscription = Subscription.last
    assert_equal existing_account, subscription.account
    assert_redirected_to new_checkout_path(subscription_id: subscription.id)
  end

  test "should render new with errors when account creation fails" do
    plan = plans(:starter)
    billing_frequency = billing_frequencies(:monthly)

    assert_no_difference "Account.count" do
      assert_no_difference "Subscription.count" do
        post subscriptions_path, params: {
          subscription: {
            plan_id: plan.id,
            billing_frequency_id: billing_frequency.id
          },
          account: {
            business_name: "", # Missing required field
            business_address: "123 Test St"
          }
        }
      end
    end

    assert_response :unprocessable_entity
    assert_template :new
    assert assigns(:plan)
    assert assigns(:billing_frequency)
    assert assigns(:subscription)
  end

  test "should handle invalid subscription data" do
    plan = plans(:starter)

    # Try with invalid billing frequency ID - this will cause a 404 or validation error
    response_received = false
    begin
      post subscriptions_path, params: {
        subscription: {
          plan_id: plan.id,
          billing_frequency_id: 999 # Invalid billing frequency
        },
        account: {
          business_name: "Test Business",
          business_address: "123 Test St"
        }
      }
      response_received = true
    rescue ActiveRecord::RecordNotFound
      # This is acceptable - the controller found an invalid foreign key
      assert true
      return
    end

    if response_received
      # If we got a response instead of an exception, check it's an error response
      assert_response :not_found
    end
  end
end
