class Coupon < ApplicationRecord
  enum :discount_type, { percentage: 0, fixed: 1 }, default: :percentage

  validates :code, presence: true, uniqueness: true
  validates :discount_value, presence: true, numericality: { greater_than: 0 }
  validates :discount_type, presence: true

  def active?
    active && (expires_at.nil? || expires_at > Time.current)
  end

  def apply_discount(price)
    return price unless active?

    if percentage?
      price - (price * discount_value / 100)
    else
      [price - discount_value, 0].max
    end
  end
end