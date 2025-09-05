require "test_helper"

class PlansHelperTest < ActionView::TestCase
  test "should parse features from JSON string" do
    features_json = '["Feature 1", "Feature 2", "Feature 3"]'
    result = parse_features(features_json)

    assert_equal [ "Feature 1", "Feature 2", "Feature 3" ], result
  end

  test "should parse features from line-break separated string" do
    features_text = "Feature 1\nFeature 2\nFeature 3"
    result = parse_features(features_text)

    assert_equal [ "Feature 1", "Feature 2", "Feature 3" ], result
  end

  test "should handle blank features" do
    assert_equal [], parse_features(nil)
    assert_equal [], parse_features("")
    assert_equal [], parse_features("   ")
  end

  test "should handle features with empty lines" do
    features_text = "Feature 1\n\nFeature 2\n   \nFeature 3"
    result = parse_features(features_text)

    assert_equal [ "Feature 1", "Feature 2", "Feature 3" ], result
  end

  test "should calculate monthly price correctly" do
    plan = plans(:starter)
    billing_frequency = billing_frequencies(:monthly)

    result = calculate_price(plan, billing_frequency)

    assert_equal plan.base_price, result
  end

  test "should calculate annual price with 20% discount" do
    plan = plans(:starter)
    billing_frequency = billing_frequencies(:annual)

    expected_price = (plan.base_price * 12 * 0.8).round(2)
    result = calculate_price(plan, billing_frequency)

    assert_equal expected_price, result
  end

  test "should round annual price to 2 decimal places" do
    plan = Plan.new(base_price: 33.33)
    billing_frequency = BillingFrequency.new(name: "Annual", period: 12)

    # 33.33 * 12 * 0.8 = 319.968 -> should round to 319.97
    result = calculate_price(plan, billing_frequency)

    assert_equal 319.97, result
  end

  test "should format price without decimals for whole numbers" do
    result = formatted_price(29.0)
    assert_equal "$29", result
  end

  test "should format price with decimals for fractional amounts" do
    result = formatted_price(29.99)
    assert_equal "$29.99", result
  end

  test "should display frequency correctly" do
    monthly_bf = BillingFrequency.new(name: "Monthly")
    annual_bf = BillingFrequency.new(name: "Annual")

    assert_equal "/month", display_frequency(monthly_bf)
    assert_equal "/year", display_frequency(annual_bf)
  end

  test "should handle other billing frequencies" do
    quarterly_bf = BillingFrequency.new(name: "Quarterly")
    result = display_frequency(quarterly_bf)

    assert_equal "/month", result # Falls back to monthly display
  end
end
