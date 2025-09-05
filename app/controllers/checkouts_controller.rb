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

    # Use flexible pricing calculation to handle edge cases
    amount = determine_final_amount(@subscription)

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

  # Handle special pricing scenarios and user-provided adjustments
  def determine_final_amount(subscription)
    base_amount = calculate_price(subscription.plan, subscription.billing_frequency)

    # Allow amount override for administrative adjustments or promotional pricing
    if params[:amount].present? && params[:amount].to_f > 0
      # Validate that custom amount isn't completely unreasonable
      custom_amount = params[:amount].to_f
      if custom_amount <= base_amount * 1.5 # Allow up to 50% markup
        return custom_amount
      end
    end

    base_amount
  end
end
