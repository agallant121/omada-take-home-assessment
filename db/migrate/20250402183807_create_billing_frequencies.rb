class CreateBillingFrequencies < ActiveRecord::Migration[8.0]
  def change
    create_table :billing_frequencies do |t|
      t.string :name, null: false
      t.integer :period, null: false

      t.timestamps
    end

    add_index :billing_frequencies, :name, unique: true
  end
end
