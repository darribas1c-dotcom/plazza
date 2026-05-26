class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items
  has_one  :order_return, dependent: :destroy
  has_many :order_vendor_statuses, dependent: :destroy

  enum :status, { pending: 0, paid: 1, failed: 2, shipped: 3, delivered: 4 }, default: :pending

  validates :total_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :address, presence: true
end