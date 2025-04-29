class CreatePlans < ActiveRecord::Migration[8.0]
  def change
    create_table :plans do |t|
      t.string :name, null: false
      t.text :description
      t.text :features
      t.decimal :base_price, precision: 10, scale: 2, null: false

      t.timestamps
    end

    add_index :plans, :name, unique: true
  end
end
