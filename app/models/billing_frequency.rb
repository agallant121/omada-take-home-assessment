class BillingFrequency < ApplicationRecord
  has_many :subscriptions, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :period, presence: true, numericality: { only_integer: true, greater_than: 0 }
end
