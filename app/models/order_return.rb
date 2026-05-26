class OrderReturn < ApplicationRecord
  belongs_to :order
  belongs_to :user

  enum :reason, {
    defective: 0,
    wrong_item: 1,
    changed_mind: 2,
    damaged: 3,
    other: 4
  }

  enum :status, {
    pending: 0,
    approved: 1,
    rejected: 2
  }

  validates :reason, presence: true
  validates :description, presence: true, length: { minimum: 10 }
end
