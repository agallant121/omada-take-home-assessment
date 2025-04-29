class CreateAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :accounts do |t|
      t.string :business_name, null: false
      t.text :business_address

      t.timestamps
    end
  end
end
