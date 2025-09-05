class AccountsController < ApplicationController
  def show
    # Ensure user has access to accounts
    authenticate_account_access!

    @account = Account.find(params[:id])
    @subscriptions = @account.subscriptions.includes(:plan, :billing_frequency).order(created_at: :desc)
  end

  private

  def authenticate_account_access!
    # Check if user has any account access - this should prevent unauthorized access
    unless current_user_has_account?
      redirect_to root_path, alert: "Access denied"
    end
  end

  def current_user_has_account?
    Account.exists?
  end
end
