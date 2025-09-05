require "test_helper"

class AccountTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    account = Account.new(business_name: "Test Business", business_address: "123 Test St")
    assert account.valid?
  end

  test "should require business_name" do
    account = accounts(:acme_corp)
    account.business_name = nil
    assert_not account.valid?
    assert_includes account.errors[:business_name], "can't be blank"
  end

  test "should allow blank business_address" do
    account = accounts(:acme_corp)
    account.business_address = nil
    assert account.valid?

    account.business_address = ""
    assert account.valid?
  end

  test "should have many subscriptions" do
    account = accounts(:acme_corp)
    assert_respond_to account, :subscriptions
    assert_kind_of ActiveRecord::Associations::CollectionProxy, account.subscriptions
  end

  test "should have many invoices through subscriptions" do
    account = accounts(:acme_corp)
    assert_respond_to account, :invoices
    assert_kind_of ActiveRecord::Associations::CollectionProxy, account.invoices
  end

  test "should destroy associated subscriptions when deleted" do
    # Create a new account to avoid fixture interference
    account = Account.create!(business_name: "Test Account", business_address: "123 Test St")
    plan = plans(:starter)
    billing_frequency = billing_frequencies(:monthly)

    subscription = account.subscriptions.create!(
      plan: plan,
      billing_frequency: billing_frequency,
      status: "active",
      start_date: Date.today
    )

    subscription_count_before = Subscription.count
    account.destroy

    # Should have deleted the subscription
    assert_equal subscription_count_before - 1, Subscription.count
    assert_not Subscription.exists?(subscription.id)
  end
end
