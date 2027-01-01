# BABA COLD DRINKS & JUICE CENTER — Mobile Menu Website

This is the website source ZIP. It is ready to configure and deploy, but it is **not live until you connect your own Supabase project and hosting**.

## Included
- Mobile-first customer menu with English / Kannada / Hindi selection
- Play button for each product and Play All Items
- Admin sign-in, add/edit/delete products, upload product photos, edit prices, stock on/off
- Admin-only bill creation, saved bills, printable receipt
- UPI QR generated from the UPI ID entered in Admin Settings; optional payment link
- Supabase database and storage security policies

## Step 1 — Create Supabase project
1. Open https://supabase.com and sign in.
2. Create a new project. Save its database password safely.
3. Open **SQL Editor**, choose New query, paste all of `schema.sql`, and Run.
4. Go to **Project Settings → API** (or API Keys). Copy the Project URL and the anon/publishable key.
5. Open `config.js` and replace:
   - `YOUR_SUPABASE_PROJECT_URL`
   - `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY`
   Never use the `service_role` / secret key in the website.

## Step 2 — Create your private admin login
1. In Supabase open **Authentication → Providers → Email** and keep Email enabled.
2. Turn off public sign-ups in Authentication settings (wording may be “Enable sign ups”).
3. In **Authentication → Users**, add a user with your own email and a strong password.
4. In SQL Editor run this query after replacing the email:
   ```sql
   update auth.users
   set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
   where email = 'YOUR_ADMIN_EMAIL';
   ```
5. Sign in to the website Admin Login with that email/password. If already signed in, log out and back in after the role change.

## Step 3 — Test locally
You can open `index.html` for a quick test, but browser security may restrict some features on a file URL. Best is to use a simple local web server or upload to hosting. The Supabase connection must be configured first.

## Step 4 — Put website online
Upload `index.html` and `config.js` to a static host such as Netlify, Cloudflare Pages, or Vercel (no build command is needed for this simple static site). Keep both files in the same published folder. Then open the hosting URL on your phone.

## Step 5 — Add shop items
1. Open your website and tap **Admin Login**.
2. Sign in.
3. Use **Add new menu item**: enter the English name, optional Kannada/Hindi names, price, and optional photo.
4. Tap Save item. Repeat for all products you actually sell.
5. Use Edit to change prices or details; Mark out / Mark in to control availability. Out-of-stock products are hidden from customers.

## Step 6 — Set UPI
In Admin Dashboard → Shop & Payment Settings, enter your UPI ID (example format: `name@bank`) and optional payment link, then Save settings. The QR is a UPI payment request QR. **Payment is not automatically verified by this starter website**; check your UPI app/bank before marking an order paid or handing over items. Do not trust a customer's screenshot alone.

## Bills
Only an authenticated account with the `admin` role can create or view bills. Enter customer name, quantities and payment method, then Generate & Save Bill. Print Bill prints the receipt. Bill records are stored in Supabase.

## Important notes
- The generated logo is a clean emoji-based brand mark in the header; replace it with your own approved logo artwork if you want a custom graphic logo later.
- Kannada/Hindi speech depends on the voices installed on the customer's phone/browser. Test voice playback on the actual devices used in the shop.
- UPI QR and payment links do not provide automatic payment confirmation. For automatic verification, integrate a payment gateway with secure server-side webhooks.
- Do not share your Supabase password or service-role key. Use only the anon/publishable key in `config.js`.
- Back up your data and test admin login, stock changes, billing, and printing before relying on the website for daily sales.
- Website deployment update
