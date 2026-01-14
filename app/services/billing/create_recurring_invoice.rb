module Billing
  class CreateRecurringInvoice
    def self.call(subscription, amount:)
      start_date = subscription.billing_start_date
      end_date = start_date + subscription.billing_window

      subscription.invoices.create!(
        amount: amount,
        status: "pending",
        due_date: end_date,
        billing_start_date: start_date,
        billing_end_date: end_date,
        description: "Recurring invoice for #{subscription.plan.name} plan"
      )
    end
  end
end