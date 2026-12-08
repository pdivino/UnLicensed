class OrdersController < ApplicationController
  before_action :load_cart_items, only: [ :new, :create ]
  before_action :require_items, only: [ :new, :create ]

  # Shows the address form.
  # If I'm logged in, my saved address is filled in for me (rubric 3.1.4).
  def new
    @customer = Customer.new
    if user_signed_in?
      @customer.name = current_user.name
      @customer.email = current_user.email
      @customer.address = current_user.address
      @customer.city = current_user.city
      @customer.postal_code = current_user.postal_code
      @customer.province_id = current_user.province_id
    end
    @provinces = Province.order(:name)
  end

  # Saves the customer and the order, then sends the customer to Stripe to pay.
  def create
    @customer = Customer.new(customer_params)
    # current_user is nil for guests, so guests can still order without an account.
    @customer.user = current_user
    @provinces = Province.order(:name)

    # transaction = the customer and the order are saved together, or not at all.
    ActiveRecord::Base.transaction do
      @customer.save!
      @order = build_order(@customer)
      @order.save!
    end

    session[:cart] = {}
    session[:last_order_id] = @order.id

    # The order is saved as "new" first. Then I send the customer to Stripe's
    # payment page. If Stripe can't start, they land on the invoice instead.
    payment_url = start_stripe_payment(@order)
    if payment_url
      redirect_to payment_url, allow_other_host: true
    else
      redirect_to order_path(@order), alert: "Your order was saved, but the payment page could not start."
    end
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end

  # Stripe sends the customer back here after they pay (rubric 3.3.1).
  # I don't just trust the web address. I ask Stripe if this payment really went
  # through, and only then change the order to "paid".
  def paid
    @order = Order.find_by(id: params[:id])

    unless can_view?(@order)
      redirect_to root_path, alert: "Invoice not found." and return
    end

    stripe_session = Stripe::Checkout::Session.retrieve(params[:session_id].to_s)
    same_order = stripe_session.metadata["order_id"].to_s == @order.id.to_s

    if stripe_session.payment_status == "paid" && same_order
      @order.update!(status: "paid")
      redirect_to order_path(@order), notice: "Payment received. Thank you!"
    else
      redirect_to order_path(@order), alert: "The payment was not completed."
    end
  rescue Stripe::StripeError
    redirect_to order_path(@order), alert: "I could not confirm the payment with Stripe."
  end

  # The invoice page.
  def show
    @order = Order.includes(order_items: :product).find_by(id: params[:id])

    # Only the person who just placed the order, or the logged-in owner of the
    # order, can see the invoice. This stops people guessing /orders/5.
    redirect_to root_path, alert: "Invoice not found." unless can_view?(@order)
  end

  private

  # True if this is the person who just placed the order, or the logged-in owner.
  def can_view?(order)
    order.present? &&
      (session[:last_order_id] == order.id ||
       (user_signed_in? && order.customer.user_id == current_user.id))
  end

  # Only these form fields are allowed (strong parameters).
  def customer_params
    params.require(:customer).permit(:name, :email, :address, :city, :postal_code, :province_id)
  end

  # Turns the session cart into a list of products and quantities.
  def load_cart_items
    cart = session[:cart] || {}
    products = Product.where(id: cart.keys)
    @items = products.map { |product| { product: product, quantity: cart[product.id.to_s].to_i } }
    @subtotal = @items.sum { |item| item[:product].price * item[:quantity] }
  end

  def require_items
    redirect_to cart_path, alert: "Your cart is empty." if @items.empty?
  end

  # Builds the order with its items. I copy the province's tax rates and each
  # product's price onto the order, so later changes can't touch old orders (rubric 3.3.2).
  def build_order(customer)
    province = customer.province
    gst = (@subtotal * province.gst).round(2)
    pst = (@subtotal * province.pst).round(2)
    hst = (@subtotal * province.hst).round(2)

    order = Order.new(
      customer: customer, status: "new", subtotal: @subtotal,
      gst_rate: province.gst, pst_rate: province.pst, hst_rate: province.hst,
      gst_amount: gst, pst_amount: pst, hst_amount: hst,
      total: @subtotal + gst + pst + hst
    )

    @items.each do |item|
      order.order_items.build(
        product: item[:product], quantity: item[:quantity], unit_price: item[:product].price
      )
    end
    order
  end

  # Creates the Stripe payment page for this order and returns its web address.
  # Stripe wants prices in cents, so I multiply by 100. The taxes are sent as
  # their own lines, so the total on Stripe matches my invoice.
  # Returns nil if Stripe can't be reached.
  def start_stripe_payment(order)
    line_items = order.order_items.map do |item|
      stripe_line(item.product.name, item.unit_price, item.quantity)
    end

    # Only the taxes that apply to this province (amount above 0) are added.
    { "GST" => order.gst_amount, "PST" => order.pst_amount, "HST" => order.hst_amount }.each do |label, amount|
      line_items << stripe_line(label, amount, 1) if amount > 0
    end

    stripe_session = Stripe::Checkout::Session.create(
      mode: "payment",
      line_items: line_items,
      customer_email: order.customer.email,
      # Stripe fills in {CHECKOUT_SESSION_ID} by itself when it sends them back.
      success_url: "#{paid_order_url(order)}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: order_url(order),
      # I save the order number on the payment, so I can check it when they return.
      metadata: { order_id: order.id }
    )
    stripe_session.url
  rescue Stripe::StripeError => e
    Rails.logger.error("Stripe could not start the payment: #{e.message}")
    nil
  end

  # One line on the Stripe payment page (name, price in cents, quantity).
  def stripe_line(name, price, quantity)
    {
      quantity: quantity,
      price_data: {
        currency: "cad",
        unit_amount: (price * 100).round,
        product_data: { name: name }
      }
    }
  end
end