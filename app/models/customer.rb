class Customer < ApplicationRecord
  # The province the customer lives in (this is the foreign key to the provinces table).
  belongs_to :province

  # The account this customer was logged in with. It's optional because guests
  # can order without an account.
  belongs_to :user, optional: true

  # A customer can place many orders.
  has_many :orders

  # Every address field is required and kept to a sensible length.
  validates :name, presence: true, length: { maximum: 100 }
  validates :address, presence: true, length: { maximum: 150 }
  validates :city, presence: true, length: { maximum: 80 }

  # Email must look like a real email address (Ruby's built-in pattern).
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  # Postal code must match the Canadian format, like R3C 1A1.
  validates :postal_code, presence: true,
                          format: { with: /\A[A-Za-z]\d[A-Za-z][ -]?\d[A-Za-z]\d\z/,
                                    message: "must be a valid Canadian postal code" }

  # Columns the admin filter sidebar is allowed to search (Ransack safety list).
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "name", "email", "address", "city", "postal_code", "province_id", "user_id", "created_at", "updated_at" ]
  end

  # Linked tables the admin filter is allowed to search through.
  def self.ransackable_associations(auth_object = nil)
    [ "province", "orders", "user" ]
  end
end