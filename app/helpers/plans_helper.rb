module PlansHelper
  # Parse features from either JSON or line-break separated string
  def parse_features(features_data)
    return [] if features_data.blank?

    begin
      # Try to parse as JSON first
      JSON.parse(features_data)
    rescue JSON::ParserError
      # Fall back to splitting by line breaks
      features_data.split("\n").map(&:strip).reject(&:empty?)
    end
  end

  def calculate_price(plan, billing_frequency)
    base_price = plan.base_price

    if billing_frequency.name == "Annual"
      # Apply 20% discount for annual billing
      annual_price = base_price * 12 * 0.8
      annual_price.round(2)
    else
      # Monthly price as is
      base_price
    end
  end

  def formatted_price(price)
    number_to_currency(price, precision: price.round == price ? 0 : 2)
  end

  def display_frequency(billing_frequency)
    billing_frequency.name == "Annual" ? "/year" : "/month"
  end
end
