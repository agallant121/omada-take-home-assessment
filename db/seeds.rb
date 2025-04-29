# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create standard billing frequencies
BillingFrequency.find_or_create_by!(name: "Monthly", period: 1)
BillingFrequency.find_or_create_by!(name: "Annual", period: 12)

# Create plans
starter_features = [
  "Up to 3 users",
  "Basic reporting",
  "5GB storage",
  "Email support"
].to_json

professional_features = [
  "Up to 10 users",
  "Advanced reporting",
  "25GB storage",
  "Priority email support",
  "API access"
].to_json

enterprise_features = [
  "Unlimited users",
  "Custom reporting",
  "100GB storage",
  "24/7 phone support",
  "API access",
  "Dedicated account manager",
  "Single sign-on"
].to_json

Plan.find_or_create_by!(name: "Starter") do |plan|
  plan.description = "Perfect for small teams or individuals just getting started"
  plan.features = starter_features
  plan.base_price = 29
end

Plan.find_or_create_by!(name: "Professional") do |plan|
  plan.description = "For growing teams that need more power and flexibility"
  plan.features = professional_features
  plan.base_price = 99
end

Plan.find_or_create_by!(name: "Enterprise") do |plan|
  plan.description = "For large organizations with advanced needs"
  plan.features = enterprise_features
  plan.base_price = 299
end
