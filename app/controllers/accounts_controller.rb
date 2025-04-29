class AccountsController < ApplicationController
  def show
    @account = Account.find(params[:id])
    @subscriptions = @account.subscriptions.includes(:plan, :billing_frequency).order(created_at: :desc)
  end
end
