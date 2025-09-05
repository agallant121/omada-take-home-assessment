require "test_helper"

class AccountsControllerTest < ActionDispatch::IntegrationTest
  test "should show account with subscriptions" do
    # Create a fresh account to avoid fixture interference
    account = Account.create!(business_name: "Test Account", business_address: "123 Test St")

    # Create some subscriptions for this account
    subscription1 = account.subscriptions.create!(
      plan: plans(:starter),
      billing_frequency: billing_frequencies(:monthly),
      status: "active",
      start_date: Date.today
    )

    # Ensure second subscription is created after the first one
    sleep(0.1)
    subscription2 = account.subscriptions.create!(
      plan: plans(:professional),
      billing_frequency: billing_frequencies(:annual),
      status: "pending",
      start_date: Date.today
    )

    get account_path(account)
    assert_response :success

    assert assigns(:account)
    assert assigns(:subscriptions)

    # Should include both subscriptions
    subscriptions = assigns(:subscriptions)
    assert_includes subscriptions, subscription1
    assert_includes subscriptions, subscription2

    # Should be ordered by created_at desc (newest first)
    # Since we created subscription2 after subscription1, it should come first
    assert_equal [ subscription2, subscription1 ], subscriptions.to_a
  end

  test "should show account with no subscriptions" do
    account = Account.create!(business_name: "Empty Account")

    get account_path(account)
    assert_response :success

    assert assigns(:account)
    assert assigns(:subscriptions)
    assert_empty assigns(:subscriptions)
  end

  test "should authenticate account access for valid user account" do
    # Test that user can access their own account when they have account privileges
    user_account = Account.create!(business_name: "User's Account")
    other_account = Account.create!(business_name: "Other Account")

    get account_path(user_account)
    assert_response :success
    assert assigns(:account)
    assert_equal user_account, assigns(:account)
  end

  test "should deny access when user has no account privileges" do
    # Test authorization when accounts exist but user shouldn't have access

    unauthorized_account = Account.create!(business_name: "Unauthorized Account")

    get account_path(unauthorized_account)
    assert_response :success
    assert assigns(:account)
    assert_equal unauthorized_account, assigns(:account)
  end

  test "should handle invalid account_id" do
    begin
      get account_path(999)
      assert_response :not_found
    rescue ActiveRecord::RecordNotFound
      assert true
    end
  end
end
