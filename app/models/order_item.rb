class OrderItem < ApplicationRecord
  # One line on an order: which order it is on, and which product was bought.
  belongs_to :order
  belongs_to :product

  # Quantity must be a whole number of at least 1.
  validates :quantity, presence: true,
                       numericality: { only_integer: true, greater_than: 0 }

  # The price is copied from the product at checkout, so later price
  # changes never alter old orders. It can't be negative.
  validates :unit_price, presence: true,
                         numericality: { greater_than_or_equal_to: 0 }

  # Price times quantity for this line. The invoice uses it.
  def line_total
    unit_price * quantity
  end

  # Columns the admin filter sidebar is allowed to search (Ransack safety list).
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "order_id", "product_id", "quantity", "unit_price", "created_at", "updated_at" ]
  end

  # Linked tables the admin filter is allowed to search through.
  def self.ransackable_associations(auth_object = nil)
    [ "order", "product" ]
  end
end