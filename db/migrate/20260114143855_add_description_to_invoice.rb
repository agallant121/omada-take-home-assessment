class AddDescriptionToInvoice < ActiveRecord::Migration[8.0]
  def change
    add_column :invoices, :description, :string
  end
end
