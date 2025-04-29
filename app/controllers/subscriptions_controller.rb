class SubscriptionsController < ApplicationController
  def new
    Rails.logger.info "SubscriptionsController#new params: #{params.inspect}"
    @plan = Plan.find(params[:plan_id])
    @billing_frequency = BillingFrequency.find(params[:billing_frequency_id])
    @subscription = Subscription.new
    @account = Account.new
  end

  def create
    Rails.logger.info "SubscriptionsController#create params: #{params.inspect}"
    @account = find_or_create_account
    Rails.logger.info "Account: #{@account.inspect}, valid: #{@account.valid?}, errors: #{@account.errors.full_messages}"

    if @account.persisted?
      @subscription = @account.subscriptions.new(subscription_params)
      @subscription.status = "pending"
      @subscription.start_date = Date.today

      Rails.logger.info "Subscription: #{@subscription.inspect}, valid: #{@subscription.valid?}, errors: #{@subscription.errors.full_messages}"

      if @subscription.save
        Rails.logger.info "Subscription saved successfully"
        redirect_to new_checkout_path(subscription_id: @subscription.id)
      else
        Rails.logger.info "Failed to save subscription: #{@subscription.errors.full_messages}"
        @plan = Plan.find(subscription_params[:plan_id])
        @billing_frequency = BillingFrequency.find(subscription_params[:billing_frequency_id])
        render :new, status: :unprocessable_entity
      end
    else
      Rails.logger.info "Account not persisted: #{@account.errors.full_messages}"
      @plan = Plan.find(subscription_params[:plan_id])
      @billing_frequency = BillingFrequency.find(subscription_params[:billing_frequency_id])
      @subscription = Subscription.new(subscription_params)
      render :new, status: :unprocessable_entity
    end
  end

  private

  def subscription_params
    Rails.logger.info "Raw subscription params: #{params[:subscription].inspect}"
    params.require(:subscription).permit(:plan_id, :billing_frequency_id)
  end

  def account_params
    Rails.logger.info "Raw account params: #{params[:account].inspect}"
    params.require(:account).permit(:business_name, :business_address)
  end

  def find_or_create_account
    if params[:account_id].present?
      Rails.logger.info "Finding existing account with ID: #{params[:account_id]}"
      Account.find(params[:account_id])
    else
      Rails.logger.info "Creating new account with params: #{account_params}"
      Account.create(account_params)
    end
  end
end
