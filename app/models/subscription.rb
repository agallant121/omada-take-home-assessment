class Subscription < ApplicationRecord
  belongs_to :plan
  belongs_to :billing_frequency
  belongs_to :account
  has_many :invoices, dependent: :destroy

  enum :status, {
    pending: "pending",
    active: "active",
    cancelled: "cancelled",
    expired: "expired"
  }

  validates :status, presence: true, inclusion: { in: statuses.keys }
  validates :start_date, presence: true
  validate :end_date_after_start_date, if: -> { end_date.present? }

  private

  def end_date_after_start_date
    if end_date <= start_date
      errors.add(:end_date, "must be after the start date")
    end
  end
end
