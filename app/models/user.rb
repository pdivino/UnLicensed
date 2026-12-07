class User < ApplicationRecord
  # Devise does the login work for me. Each of these turns on one feature:
  # database_authenticatable = log in with email and password (saved hashed and salted)
  # registerable = people can sign up and edit their account
  # recoverable = "forgot my password"
  # rememberable = the "remember me" checkbox
  # validatable = checks the email and password when someone signs up
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # The province saved on my account (rubric 3.1.5). It's optional,
  # so people can sign up first and add their address later.
  belongs_to :province, optional: true

  # The customer records made when I check out while logged in.
  # nullify = if my account is deleted, the old orders stay (just without a user).
  has_many :customers, dependent: :nullify

  # All my past orders, found through my customer records.
  has_many :orders, through: :customers

  # The address fields are optional, but if they're filled in they
  # have to be a sensible length and format (rubric 4.2.1).
  validates :name, length: { maximum: 100 }
  validates :address, length: { maximum: 150 }
  validates :city, length: { maximum: 80 }

  # Postal code must look like a Canadian one (like R3C 1A1), if it's filled in.
  validates :postal_code,
            format: { with: /\A[A-Za-z]\d[A-Za-z][ -]?\d[A-Za-z]\d\z/,
                      message: "must be a valid Canadian postal code" },
            allow_blank: true
end