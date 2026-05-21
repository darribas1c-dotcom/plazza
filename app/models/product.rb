class Product < ApplicationRecord
  belongs_to :category
  belongs_to :user

  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock, presence: true, numericality: { greater_than_or_equal_to: 0 }

  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :destroy
  has_many :reviews, dependent: :destroy
  
  scope :active, -> { where(active: true) }
  scope :by_category, ->(category_id) { where(category_id: category_id) }

  before_validation :generate_slug

  private

  def generate_slug
    self.slug = name.to_s.downcase.gsub(" ", "-") if slug.blank?
  end
end