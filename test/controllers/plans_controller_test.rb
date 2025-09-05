require "test_helper"

class PlansControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get plans_path
    assert_response :success

    assert assigns(:plans)
    assert assigns(:billing_frequencies)
    assert assigns(:selected_frequency)

    # Should order plans by base_price
    plans = assigns(:plans)
    assert_equal Plan.all.order(:base_price).to_a, plans.to_a

    # Should order billing frequencies by period
    billing_frequencies = assigns(:billing_frequencies)
    assert_equal BillingFrequency.all.order(:period).to_a, billing_frequencies.to_a

    # Should default to Monthly if no billing_frequency_id provided
    assert_equal "Monthly", assigns(:selected_frequency).name
  end

  test "should get index with billing frequency selection" do
    annual_bf = billing_frequencies(:annual)

    get plans_path(billing_frequency_id: annual_bf.id)
    assert_response :success

    assert_equal annual_bf, assigns(:selected_frequency)
  end

  test "should handle invalid billing frequency id gracefully" do
    get plans_path(billing_frequency_id: 999)
    assert_response :success

    # Should fall back to Monthly or first available
    selected_frequency = assigns(:selected_frequency)
    assert_not_nil selected_frequency
    assert selected_frequency.name.in?([ "Monthly" ]) || selected_frequency == BillingFrequency.first
  end

  test "should get show" do
    plan = plans(:starter)
    get plan_path(plan)
    assert_response :success

    assert assigns(:plan)
    assert assigns(:billing_frequencies)
    assert assigns(:selected_frequency)

    assert_equal plan, assigns(:plan)
    # Should default to Monthly
    assert_equal "Monthly", assigns(:selected_frequency).name
  end

  test "should get show with billing frequency selection" do
    plan = plans(:starter)
    annual_bf = billing_frequencies(:annual)

    get plan_path(plan, billing_frequency_id: annual_bf.id)
    assert_response :success

    assert_equal plan, assigns(:plan)
    assert_equal annual_bf, assigns(:selected_frequency)
  end

  test "should handle invalid plan id" do
    begin
      get plan_path(999)
      assert_response :not_found
    rescue ActiveRecord::RecordNotFound
      assert true
    end
  end

  test "should display plan information" do
    get plans_path
    assert_response :success

    # Check that the response contains plan information
    # This is a basic check that doesn't rely on specific HTML structure
    assert_match /plan/i, response.body.downcase
  end

  test "find_selected_frequency should work correctly" do
    controller = PlansController.new

    # Test with valid billing_frequency_id
    controller.params = { billing_frequency_id: billing_frequencies(:annual).id.to_s }
    result = controller.send(:find_selected_frequency)
    assert_equal billing_frequencies(:annual), result

    # Test without billing_frequency_id (should default to Monthly)
    controller.params = {}
    result = controller.send(:find_selected_frequency)
    assert_equal "Monthly", result.name

    # Test with invalid billing_frequency_id (should fall back)
    controller.params = { billing_frequency_id: "999" }
    result = controller.send(:find_selected_frequency)
    assert_not_nil result
  end
end
