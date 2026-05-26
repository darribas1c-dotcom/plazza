class OrderVendorStatus < ApplicationRecord
  belongs_to :order
  belongs_to :vendor, class_name: 'User', foreign_key: :vendor_id

  enum :status, { paid: 0, shipped: 1, delivered: 2 }
end
