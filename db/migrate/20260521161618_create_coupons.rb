class CreateCoupons < ActiveRecord::Migration[8.1]
  def change
    create_table :coupons do |t|
      t.string :code
      t.integer :discount_type
      t.decimal :discount_value
      t.boolean :active
      t.datetime :expires_at

      t.timestamps
    end
  end
end
