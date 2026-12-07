# Links each customer record to a user account (if they were logged in when they ordered).
class AddUserToCustomers < ActiveRecord::Migration[7.2]
  def change
    # null: true (optional) because guests can still order without an account,
    # and my old customers don't have a user.
    add_reference :customers, :user, null: true, foreign_key: true
  end
end