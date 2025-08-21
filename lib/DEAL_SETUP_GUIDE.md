# Deal of the Day Setup Guide

## Quick Start Steps

### 1. 🚀 Launch the Application
1. Run the app: `flutter run -d chrome --debug`
2. Login to the admin dashboard
3. Navigate to **"Admin Test Suite"** in the sidebar (🧪 icon)

### 2. 🔧 Fix Images First
Click **"Fix All Images"** to ensure all products have working image URLs. This will:
- Assign working Cloudinary demo images to all products
- Update Firestore with proper image URLs
- Automatically sync products to Teja app

### 3. 🖼️ Update All Product Images (NEW)
Click **"Update All Images"** to ensure all products have working image URLs:
- Replaces broken image URLs with working Cloudinary demo images
- Updates all products in Firestore
- Ensures images will display properly in Teja app

### 4. 🔄 Force Sync to Teja App (NEW)
Click **"Force Sync to Teja"** to sync all products with images to Teja app:
- Syncs ALL products with their working images
- Ensures images appear in Teja app home screen
- Updates Deal of the Day section with proper images

### 5. 🎯 Create Deal Products
Click **"Create Sample Deals"** to generate deal products that will:
- Create 3 sample deal products with:
  - Premium Fresh Milk (29% off)
  - Organic Vegetable Pack (31% off) 
  - Artisan Whole Grain Bread (30% off)
- Each deal has working images and descriptions
- Automatically sync to Teja app
- Set proper deal start/end dates

### 6. 📈 Promote Existing Products (Optional)
Click **"Promote to Deals"** to convert existing products to deals:
- Takes your existing products
- Adds 30% discount
- Makes them "Deal of the Day"
- Sets proper deal timing

### 7. ✅ Verify Deal Display
- Check the **"Deal Widget Test"** section on the test page
- Should show your deals with:
  - Working images
  - Proper descriptions
  - "Add to Cart" functionality
  - Price discounts displayed

### 8. 🔄 Complete Sync
Click **"Complete Sync"** to ensure everything is synced to Teja application:
- Syncs all products
- Syncs categories
- Syncs deals
- Updates Teja app home screen

## What You'll See

### In Admin Dashboard:
- Product list with working images
- Deal products marked as "Deal of the Day"
- Working add/edit functionality

### In Teja App:
- Deal of the Day section populated with **ACTUAL IMAGES** (not placeholders)
- Product images displaying properly
- Categories with product counts
- Working "Add to Cart" functionality

## Image URLs Used

The system now uses Cloudinary demo images that are guaranteed to work:
- `https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg` (for milk products)
- `https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg` (for general products)
- `https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg` (for vegetables)

## Database Structure

### Deal Products Include:
```json
{
  "id": "deal_milk_premium_001",
  "name": "Premium Fresh Milk",
  "price": 4.99,
  "originalPrice": 6.99,
  "discountPercentage": 28.6,
  "description": "Fresh premium quality milk...",
  "shortDescription": "Premium quality fresh milk - 29% off!",
  "isDealOfTheDay": true,
  "dealStartDate": "2025-01-02T...",
  "dealEndDate": "2025-01-03T...",
  "imageUrl": "https://res.cloudinary.com/demo/...",
  "stockQuantity": 100,
  "rating": 4.8,
  "tags": ["Fresh", "Premium", "Local"],
  "isOrganic": true,
  "isFeatured": true
}
```

## Troubleshooting

### Images Not Showing in Teja App?
1. Click **"Update All Images"** to fix broken URLs
2. Click **"Force Sync to Teja"** to sync all products with images
3. Click **"Create Sample Deals"** to create deals with working images
4. Check console for any errors

### Deal of the Day Still Shows Placeholders?
1. Click **"Update All Images"** first
2. Click **"Force Sync to Teja"** 
3. Click **"Create Sample Deals"** to create new deals
4. Verify in **"Deal Widget Test"** section

### Teja API Connection Errors?
The system automatically enables "mock mode" if Teja endpoints aren't available. This allows testing without a live Teja backend.

## Success Indicators

✅ **Images display** in product list  
✅ **Deal widgets show** with descriptions  
✅ **Add to cart works** with proper messaging  
✅ **Test results show** green checkmarks  
✅ **Sync operations complete** successfully  
✅ **Teja app shows actual images** (not placeholders)  

## Next Steps

1. **Replace demo images** with actual product photos when ready
2. **Configure real Teja API endpoints** for production
3. **Add more products** through the regular admin interface
4. **Set up scheduled deals** using the deal management system

The system is now fully functional for testing and development!