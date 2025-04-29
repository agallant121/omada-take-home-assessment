class CreateInvoices < ActiveRecord::Migration[8.0]
  def change
    create_table :invoices do |t|
      t.references :subscription, null: false, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :status, null: false
      t.date :due_date, null: false
      t.date :paid_date

      t.timestamps
    end

    add_index :invoices, :status
  end
end
