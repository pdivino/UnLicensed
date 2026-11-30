class Product < ApplicationRecord
  # Each product belongs to exactly one category (one-to-many).
  belongs_to :category

  # A product can appear in many order lines. restrict_with_error blocks deleting
  # a product that was already ordered, so old invoices can't break.
  has_many :order_items, dependent: :restrict_with_error

  # Many-to-many: a product is in many orders, and an order has many products.
  # The order_items table sits in the middle and links the two.
  has_many :orders, through: :order_items

  # Lets each product have one uploaded image (Active Storage).
  has_one_attached :image

  # Name is required and kept to a sensible length.
  validates :name, presence: true, length: { maximum: 100 }

  # Description is required so the product page is never empty.
  validates :description, presence: true

  # Price is required, must be a number, and can't be negative.
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Stock must be a whole number (no 2.5 shirts) and can't be negative.
  validates :stock_quantity, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # on_sale must be true or false (presence doesn't work for false, so we use inclusion).
  validates :on_sale, inclusion: { in: [ true, false ] }

  # Columns the admin filter sidebar is allowed to search (Ransack safety list).
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "name", "description", "price", "on_sale", "stock_quantity", "category_id", "created_at", "updated_at" ]
  end

  # Linked tables the admin filter is allowed to search through.
  def self.ransackable_associations(auth_object = nil)
    [ "category" ]
  end
end