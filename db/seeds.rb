# Seed file: fills the database with starter data.
# Run with: rails db:seed
# find_or_create_by! = only creates a record if it doesn't already exist,
# so running this twice won't make duplicates.

# Starter admin account (created by ActiveAdmin's installer).
# It's made in development, or in the Docker container when I start it with SEED_ADMIN=true.
# In the container I can set my own password with ADMIN_PASSWORD (rubric 5.7).
if Rails.env.development? || ENV["SEED_ADMIN"] == "true"
  AdminUser.find_or_create_by!(email: "admin@example.com") do |admin|
    admin.password = ENV.fetch("ADMIN_PASSWORD", "password")
    admin.password_confirmation = ENV.fetch("ADMIN_PASSWORD", "password")
  end
end

# The 13 provinces and territories with their tax rates (needed for checkout).
# They live in their own file, so I load it from here. That way the container
# gets the provinces when it seeds.
load Rails.root.join("db", "province_seeds.rb")

# The five UnLicensed clothing categories.
categories = {}
[ "Shirts", "Shorts", "Hoodies", "Pants", "Socks" ].each do |name|
  categories[name] = Category.find_or_create_by!(name: name)
end

# Products with real names and descriptions (rubric 1.2 needs at least 10).
products = [
  { name: "Heavyweight Work Tee", category: "Shirts", price: 39.99, stock: 25,
    description: "Thick 100% cotton tee built for long shifts and weekends." },
  { name: "Prairie Pocket Tee", category: "Shirts", price: 34.99, stock: 30,
    description: "Relaxed-fit cotton tee with a chest pocket and a small prairie skyline print." },
  { name: "Canvas Work Shirt", category: "Shirts", price: 74.99, stock: 12,
    description: "Button-up shirt in washed cotton canvas with two flap pockets." },
  { name: "Canvas Work Shorts", category: "Shorts", price: 59.99, stock: 18,
    description: "Durable canvas shorts with a hammer loop and reinforced back pockets." },
  { name: "Ripstop Utility Shorts", category: "Shorts", price: 54.99, stock: 20,
    description: "Lightweight ripstop shorts with cargo pockets for summer markets and job sites." },
  { name: "Prairie Work Hoodie", category: "Hoodies", price: 64.99, stock: 15,
    description: "Heavyweight cotton hoodie with a kangaroo pocket." },
  { name: "Thermal-Lined Zip Hoodie", category: "Hoodies", price: 84.99, stock: 10,
    description: "Full-zip hoodie with a waffle-knit thermal lining for Winnipeg winters." },
  { name: "Double-Knee Carpenter Pants", category: "Pants", price: 89.99, stock: 14,
    description: "Classic carpenter pants with reinforced double knees and a tool pocket." },
  { name: "Trail Hiking Pants", category: "Pants", price: 79.99, stock: 16,
    description: "Stretch hiking pants with a water-resistant finish and zip pockets." },
  { name: "Heavy Wool Work Socks", category: "Socks", price: 19.99, stock: 40,
    description: "Thick wool-blend socks with a cushioned sole for steel-toe boots." },
  { name: "Everyday Crew Socks 3-Pack", category: "Socks", price: 24.99, stock: 35,
    description: "Three pairs of soft cotton crew socks with the UnLicensed logo at the ankle." },
  { name: "Long Sleeve Logo Tee", category: "Shirts", price: 44.99, stock: 22,
    description: "Heavyweight long sleeve tee with a bold UnLicensed logo on the back." }
]

products.each do |p|
  Product.find_or_create_by!(name: p[:name]) do |product|
    product.category = categories[p[:category]]
    product.description = p[:description]
    product.price = p[:price]
    product.stock_quantity = p[:stock]
  end
end

# Rubric 1.6: at least 100 products across at least 4 categories.
# I didn't want to type 100 products by hand, so I mix two lists:
# a style word (Heavyweight, Prairie...) and a garment (Work Tee, Zip Hoodie...).
# 4 style words x 6 garments x 5 categories = 120 products.
# I'm not using random numbers, so I get the same products every time I seed.

# My style words. Each one has a sentence that gets added to the description.
style_words = {
  "Heavyweight" => "Cut from thick, long-wearing fabric.",
  "Prairie" => "Designed in Winnipeg for prairie weather.",
  "Washed" => "Pre-washed for a soft, broken-in feel.",
  "Rugged" => "Reinforced where work wears things out fastest."
}

# For each category: the garments I sell, a short description of each,
# and the starting price for that category.
catalogue = {
  "Shirts" => {
    base_price: 29,
    garments: {
      "Work Tee" => "A sturdy everyday tee for long shifts.",
      "Pocket Tee" => "A relaxed tee with a handy chest pocket.",
      "Henley" => "A buttoned-neck shirt that works on its own or layered.",
      "Flannel Shirt" => "A warm brushed-cotton button-up shirt.",
      "Long Sleeve Tee" => "A long sleeve tee for cool mornings.",
      "Chambray Shirt" => "A light woven button-up shirt that breathes."
    }
  },
  "Shorts" => {
    base_price: 44,
    garments: {
      "Work Shorts" => "Tough shorts with deep pockets for the job site.",
      "Cargo Shorts" => "Roomy shorts with side cargo pockets.",
      "Utility Shorts" => "Shorts with a hammer loop and tool pocket.",
      "Carpenter Shorts" => "Shorts with a reinforced front for heavy tools.",
      "Jogger Shorts" => "Soft shorts with an elastic waist for easy movement.",
      "Hiking Shorts" => "Quick-drying shorts for the trail."
    }
  },
  "Hoodies" => {
    base_price: 59,
    garments: {
      "Pullover Hoodie" => "A classic pullover with a kangaroo pocket.",
      "Zip Hoodie" => "A full-zip hoodie that is easy to layer.",
      "Fleece Hoodie" => "A fleece-lined hoodie for cold days.",
      "Crewneck Sweatshirt" => "A cosy crewneck with a ribbed collar and cuffs.",
      "Half-Zip Pullover" => "A half-zip pullover for a cleaner look.",
      "Hooded Sweatshirt" => "A roomy hooded sweatshirt for everyday wear."
    }
  },
  "Pants" => {
    base_price: 69,
    garments: {
      "Work Pants" => "Straight-leg pants made for hard daily wear.",
      "Carpenter Pants" => "Pants with a tool pocket and a hammer loop.",
      "Cargo Pants" => "Pants with large cargo pockets on each leg.",
      "Canvas Pants" => "Pants in tough canvas that softens with wear.",
      "Hiking Pants" => "Stretch pants that move with you on the trail.",
      "Utility Pants" => "Pants with extra pockets for tools and gear."
    }
  },
  "Socks" => {
    base_price: 14,
    garments: {
      "Crew Socks" => "Everyday crew socks with a cushioned footbed.",
      "Wool Socks" => "Warm wool-blend socks that wick away moisture.",
      "Boot Socks" => "Tall socks that fit comfortably inside work boots.",
      "Ankle Socks" => "Low-cut socks for sneakers and shorts.",
      "Thermal Socks" => "Extra-warm socks for cold shifts outdoors.",
      "Cushioned Socks" => "Thick, padded socks for long days on your feet."
    }
  }
}

# Counts the products as I make them, so I can change the price and stock a little.
count = 0

# Go through every category, every garment in it, and every style word,
# and make one product for each combination.
catalogue.each do |category_name, details|
  details[:garments].each do |garment, garment_description|
    style_words.each do |style, style_description|
      count += 1

      # If a product with this name already exists, it gets skipped (no duplicates).
      Product.find_or_create_by!(name: "#{style} #{garment}") do |product|
        product.category = categories[category_name]
        product.description = "#{garment_description} #{style_description}"
        # The price goes up in steps of $5 (like 29.99, 34.99, 39.99).
        product.price = details[:base_price] + (count % 5) * 5 + 0.99
        product.stock_quantity = 10 + (count * 7) % 40
        # Every 9th product is on sale, so my "On sale" filter has something to show.
        product.on_sale = (count % 9).zero?
      end
    end
  end
end

# Product images (rubric 5.7: the container needs products WITH images).
# I keep one placeholder picture per category in db/seed_images/.
image_files = {
  "Shirts" => "shirts.png",
  "Shorts" => "shorts.png",
  "Hoodies" => "hoodies.png",
  "Pants" => "pants.png",
  "Socks" => "socks.png"
}

Product.includes(:category).find_each do |product|
  # If a product already has a picture (like one I uploaded myself), I leave it alone.
  next if product.image.attached?

  file_name = image_files[product.category.name]
  path = Rails.root.join("db", "seed_images", file_name.to_s)
  next unless file_name && File.exist?(path)

  File.open(path) do |file|
    product.image.attach(io: file, filename: file_name, content_type: "image/png")
  end
end

puts "Seeded #{Category.count} categories, #{Product.count} products and #{Province.count} provinces."
puts "Products with an image: #{Product.joins(:image_attachment).count}"