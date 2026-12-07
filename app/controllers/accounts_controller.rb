class AccountsController < ApplicationController
  # Only logged-in customers can see their account page.
  # authenticate_user! comes from Devise. It sends anyone who isn't
  # logged in to the login page.
  before_action :authenticate_user!

  # My account page: shows my saved details.
  def show
    @user = current_user
  end

  # The form where I add or change my address and province.
  def edit
    @user = current_user
    @provinces = Province.order(:name)
  end

  # Saves the form. If something is wrong (like a bad postal code),
  # it shows the form again with the error messages.
  def update
    @user = current_user
    @provinces = Province.order(:name)

    if @user.update(account_params)
      redirect_to account_path, notice: "Your address was saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  # Only these fields can be changed from the form (strong parameters).
  # Leaving out email and password means this form can't change them by accident.
  def account_params
    params.require(:user).permit(:name, :address, :city, :postal_code, :province_id)
  end
end