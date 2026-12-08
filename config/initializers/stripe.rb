# Gives Stripe my secret test key (rubric 3.3.1).
# The key is stored in my encrypted credentials, so it's never written in my code
# or pushed to GitHub in plain text.
Stripe.api_key = Rails.application.credentials.dig(:stripe, :secret_key)