class CreateOrderVendorStatuses < ActiveRecord::Migration[8.1]
  def change
    create_table :order_vendor_statuses do |t|
      t.references :order,  null: false, foreign_key: true
      t.bigint     :vendor_id, null: false
      t.integer    :status, null: false, default: 0

      t.timestamps
    end

    add_index :order_vendor_statuses, [:order_id, :vendor_id], unique: true
    add_foreign_key :order_vendor_statuses, :users, column: :vendor_id
  end
end
