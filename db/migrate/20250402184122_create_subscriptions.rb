class CreateSubscriptions < ActiveRecord::Migration[8.0]
  def change
    create_table :subscriptions do |t|
      t.integer :account_id, null: false
      t.references :plan, null: false, foreign_key: true
      t.references :billing_frequency, null: false, foreign_key: true
      t.string :status, null: false
      t.date :start_date, null: false
      t.date :end_date

      t.timestamps
    end

    add_index :subscriptions, :account_id
    add_index :subscriptions, :status
  end
end
