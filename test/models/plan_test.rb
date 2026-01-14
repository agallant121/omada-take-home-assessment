require "test_helper"

class PlanTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    plan = Plan.new(name: "Test Plan", description: "Test description",
                    features: '["Feature 1", "Feature 2"]', base_price: 29.99)
    assert plan.valid?
  end

  test "should require name" do
    plan = plans(:starter)
    plan.name = nil
    assert_not plan.valid?
    assert_includes plan.errors[:name], "can't be blank"
  end

  test "should require widget_limit" do
    plan = plans(:starter)
    plan.widget_limit = nil
    assert_not plan.valid?
    assert_includes plan.errors[:widget_limit], "can't be blank"
  end

  test "should require unique name" do
    existing_plan = plans(:starter)
    plan = Plan.new(name: existing_plan.name, description: "Test", base_price: 50)
    assert_not plan.valid?
    assert_includes plan.errors[:name], "has already been taken"
  end

  test "should require base_price" do
    plan = plans(:starter)
    plan.base_price = nil
    assert_not plan.valid?
    assert_includes plan.errors[:base_price], "can't be blank"
  end

  test "should require non-negative base_price" do
    plan = plans(:starter)
    plan.base_price = -1
    assert_not plan.valid?
    assert_includes plan.errors[:base_price], "must be greater than or equal to 0"
  end

  test "should allow zero base_price for free plans" do
    plan = plans(:starter)
    plan.base_price = 0
    assert plan.valid?
  end

  test "should have many subscriptions" do
    plan = plans(:starter)
    assert_respond_to plan, :subscriptions
    assert_kind_of ActiveRecord::Associations::CollectionProxy, plan.subscriptions
  end

  test "should restrict deletion when subscriptions exist" do
    plan = plans(:starter)
    account = accounts(:acme_corp)
    billing_frequency = billing_frequencies(:monthly)

    subscription = plan.subscriptions.create!(
      account: account,
      billing_frequency: billing_frequency,
      status: "active",
      start_date: Date.today
    )

    # The restrict_with_error should raise an exception or return false
    result = plan.destroy
    assert_not result, "Plan deletion should be restricted when subscriptions exist"
    assert plan.persisted?, "Plan should still exist in database"
  end

  test "should allow deletion when no subscriptions exist" do
    plan = Plan.create!(name: "Deletable Plan", base_price: 99)
    assert plan.destroy
  end
end
