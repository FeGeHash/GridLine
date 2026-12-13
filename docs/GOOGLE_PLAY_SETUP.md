# Google Play PRO Subscription Setup

This guide walks through setting up GRIDLINE PRO subscriptions for Google Play Store.

## Step 1: Create Products in Google Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Select your app (GRIDLINE)
3. Navigate to **Monetize** → **Products** → **Subscriptions**
4. Create 3 products with these exact IDs:

### Monthly Subscription
- **Product ID**: `gridline_pro_monthly`
- **Name**: GRIDLINE PRO Monthly
- **Description**: Access all premium features. Auto-renews monthly.
- **Price**: Set your local price (e.g., $2.99 USD)
- **Benefits**: Full access to PRO features, cancel anytime
- **Base Plan**: Monthly, auto-renewing

### Yearly Subscription
- **Product ID**: `gridline_pro_yearly`
- **Name**: GRIDLINE PRO Yearly
- **Description**: Best value! Access all premium features. Auto-renews yearly.
- **Price**: Set your local price (e.g., $19.99 USD — ~40% off monthly)
- **Benefits**: Full access to PRO features, save vs monthly
- **Base Plan**: Yearly, auto-renewing

### Lifetime Purchase
- **Product ID**: `gridline_pro_lifetime`
- **Name**: GRIDLINE PRO Lifetime
- **Description**: One-time purchase. Lifetime access to all premium features.
- **Price**: Set your local price (e.g., $49.99 USD)
- **Benefits**: Permanent PRO access, no renewal

## Step 2: Configure Pricing

1. In each product, set up **regional pricing**
2. Enable all countries where your app is available
3. Consider purchasing power parity (PPP) for emerging markets
4. Google Play will suggest prices based on your base currency

## Step 3: Set Up Subscription Benefits

For each subscription, add benefits:
- "Advanced Statistics & Driver Analytics"
- "Premium Widget Designs"
- "Race Weekend PRO with Session Schedule"
- "News PRO with Bookmarks"
- "Custom Themes & Unlimited Customization"
- "Ad-Free Experience"

## Step 4: Configure Introductory Offers (Optional)

1. **Free Trial**: 7-day free trial for new subscribers
2. **Intro Price**: 50% off first month
3. Set up in **Subscription** → **Base plans** → **Offers**

## Step 5: Set Up Grace Period

1. Go to **Settings** → **Subscription settings**
2. Set **Grace period**: 3 days (gives users time to fix payment issues)
3. Enable **Account hold**: Pause subscription during payment issues

## Step 6: Test Purchases

### Internal Testing
1. Add your email to **Internal testing** track
2. Install app from Play Store internal testing link
3. Use test payment methods:
   - `4111 1111 1111 1111` (Visa test card)
   - Or use "Always approve" test method

### License Testing
1. Go to **Setup** → **License testing**
2. Add tester email addresses
3. Testers will see "Test card, always approves" in payment flow

## Step 7: Submit for Review

1. Complete **App content** questionnaire
2. Add **Privacy Policy** URL
3. Fill in **Subscription** declaration
4. Submit app update for review
5. Google typically reviews in 1-7 days

## Step 8: Production Checklist

- [ ] All 3 product IDs created and active
- [ ] Regional pricing configured
- [ ] Subscription benefits listed
- [ ] Privacy policy mentions subscriptions
- [ ] Terms of service covers auto-renewal
- [ ] Test purchases verified
- [ ] App content questionnaire complete
- [ ] Billing permission in AndroidManifest ✅ (already added)

## Product ID Reference

| Product | ID | Type |
|---------|---|---|
| Monthly | `gridline_pro_monthly` | Subscription |
| Yearly | `gridline_pro_yearly` | Subscription |
| Lifetime | `gridline_pro_lifetime` | Non-consumable |

## Verification

After setup, verify products load in app:
1. Install app from internal testing
2. Navigate to Settings → GRIDLINE PRO
3. You should see 3 pricing plans with real prices
4. Tap any plan → Google Play payment sheet opens
5. Complete test purchase → PRO unlocks immediately

## Support

- Google Play Billing: [developers.google.com/android/google-play/billing](https://developers.google.com/android/google-play/billing)
- Flutter in_app_purchase: [pub.dev/packages/in_app_purchase](https://pub.dev/packages/in_app_purchase)
- Issues? Check `adb logcat | grep -i billing` for errors
