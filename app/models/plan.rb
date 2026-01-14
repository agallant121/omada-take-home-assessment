class Plan < ApplicationRecord
  has_many :subscriptions, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :base_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :widget_limit, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
