ActiveAdmin.register Order do
  # Orders are created by customers at checkout, so the admin can look at them and
  # change their status, but can't create or delete them (rubric 3.2.2).
  actions :index, :show, :edit, :update

  # The only thing the admin is allowed to change on an order is its status.
  permit_params :status

  # Filters on the right side of the orders list.
  filter :status, as: :select, collection: Order::STATUSES
  filter :created_at

  # Load the customer, order lines and products in one go (faster than one by one).
  controller do
    def scoped_collection
      super.includes(:customer, order_items: :product)
    end
  end

  # The orders list: everything the admin needs is on this one page.
  index do
    id_column

    column "Customer" do |order|
      "#{order.customer.name} (#{order.customer.email})"
    end

    # One line per product, like "2 x Canvas Work Shorts".
    column "Products ordered" do |order|
      ul do
        order.order_items.each do |item|
          li "#{item.quantity} x #{item.product.name}"
        end
      end
    end

    column :subtotal

    # GST + PST + HST added together.
    column "Taxes" do |order|
      number_to_currency(order.gst_amount + order.pst_amount + order.hst_amount)
    end

    column "Grand total", :total
    column :status
    column :created_at

    actions
  end

  # The edit page only has the status dropdown (new, paid, shipped).
  # I do this by hand so the admin can't edit the customer or the prices.
  form do |f|
    f.inputs "Change order status" do
      f.input :status, as: :select, collection: Order::STATUSES, include_blank: false
    end
    f.actions
  end

  # The page for one order, with the full invoice details.
  show do
    attributes_table do
      row :id
      row :status
      row :created_at
      row("Customer") { |order| order.customer.name }
      row("Email") { |order| order.customer.email }
      row("Address") do |order|
        customer = order.customer
        "#{customer.address}, #{customer.city}, #{customer.province.name} #{customer.postal_code}"
      end
    end

    panel "Items ordered" do
      table_for resource.order_items do
        column("Product") { |item| item.product.name }
        column("Price paid") { |item| number_to_currency(item.unit_price) }
        column("Quantity") { |item| item.quantity }
        column("Line total") { |item| number_to_currency(item.line_total) }
      end
    end

    panel "Totals" do
      attributes_table_for resource do
        row("Subtotal") { |order| number_to_currency(order.subtotal) }
        row("GST") { |order| number_to_currency(order.gst_amount) }
        row("PST") { |order| number_to_currency(order.pst_amount) }
        row("HST") { |order| number_to_currency(order.hst_amount) }
        row("Grand total") { |order| number_to_currency(order.total) }
      end
    end
  end
end