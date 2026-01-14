class Invoice < ApplicationRecord
  belongs_to :subscription

  enum :status, {
    pending: "pending",
    paid: "paid",
    overdue: "overdue",
    cancelled: "cancelled"
  }, prefix: :status

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: statuses.keys }
  validates :due_date, presence: true
  validate :paid_date_validation, if: -> { paid_date.present? }
  validates :billing_start_date, presence: true
  validates :billing_end_date, presence: true
  validates :description, presence: true

  def mark_as_paid!
    self.update!(status: "paid", paid_date: Time.current.to_date)
  end

  private

  def paid_date_validation
    if status != "paid"
      errors.add(:paid_date, "should not be set unless status is paid")
    end

    if paid_date > Time.current.to_date
      errors.add(:paid_date, "cannot be in the future")
    end
  end
end
