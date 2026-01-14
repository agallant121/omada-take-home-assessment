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

  def billing_window
    window = billing_frequency.name == "Annual" ? 1.year : 1.month
    window - 1.day
  end

  def billing_start_date
    last_end_date = invoices.order(billing_end_date: :desc).limit(1).pluck(:billing_end_date).first
    last_end_date ? last_end_date + 1.day : start_date
  end

  def current_window_end
    billing_start_date + billing_window
  end

  def widgets_used_this_window
    Usage::WidgetUsage.call(
      account: account,
      start_date: billing_start_date,
      end_date: current_window_end
    )
  end

  def purchased_widgets_remaining
    plan.widget_limit - widgets_used_this_window
  end

  def any_purchased_widgets_remaining?
    purchased_widgets_remaining > 0
  end

  def widget_usage_overage_in_current_window?
    purchased_widgets_remaining.negative?
  end

  def update_last_invoice_to_paid
    invoice_to_payoff = invoices.order(billing_end_date: :desc).first

    return unless invoice_to_payoff
    return if invoice_to_payoff.status_paid?

    invoice_to_payoff.mark_as_paid! 
  end

  def consume_widget
    Usage::ConsumeWidget.call(self)
  end

  private

  def end_date_after_start_date
    if end_date <= start_date
      errors.add(:end_date, "must be after the start date")
    end
  end
end
