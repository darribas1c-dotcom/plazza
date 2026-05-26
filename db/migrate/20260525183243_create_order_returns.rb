class CreateOrderReturns < ActiveRecord::Migration[8.1]
  def change
    create_table :order_returns do |t|
      t.references :order, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :reason,      null: false, default: 0
      t.text    :description
      t.integer :status,      null: false, default: 0

      t.timestamps
    end
  end
end
