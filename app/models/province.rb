class Province < ApplicationRecord
  # Name and two-letter code are required and must be unique (no two Manitobas).
  validates :name, presence: true, uniqueness: true, length: { maximum: 50 }
  validates :code, presence: true, uniqueness: true, length: { is: 2 }

  # Tax rates are stored as decimals (0.05 means 5%), so they must be
  # present and between 0 and 1.
  validates :gst, :pst, :hst, presence: true,
                              numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

  # Total tax rate for this province, as a decimal (0.12 means 12%).
  def total_tax_rate
    gst + pst + hst
  end

  # Columns the admin filter sidebar is allowed to search (Ransack safety list).
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "name", "code", "gst", "pst", "hst", "created_at", "updated_at" ]
  end

  # No linked tables are searchable from the province filters.
  def self.ransackable_associations(auth_object = nil)
    []
  end
end