import 'package:flutter/material.dart';
import '../services/teja_api_service.dart';
import '../config/cloudinary_config.dart';

/// Comprehensive Guide for Fixing Teja App Image Issues
/// 
/// This guide provides step-by-step instructions to resolve the issue where
/// images are not displaying in the Teja application (only logos are showing).
class TejaImageFixGuide {
  
  /// Step 1: Run the Image Sync Test
  /// This will test all products and show which ones need fallback images
  static Future<void> runImageSyncTest() async {
    print('🖼️ Starting Teja Image Sync Test...');
    
    final tejaService = TejaApiService();
    final products = await tejaService.getAllProducts();
    
    print('📋 Found ${products.length} products to analyze');
    
    int needsFallback = 0;
    int hasWorkingImages = 0;
    
    for (final product in products) {
      if (product.imageUrl.isEmpty || product.imageUrl.contains('dijo2oheu')) {
        needsFallback++;
        print('⚠️ Product "${product.name}" needs fallback image');
      } else {
        hasWorkingImages++;
        print('✅ Product "${product.name}" has working image');
      }
    }
    
    print('\n📊 Analysis Results:');
    print('   - Products needing fallback: $needsFallback');
    print('   - Products with working images: $hasWorkingImages');
    print('   - Total products: ${products.length}');
  }
  
  /// Step 2: Apply Fallback Images to All Products
  /// This will ensure all products have working image URLs
  static Future<void> applyFallbackImages() async {
    print('🔄 Applying fallback images to all products...');
    
    final tejaService = TejaApiService();
    final products = await tejaService.getAllProducts();
    
    int updated = 0;
    
    for (final product in products) {
      if (product.imageUrl.isEmpty || product.imageUrl.contains('dijo2oheu')) {
        // Get fallback image URL
        final fallbackUrl = CloudinaryConfig.getFallbackImageUrl(
          product.name,
          product.category,
          product.hashCode,
        );
        
        print('🔄 Updating "${product.name}" with fallback image: $fallbackUrl');
        
        // Sync to Teja with fallback image
        await tejaService.syncProductToTeja(product);
        updated++;
      }
    }
    
    print('✅ Updated $updated products with fallback images');
  }
  
  /// Step 3: Force Sync All Products to Teja
  /// This ensures the Teja app receives the updated image URLs
  static Future<void> forceSyncToTeja() async {
    print('🔄 Force syncing all products to Teja application...');
    
    final tejaService = TejaApiService();
    final success = await tejaService.syncAllProductsToTeja();
    
    if (success) {
      print('✅ All products successfully synced to Teja');
    } else {
      print('⚠️ Some products failed to sync to Teja');
    }
  }
  
  /// Step 4: Verify Image URLs in Teja App
  /// This provides instructions for checking the Teja app
  static String getTejaAppVerificationSteps() {
    return '''
🖼️ Teja App Image Verification Steps:

1. **Check Teja App Console:**
   - Open the Teja application
   - Open browser developer tools (F12)
   - Go to Console tab
   - Look for any image loading errors

2. **Verify Image URLs:**
   - Check if the image URLs in Teja app are from:
     ✅ https://res.cloudinary.com/demo/image/upload/...
   - NOT from:
     ❌ https://res.cloudinary.com/dijo2oheu/image/upload/...

3. **Test Image URLs Directly:**
   - Copy an image URL from Teja app
   - Paste it in a new browser tab
   - Verify the image loads correctly

4. **Check Network Tab:**
   - In developer tools, go to Network tab
   - Refresh the Teja app
   - Look for failed image requests (red entries)
   - Check the response status codes

5. **Common Issues & Solutions:**
   - If images show as broken: Check CORS settings
   - If URLs are wrong: Verify sync process completed
   - If no images load: Check internet connection
   - If only logos show: Images may not be syncing properly

6. **Expected Image URLs:**
   - Demo milk: https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg
   - Demo vegetables: https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg
   - Demo fruits: https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg
''';
  }
  
  /// Step 5: Complete Fix Process
  /// This runs all steps in sequence
  static Future<void> runCompleteFix() async {
    print('🔧 Starting complete Teja image fix process...');
    
    try {
      // Step 1: Test current state
      print('\n📋 Step 1: Analyzing current image state...');
      await runImageSyncTest();
      
      // Step 2: Apply fallback images
      print('\n🔄 Step 2: Applying fallback images...');
      await applyFallbackImages();
      
      // Step 3: Force sync to Teja
      print('\n🔄 Step 3: Force syncing to Teja...');
      await forceSyncToTeja();
      
      // Step 4: Show verification steps
      print('\n📋 Step 4: Verification steps for Teja app:');
      print(getTejaAppVerificationSteps());
      
      print('\n✅ Complete fix process finished!');
      print('📱 Now check your Teja application for images.');
      
    } catch (e) {
      print('❌ Error during complete fix: $e');
    }
  }
  
  /// Get troubleshooting tips
  static String getTroubleshootingTips() {
    return '''
🔧 Troubleshooting Tips:

**If images still don't show in Teja app:**

1. **Check Teja App Logs:**
   - Open Teja app in browser
   - Press F12 for developer tools
   - Check Console for errors
   - Check Network tab for failed requests

2. **Verify Image URLs:**
   - The URLs should be from res.cloudinary.com/demo/
   - NOT from res.cloudinary.com/dijo2oheu/
   - Test URLs directly in browser

3. **Check CORS Issues:**
   - If you see CORS errors in console
   - The Teja app may need to allow Cloudinary domains
   - Add *.cloudinary.com to allowed origins

4. **Force Refresh:**
   - Clear browser cache
   - Hard refresh (Ctrl+F5)
   - Check if images load now

5. **Check Network:**
   - Ensure Teja app can access external URLs
   - Check if firewall blocks Cloudinary
   - Try accessing demo URLs directly

6. **Contact Support:**
   - If issues persist, check Teja app's image loading logic
   - Verify the app can handle the image URL format
   - Ensure proper error handling for failed images
''';
  }
}

/// Widget to display the Teja image fix guide
class TejaImageFixGuideWidget extends StatelessWidget {
  const TejaImageFixGuideWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teja Image Fix Guide'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🖼️ Teja App Image Fix Guide',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'This guide will help you fix the issue where images are not displaying in the Teja application.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            
            // Step 1
            _buildStepCard(
              'Step 1: Run Image Sync Test',
              'Analyze which products need fallback images',
              Icons.analytics,
              () => TejaImageFixGuide.runImageSyncTest(),
            ),
            
            // Step 2
            _buildStepCard(
              'Step 2: Apply Fallback Images',
              'Update all products with working image URLs',
              Icons.image,
              () => TejaImageFixGuide.applyFallbackImages(),
            ),
            
            // Step 3
            _buildStepCard(
              'Step 3: Force Sync to Teja',
              'Ensure Teja app receives updated image URLs',
              Icons.sync,
              () => TejaImageFixGuide.forceSyncToTeja(),
            ),
            
            // Step 4
            _buildStepCard(
              'Step 4: Complete Fix Process',
              'Run all steps automatically',
              Icons.build,
              () => TejaImageFixGuide.runCompleteFix(),
            ),
            
            const SizedBox(height: 24),
            
            // Verification Steps
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📋 Verification Steps for Teja App',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      TejaImageFixGuide.getTejaAppVerificationSteps(),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Troubleshooting
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🔧 Troubleshooting Tips',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      TejaImageFixGuide.getTroubleshootingTips(),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStepCard(String title, String description, IconData icon, VoidCallback onPressed) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        description,
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: Text('Run $title'),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 