class AddBillingStartAndEndDatesToInvoices < ActiveRecord::Migration[8.0]
  def change
    add_column :invoices, :billing_start_date, :date
    add_column :invoices, :billing_end_date, :date
  end
end
