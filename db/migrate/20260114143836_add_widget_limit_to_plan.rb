class AddWidgetLimitToPlan < ActiveRecord::Migration[8.0]
  def change
    add_column :plans, :widget_limit, :integer, null: false, default: 0
  end
end
