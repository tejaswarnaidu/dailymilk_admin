# Daily Milk Admin Dashboard

A comprehensive Flutter admin panel for managing a milk delivery service business. This application provides a complete solution for managing products, orders, users, deliveries, and more with integrated Cloudinary image storage and Firebase backend.

## 🚀 Features

### Core Management
- **Product Management**: Add, edit, delete products with image upload
- **Category & Subcategory Management**: Organize products hierarchically
- **Collection Management**: Create product collections and bundles
- **User Management**: Manage customers and their profiles
- **Order Management**: Handle normal orders and subscriptions
- **Delivery Management**: Manage delivery boys, cities, and time slots

### Marketing & Sales
- **Banner Management**: Create and manage promotional banners
- **Coupon System**: Create and manage discount coupons
- **Push Notifications**: Send notifications to customers

### Admin Features
- **Dashboard Analytics**: Overview of business metrics
- **Settings Management**: Configure app settings
- **Profile Management**: Admin profile updates
- **Bulk Import**: Import data in bulk

## 🛠️ Technology Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Firestore, Authentication)
- **Image Storage**: Cloudinary
- **State Management**: Provider + Riverpod
- **UI Framework**: Material Design

## 📦 Dependencies

```yaml
dependencies:
  flutter_riverpod: ^2.0.0
  provider: ^6.0.5
  firebase_auth: ^4.17.4
  firebase_core: ^2.31.0
  cloud_firestore: ^4.14.0
  cloudinary_public: ^0.21.0
  image_picker: ^0.8.7+5
  file_picker: ^8.0.0+1
  http: ^0.13.6
```

## ⚙️ Setup Instructions

### 1. Prerequisites
- Flutter SDK (^3.8.1)
- Firebase project setup
- Cloudinary account

### 2. Firebase Configuration
1. Create a new Firebase project
2. Enable Authentication and Firestore
3. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Run `flutterfire configure` to generate `firebase_options.dart`

### 3. Cloudinary Configuration
1. Create a Cloudinary account at [cloudinary.com](https://cloudinary.com)
2. Get your credentials:
   - Cloud Name: `dijo2oheu`
   - API Key: `762252672757543`
   - API Secret: `2v0c47pkYW5YxrBMSJ7Tf91AFCs`
   - Upload Preset: `teja_dailymilk`

3. Update credentials in `lib/config/cloudinary_config.dart`

### 4. Installation
```bash
# Clone the repository
git clone <repository-url>
cd dailymilk_admin

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## 🔗 Cloudinary-Firestore Integration

This app uses a sophisticated integration between Cloudinary (for image storage) and Firestore (for metadata):

### How it works:
1. **Image Upload**: Images are uploaded to Cloudinary with organized folder structure
2. **Metadata Storage**: Image metadata is automatically stored in Firestore
3. **URL Management**: Cloudinary URLs are saved in Firestore documents
4. **Transformations**: Automatic image transformations (thumbnails, different sizes)

### Folder Structure:
- `dailymilk/products/` - Product images
- `dailymilk/categories/` - Category images
- `dailymilk/banners/` - Banner images
- `dailymilk/users/` - User profile images

### Testing the Integration:
1. Login to the admin panel
2. Navigate to **Settings > Cloudinary Test**
3. Use the test screen to verify connection and upload test images

## 📱 Usage

### Adding Products with Images:
1. Go to **Product > Add Product**
2. Fill in product details
3. Click **Pick Image** to select from gallery
4. Submit - image will be uploaded to Cloudinary automatically
5. Product data with Cloudinary URL will be saved to Firestore

### Managing Images:
- All uploaded images are tracked in the `cloudinary_images` collection
- Images include metadata like upload time, folder, dimensions
- Automatic image transformations are available for different sizes

## 🔧 Configuration Files

- `lib/config/cloudinary_config.dart` - Cloudinary settings
- `lib/services/cloudinary_firestore_service.dart` - Integration service
- `firebase_options.dart` - Firebase configuration
- `pubspec.yaml` - Dependencies

## 🏗️ Project Structure

```
lib/
├── config/           # Configuration files
├── features/         # Feature-based modules
│   ├── auth/         # Authentication
│   ├── product/      # Product management
│   ├── category/     # Category management
│   ├── user/         # User management
│   └── ...
├── services/         # External services
├── providers/        # State management
├── widgets/          # Reusable widgets
└── utils/           # Utilities
```

## 🚀 Getting Started

1. **Login**: Use Firebase Authentication to login
2. **Dashboard**: View overview of your business
3. **Add Products**: Start by adding categories, then products
4. **Test Upload**: Use the Cloudinary test screen to verify image uploads
5. **Manage Orders**: Handle incoming orders and deliveries

## 🔐 Security

- Firebase security rules are configured for admin access
- Cloudinary uploads use secure upload presets
- Image metadata is tracked for audit purposes
- API keys should be moved to environment variables in production

## 📞 Support

For issues or questions about the Cloudinary-Firestore integration, check:
1. The **Cloudinary Test** screen for connection status
2. Console logs for detailed error messages
3. Firestore console for stored metadata
4. Cloudinary dashboard for uploaded images
