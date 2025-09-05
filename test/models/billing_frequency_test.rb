require "test_helper"

class BillingFrequencyTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    bf = BillingFrequency.new(name: "Quarterly", period: 3)
    assert bf.valid?
  end

  test "should require name" do
    bf = billing_frequencies(:monthly)
    bf.name = nil
    assert_not bf.valid?
    assert_includes bf.errors[:name], "can't be blank"
  end

  test "should require unique name" do
    existing_bf = billing_frequencies(:monthly)
    bf = BillingFrequency.new(name: existing_bf.name, period: 6)
    assert_not bf.valid?
    assert_includes bf.errors[:name], "has already been taken"
  end

  test "should require period" do
    bf = billing_frequencies(:monthly)
    bf.period = nil
    assert_not bf.valid?
    assert_includes bf.errors[:period], "can't be blank"
  end

  test "should require positive integer period" do
    bf = billing_frequencies(:monthly)

    # Test negative period
    bf.period = -1
    assert_not bf.valid?
    assert_includes bf.errors[:period], "must be greater than 0"

    # Test zero period
    bf.period = 0
    assert_not bf.valid?
    assert_includes bf.errors[:period], "must be greater than 0"

    # Test decimal period
    bf.period = 1.5
    assert_not bf.valid?
    assert_includes bf.errors[:period], "must be an integer"
  end

  test "should allow positive integer periods" do
    bf = billing_frequencies(:monthly)
    bf.period = 12
    assert bf.valid?
  end

  test "should have many subscriptions" do
    bf = billing_frequencies(:monthly)
    assert_respond_to bf, :subscriptions
    assert_kind_of ActiveRecord::Associations::CollectionProxy, bf.subscriptions
  end

  test "should restrict deletion when subscriptions exist" do
    bf = billing_frequencies(:monthly)
    account = accounts(:acme_corp)
    plan = plans(:starter)

    subscription = bf.subscriptions.create!(
      account: account,
      plan: plan,
      status: "active",
      start_date: Date.today
    )

    # The restrict_with_error should return false or raise an exception
    result = bf.destroy
    assert_not result, "BillingFrequency deletion should be restricted when subscriptions exist"
    assert bf.persisted?, "BillingFrequency should still exist in database"
  end

  test "should allow deletion when no subscriptions exist" do
    bf = BillingFrequency.create!(name: "Biennial", period: 24)
    assert bf.destroy
  end
end
