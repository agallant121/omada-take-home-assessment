class Account < ApplicationRecord
  has_many :subscriptions, dependent: :destroy
  has_many :invoices, through: :subscriptions

  validates :business_name, presence: true
end
