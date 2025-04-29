class AddForeignKeyToSubscriptions < ActiveRecord::Migration[8.0]
  def change
    # Change the account_id column from integer to reference
    remove_index :subscriptions, :account_id
    rename_column :subscriptions, :account_id, :account_id_old
    add_reference :subscriptions, :account, null: false, foreign_key: true

    # Copy data from old column to new (no-op for now since we haven't inserted data)
    execute "UPDATE subscriptions SET account_id = account_id_old"

    # Remove the old column
    remove_column :subscriptions, :account_id_old
  end
end
