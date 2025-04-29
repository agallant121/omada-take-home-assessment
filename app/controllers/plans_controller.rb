class PlansController < ApplicationController
  def index
    @plans = Plan.all.order(:base_price)
    @billing_frequencies = BillingFrequency.all.order(:period)
    @selected_frequency = find_selected_frequency
  end

  def show
    @plan = Plan.find(params[:id])
    @billing_frequencies = BillingFrequency.all.order(:period)
    @selected_frequency = find_selected_frequency
  end

  private

  def find_selected_frequency
    if params[:billing_frequency_id].present?
      BillingFrequency.find_by(id: params[:billing_frequency_id])
    else
      BillingFrequency.find_by(name: "Monthly")
    end || BillingFrequency.first
  end
end
