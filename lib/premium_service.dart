import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PremiumService {
  static const String _premiumKey = 'is_premium';
  static const String _premiumProductId = 'premium_remove_ads'; // Product ID di Google Play Console
  
  // Harga untuk display (akan diambil dari product details)
  static const String _premiumPrice = '30000'; // 30 ribu rupiah
  
  static final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  static StreamSubscription<List<PurchaseDetails>>? _subscription;
  static bool _isAvailable = false;
  static ProductDetails? _productDetails;

  // Initialize in-app purchase
  static Future<void> initialize() async {
    _isAvailable = await _inAppPurchase.isAvailable();
    
    if (_isAvailable) {
      // Listen to purchase updates
      _subscription = _inAppPurchase.purchaseStream.listen(
        _onPurchaseUpdate,
        onDone: () => _subscription?.cancel(),
        onError: (error) => print('Purchase stream error: $error'),
      );
      
      // Load products
      await loadProducts();
    }
  }

  // Load products from store
  static Future<void> loadProducts() async {
    if (!_isAvailable) return;
    
    final Set<String> productIds = {_premiumProductId};
    final ProductDetailsResponse response = 
        await _inAppPurchase.queryProductDetails(productIds);
    
    if (response.error != null) {
      print('Error loading products: ${response.error}');
      return;
    }
    
    if (response.productDetails.isNotEmpty) {
      _productDetails = response.productDetails.first;
    }
  }

  // Handle purchase updates
  static void _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Purchase is pending
        print('Purchase pending');
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          // Purchase failed
          print('Purchase error: ${purchaseDetails.error}');
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
                   purchaseDetails.status == PurchaseStatus.restored) {
          // Purchase successful
          _verifyPurchase(purchaseDetails);
        }
        
        // Complete the purchase
        if (purchaseDetails.pendingCompletePurchase) {
          _inAppPurchase.completePurchase(purchaseDetails);
        }
      }
    }
  }

  // Verify and activate premium
  static Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    if (purchaseDetails.productID == _premiumProductId) {
      // Verify purchase (in production, verify with your server)
      // For now, we'll trust the purchase
      await setPremium(true);
    }
  }

  // Check if user is premium
  static Future<bool> isPremium() async {
    // First check local storage
    final prefs = await SharedPreferences.getInstance();
    final localPremium = prefs.getBool(_premiumKey) ?? false;
    
    if (localPremium) return true;
    
    // If not in local storage, check active purchases
    if (_isAvailable) {
      await restorePurchases();
      return prefs.getBool(_premiumKey) ?? false;
    }
    
    return false;
  }

  // Set premium status
  static Future<bool> setPremium(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setBool(_premiumKey, value);
  }

  // Get premium price (from product details or default)
  static String getPremiumPrice() {
    if (_productDetails != null) {
      return _productDetails!.price;
    }
    return 'Rp 30.000';
  }

  // Get product details
  static ProductDetails? getProductDetails() {
    return _productDetails;
  }

  // Purchase premium
  static Future<bool> purchasePremium() async {
    if (!_isAvailable) {
      print('In-app purchase not available');
      return false;
    }

    if (_productDetails == null) {
      await loadProducts();
      if (_productDetails == null) {
        print('Product not found');
        return false;
      }
    }

    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: _productDetails!,
    );

    return await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  // Restore purchases
  static Future<bool> restorePurchases() async {
    if (!_isAvailable) return false;

    try {
      await _inAppPurchase.restorePurchases();
      // The restore will trigger _onPurchaseUpdate which will verify and activate premium
      return true;
    } catch (e) {
      print('Error restoring purchases: $e');
      return false;
    }
  }

  // Check if in-app purchase is available
  static bool get isAvailable => _isAvailable;

  // Dispose
  static void dispose() {
    _subscription?.cancel();
  }
}
