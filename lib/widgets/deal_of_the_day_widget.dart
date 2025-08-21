import 'package:flutter/material.dart';
import '../features/product/model/enhanced_product_model.dart';
import '../services/cart_service.dart';
import '../config/cloudinary_config.dart';
import 'custom_button.dart';

class DealOfTheDayWidget extends StatefulWidget {
  final EnhancedProductModel product;
  final VoidCallback? onAddToCart;
  final VoidCallback? onViewDetails;
  final bool showAddToCart;
  final bool isInAdminPanel;

  const DealOfTheDayWidget({
    Key? key,
    required this.product,
    this.onAddToCart,
    this.onViewDetails,
    this.showAddToCart = true,
    this.isInAdminPanel = false,
  }) : super(key: key);

  @override
  State<DealOfTheDayWidget> createState() => _DealOfTheDayWidgetState();
}

class _DealOfTheDayWidgetState extends State<DealOfTheDayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildProductImage() {
    // Get fallback image URL if original is empty or broken
    String imageUrl = widget.product.imageUrl;
    if (imageUrl.isEmpty || imageUrl.contains('dijo2oheu')) {
      imageUrl = CloudinaryConfig.getFallbackImageUrl(
        widget.product.name, 
        widget.product.category, 
        widget.product.hashCode
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.grey[100],
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        print('🖼️ Deal image load error for ${widget.product.name}: $error');
        print('🔗 URL: $imageUrl');
        
        // Try fallback image
        final fallbackUrl = CloudinaryConfig.getDemoImageUrl(widget.product.hashCode);
        return Image.network(
          fallbackUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: Colors.grey[100],
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[100],
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image,
                    color: Colors.grey[400],
                    size: 32,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Image Error',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _handleAddToCart() async {
    // Validate product availability
    if (!widget.product.isAvailable) {
      _showMessage('This product is currently out of stock');
      return;
    }

    // Check if product has valid price
    if (widget.product.effectivePrice <= 0) {
      _showMessage('Invalid product price');
      return;
    }

    setState(() => _isLoading = true);

    try {
      print('🛒 Adding ${widget.product.name} to cart...');
      
      final cartService = CartService();
      
      // Add enhanced product information to cart
      final success = await cartService.addToCart(widget.product);

      if (success) {
        // Log successful cart addition for analytics
        await _logCartAddition();
        
        // Call the callback if provided
        if (widget.onAddToCart != null) {
          widget.onAddToCart!();
        }
        
        // Show success message with product details
        final priceText = widget.product.isOnSale 
          ? '${widget.product.formattedPrice} (was ${widget.product.formattedOriginalPrice})'
          : widget.product.formattedPrice;
          
        _showMessage(
          '✅ ${widget.product.name} added to cart for $priceText!', 
          isSuccess: true
        );
        
        print('✅ Successfully added ${widget.product.name} to cart');
      } else {
        _showMessage('Could not add to cart. Please check stock availability.');
        print('❌ Failed to add ${widget.product.name} to cart - service returned false');
      }
    } catch (e) {
      _showMessage('Failed to add to cart: ${e.toString()}');
      print('❌ Error adding ${widget.product.name} to cart: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Log cart addition for analytics
  Future<void> _logCartAddition() async {
    try {
      // You can expand this to log to your analytics service
      print('📊 Analytics: Product ${widget.product.id} added to cart');
      // Example: await AnalyticsService.logEvent('add_to_cart', productId: widget.product.id);
    } catch (e) {
      print('⚠️ Failed to log cart addition: $e');
    }
  }

  void _showMessage(String message, {bool isSuccess = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: _buildDealCard(),
          ),
        );
      },
    );
  }

  Widget _buildDealCard() {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B6B), Color(0xFFFFE66D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildProductInfo(),
              _buildDescription(),
              _buildPriceSection(),
              if (widget.showAddToCart) _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Colors.orange[700],
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  'Deal of the Day',
                  style: TextStyle(
                    color: Colors.orange[700],
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (widget.product.discountText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.product.discountText!,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 0,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildProductImage(),
            ),
          ),
          const SizedBox(width: 16),
          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                if (widget.product.shortDescription.isNotEmpty)
                  Text(
                    widget.product.shortDescription,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 12),
                // Tags
                if (widget.product.tags.isNotEmpty)
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: widget.product.tags.take(3).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    // Always show description section, even if empty
    final hasDescription = widget.product.description.isNotEmpty;
    final hasShortDescription = widget.product.shortDescription.isNotEmpty;
    
    if (!hasDescription && !hasShortDescription) {
      // Show a placeholder for admin users to know they can add description
      if (widget.isInAdminPanel) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.white.withOpacity(0.7), size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'No Description Available',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Add a description to make this deal more appealing to customers.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.6),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Product Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Show short description if available
          if (hasShortDescription) ...[
            Text(
              widget.product.shortDescription,
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withOpacity(0.95),
                height: 1.3,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (hasDescription) const SizedBox(height: 8),
          ],
          
          // Show full description if available
          if (hasDescription) ...[
            Text(
              widget.product.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
                height: 1.4,
              ),
              maxLines: widget.onViewDetails != null ? 3 : 5,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          
          // Show "View Details" or "Read More" button
          if (widget.onViewDetails != null) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: widget.onViewDetails,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Read More',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 12),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Current Price
          Text(
            widget.product.formattedPrice,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),

          // Original Price (if on sale)
          if (widget.product.formattedOriginalPrice != null) ...[
            Text(
              widget.product.formattedOriginalPrice!,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Save \$${widget.product.savingsAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const Spacer(),

          // Stock Status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: widget.product.isAvailable
                  ? Colors.green
                  : Colors.red.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.product.isAvailable
                  ? 'In Stock (${widget.product.stockQuantity})'
                  : 'Out of Stock',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Add to Cart Button
          Expanded(
            flex: 2,
            child: CustomButton(
              text: widget.product.isAvailable ? 'Add to Cart' : 'Out of Stock',
              onPressed: widget.product.isAvailable ? _handleAddToCart : null,
              isLoading: _isLoading,
              enabled: widget.product.isAvailable && !_isLoading,
              type: ButtonType.primary,
              backgroundColor: Colors.white,
              textColor: const Color(0xFFFF6B6B),
              icon: widget.product.isAvailable
                  ? Icons.add_shopping_cart
                  : Icons.inventory_2_outlined,
              size: ButtonSize.large,
            ),
          ),

          const SizedBox(width: 12),

          // View Details Button
          if (widget.onViewDetails != null)
            Expanded(
              flex: 1,
              child: CustomButton(
                text: 'Details',
                onPressed: widget.onViewDetails,
                type: ButtonType.outline,
                borderColor: Colors.white,
                textColor: Colors.white,
                icon: Icons.info_outline,
                size: ButtonSize.large,
              ),
            ),
        ],
      ),
    );
  }
}

// Deal of the Day List Widget for showing multiple deals
class DealOfTheDayList extends StatelessWidget {
  final List<EnhancedProductModel> deals;
  final Function(EnhancedProductModel)? onAddToCart;
  final Function(EnhancedProductModel)? onViewDetails;
  final bool showAddToCart;
  final bool isInAdminPanel;

  const DealOfTheDayList({
    Key? key,
    required this.deals,
    this.onAddToCart,
    this.onViewDetails,
    this.showAddToCart = true,
    this.isInAdminPanel = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (deals.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 16),
        SizedBox(
          height: 400,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: deals.length,
            itemBuilder: (context, index) {
              final deal = deals[index];
              return SizedBox(
                width: 350,
                child: DealOfTheDayWidget(
                  product: deal,
                  onAddToCart: onAddToCart != null
                      ? () => onAddToCart!(deal)
                      : null,
                  onViewDetails: onViewDetails != null
                      ? () => onViewDetails!(deal)
                      : null,
                  showAddToCart: showAddToCart,
                  isInAdminPanel: isInAdminPanel,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department,
            color: Colors.orange[700],
            size: 28,
          ),
          const SizedBox(width: 8),
          Text(
            'Deals of the Day',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${deals.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.local_fire_department_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Deals Available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for amazing deals!',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
