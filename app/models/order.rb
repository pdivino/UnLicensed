class Order < ApplicationRecord
  # The only three statuses an order can have.
  STATUSES = %w[new paid shipped].freeze

  # Each order belongs to one customer (one-to-many).
  belongs_to :customer

  # An order has many order lines. If the order is deleted, its lines go too.
  has_many :order_items, dependent: :destroy

  # Many-to-many: the products in this order, found through the order lines.
  has_many :products, through: :order_items

  # Status is required and must be one of the three allowed values.
  validates :status, presence: true, inclusion: { in: STATUSES }

  # Tax rates saved on the order (copied from the province at checkout)
  # must be present and can't be negative.
  validates :gst_rate, :pst_rate, :hst_rate, presence: true,
                                             numericality: { greater_than_or_equal_to: 0 }

  # Money amounts must be present, numeric and can't be negative.
  validates :subtotal, :gst_amount, :pst_amount, :hst_amount, :total,
            presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Columns the admin filter sidebar is allowed to search (Ransack safety list).
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "customer_id", "status", "subtotal", "gst_rate", "pst_rate", "hst_rate",
      "gst_amount", "pst_amount", "hst_amount", "total", "created_at", "updated_at" ]
  end

  # Linked tables the admin filter is allowed to search through.
  def self.ransackable_associations(auth_object = nil)
    [ "customer", "order_items" ]
  end
end