# frozen_string_literal: true

# Users table for customer accounts (rubric 3.1.4 and 3.1.5).
class DeviseCreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      # Login details. Devise saves the password hashed and salted
      # in encrypted_password, never as plain text.
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""

      # Used for "forgot my password".
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      # Used for the "remember me" checkbox, so people stay logged in.
      t.datetime :remember_created_at

      # My saved address (rubric 3.1.5). These are optional so people can
      # sign up first and add their address later.
      t.string :name
      t.string :address
      t.string :city
      t.string :postal_code
      # Foreign key to the provinces table.
      t.references :province, foreign_key: true

      t.timestamps null: false
    end

    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
  end
end