class CheckoutsController < ApplicationController
  def new
    @subscription = Subscription.find(params[:subscription_id])
    @account = @subscription.account
    @plan = @subscription.plan
    @billing_frequency = @subscription.billing_frequency

    # Calculate amount for the invoice
    @amount = calculate_price(@plan, @billing_frequency)
  end

  def create
    @subscription = Subscription.find(params[:subscription_id])

    # Create an invoice for this subscription
    amount = calculate_price(@subscription.plan, @subscription.billing_frequency)

    @invoice = @subscription.invoices.create(
      amount: amount,
      status: "paid",
      due_date: Date.today,
      paid_date: Date.today
    )

    # Update subscription status to active
    @subscription.update(status: "active")

    redirect_to success_checkout_path(@subscription)
  end

  def success
    @subscription = Subscription.find(params[:id])
    @account = @subscription.account
    @invoice = @subscription.invoices.order(created_at: :desc).first
  end

  private

  def calculate_price(plan, billing_frequency)
    if billing_frequency.name == "Annual"
      # Apply 20% discount for annual billing
      annual_price = plan.base_price * 12 * 0.8
      annual_price.round(2)
    else
      # Monthly price as is
      plan.base_price
    end
  end
end
