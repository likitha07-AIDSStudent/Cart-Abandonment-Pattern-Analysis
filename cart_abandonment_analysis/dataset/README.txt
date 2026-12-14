CART ABANDONMENT ANALYSIS — STARTER DATASET

Files
1. checkout_event_log.csv
   Event-level checkout funnel data. One row per stage reached by a session.
2. cart_sessions.csv
   One row per shopping session, with the final stage and purchase/abandonment flag.

IMPORTANT DATA PROVENANCE
This is a SYNTHETIC / SIMULATED educational dataset generated for this portfolio project.
It is not real customer data and must not be described as real-world observed data.
Use it to practise Python, SQL, and Power BI workflows. State clearly in your GitHub
README and resume that the analysis uses simulated e-commerce data.

Fields in checkout_event_log.csv
- session_id, customer_id, event_timestamp, event_name
- device_type, product_category, cart_value, item_count

Fields in cart_sessions.csv
- session_id, customer_id, session_start, device_type, product_category
- cart_value, item_count, last_checkout_stage, purchase_completed, abandoned

Funnel stages
cart_viewed -> checkout_started -> shipping_entered -> payment_entered -> order_placed

The data intentionally contains a realistic funnel shape for analysis practice.
It does not include actual checkout failure reasons, shipping costs, or payment errors.
