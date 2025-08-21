import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/teja_app_product_service.dart';

class TejaApiEndpoints {
  static final TejaAppProductService _productService = TejaAppProductService();

  /// API endpoint to get home screen data for Teja application
  static Future<Map<String, dynamic>> getHomeScreenData() async {
    try {
      final data = await _productService.getHomeScreenData();
      return {
        'status': 'success',
        'message': 'Home screen data retrieved successfully',
        'data': data['data'],
        'meta': data['meta'],
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get home screen data',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to get all categories with products
  static Future<Map<String, dynamic>> getCategories() async {
    try {
      final homeData = await _productService.getHomeScreenData();
      final categories = homeData['data']['categories'] ?? [];

      return {
        'status': 'success',
        'message': 'Categories retrieved successfully',
        'data': {'categories': categories, 'count': categories.length},
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get categories',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to get products by category
  static Future<Map<String, dynamic>> getProductsByCategory(
    String categoryName,
  ) async {
    try {
      final data = await _productService.getProductsByCategory(categoryName);

      if (data['success']) {
        return {
          'status': 'success',
          'message': 'Products retrieved successfully',
          'data': {
            'category': data['category'],
            'products': data['products'],
            'count': data['count'],
          },
          'timestamp': DateTime.now().toIso8601String(),
        };
      } else {
        return {
          'status': 'error',
          'message': 'Failed to get products',
          'error': data['error'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get products by category',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to get deal of the day products
  static Future<Map<String, dynamic>> getDealsOfTheDay() async {
    try {
      final homeData = await _productService.getHomeScreenData();
      final deals = homeData['data']['deals_of_the_day'] ?? [];

      return {
        'status': 'success',
        'message': 'Deals of the day retrieved successfully',
        'data': {'deals': deals, 'count': deals.length},
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get deals of the day',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to get featured products
  static Future<Map<String, dynamic>> getFeaturedProducts() async {
    try {
      final homeData = await _productService.getHomeScreenData();
      final featured = homeData['data']['featured_products'] ?? [];

      return {
        'status': 'success',
        'message': 'Featured products retrieved successfully',
        'data': {'products': featured, 'count': featured.length},
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get featured products',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to get all products
  static Future<Map<String, dynamic>> getAllProducts({
    int? limit,
    String? category,
  }) async {
    try {
      Map<String, dynamic> data;

      if (category != null) {
        data = await _productService.getProductsByCategory(category);
      } else {
        final homeData = await _productService.getHomeScreenData();
        data = {
          'success': true,
          'products': homeData['data']['all_products'] ?? [],
        };
      }

      if (data['success']) {
        List<dynamic> products = data['products'] ?? [];

        // Apply limit if specified
        if (limit != null && limit > 0) {
          products = products.take(limit).toList();
        }

        return {
          'status': 'success',
          'message': 'Products retrieved successfully',
          'data': {
            'products': products,
            'count': products.length,
            'filters': {'category': category, 'limit': limit},
          },
          'timestamp': DateTime.now().toIso8601String(),
        };
      } else {
        return {
          'status': 'error',
          'message': 'Failed to get products',
          'error': data['error'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get all products',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to get single product details
  static Future<Map<String, dynamic>> getProductDetails(
    String productId,
  ) async {
    try {
      final data = await _productService.getProductDetails(productId);

      if (data['success']) {
        // Update view count
        await _productService.updateProductView(productId);

        return {
          'status': 'success',
          'message': 'Product details retrieved successfully',
          'data': data['product'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      } else {
        return {
          'status': 'error',
          'message': 'Product not found',
          'error': data['error'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get product details',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to search products
  static Future<Map<String, dynamic>> searchProducts(String query) async {
    try {
      if (query.isEmpty) {
        return {
          'status': 'error',
          'message': 'Search query cannot be empty',
          'timestamp': DateTime.now().toIso8601String(),
        };
      }

      final data = await _productService.searchProducts(query);

      if (data['success']) {
        return {
          'status': 'success',
          'message': 'Search completed successfully',
          'data': {
            'query': data['query'],
            'results': data['results'],
            'count': data['count'],
          },
          'timestamp': DateTime.now().toIso8601String(),
        };
      } else {
        return {
          'status': 'error',
          'message': 'Search failed',
          'error': data['error'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to search products',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to get app configuration
  static Future<Map<String, dynamic>> getAppConfig() async {
    try {
      final data = await _productService.getAppConfig();

      if (data['success']) {
        return {
          'status': 'success',
          'message': 'App configuration retrieved successfully',
          'data': data['config'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      } else {
        return {
          'status': 'error',
          'message': 'Failed to get app configuration',
          'error': data['error'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to get app configuration',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// API endpoint to sync product data
  static Future<Map<String, dynamic>> syncProduct(String productId) async {
    try {
      final data = await _productService.syncProduct(productId);

      if (data['success']) {
        return {
          'status': 'success',
          'message': 'Product synced successfully',
          'data': data['product'],
          'synced_at': data['synced_at'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      } else {
        return {
          'status': 'error',
          'message': 'Failed to sync product',
          'error': data['error'],
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to sync product',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Health check endpoint
  static Future<Map<String, dynamic>> healthCheck() async {
    try {
      final firestore = FirebaseFirestore.instance;

      // Test Firestore connection
      await firestore.collection('products').limit(1).get();

      return {
        'status': 'success',
        'message': 'API is healthy',
        'data': {
          'service': 'DailyMilk Admin API',
          'version': '1.0.0',
          'firestore': 'connected',
          'uptime': DateTime.now().toIso8601String(),
        },
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'API health check failed',
        'data': {
          'service': 'DailyMilk Admin API',
          'version': '1.0.0',
          'firestore': 'disconnected',
          'error': e.toString(),
        },
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Get API endpoints list
  static Map<String, dynamic> getEndpointsList() {
    return {
      'status': 'success',
      'message': 'Available API endpoints',
      'data': {
        'endpoints': [
          {
            'path': '/api/home',
            'method': 'GET',
            'description':
                'Get home screen data with categories, deals, and featured products',
          },
          {
            'path': '/api/categories',
            'method': 'GET',
            'description': 'Get all categories with their products',
          },
          {
            'path': '/api/categories/{categoryName}/products',
            'method': 'GET',
            'description': 'Get products by category',
          },
          {
            'path': '/api/deals',
            'method': 'GET',
            'description': 'Get deal of the day products',
          },
          {
            'path': '/api/products',
            'method': 'GET',
            'description':
                'Get all products (supports limit and category filters)',
          },
          {
            'path': '/api/products/{productId}',
            'method': 'GET',
            'description': 'Get single product details',
          },
          {
            'path': '/api/search',
            'method': 'GET',
            'description': 'Search products by query',
            'parameters': ['q (query string)'],
          },
          {
            'path': '/api/config',
            'method': 'GET',
            'description': 'Get app configuration',
          },
          {
            'path': '/api/sync/{productId}',
            'method': 'POST',
            'description': 'Sync specific product data',
          },
          {
            'path': '/api/health',
            'method': 'GET',
            'description': 'API health check',
          },
        ],
      },
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}

/// API Response Helper Class
class ApiResponse {
  static Map<String, dynamic> success({
    required String message,
    required dynamic data,
    Map<String, dynamic>? meta,
  }) {
    return {
      'status': 'success',
      'message': message,
      'data': data,
      if (meta != null) 'meta': meta,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  static Map<String, dynamic> error({
    required String message,
    String? error,
    int? statusCode,
  }) {
    return {
      'status': 'error',
      'message': message,
      if (error != null) 'error': error,
      if (statusCode != null) 'status_code': statusCode,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  static Map<String, dynamic> notFound(String resource) {
    return error(message: '$resource not found', statusCode: 404);
  }

  static Map<String, dynamic> badRequest(String message) {
    return error(message: message, statusCode: 400);
  }

  static Map<String, dynamic> internalError(String error) {
    return ApiResponse.error(
      message: 'Internal server error',
      error: error,
      statusCode: 500,
    );
  }
}
