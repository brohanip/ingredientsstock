import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'premium_service.dart';

class AdHelper {
  // Interstitial Ad Unit ID
  static const String interstitialAdUnitId = 'ca-app-pub-6080142828978604/1909904114';
  
  // Test Ad Unit ID (untuk testing, gunakan ini saat development)
  // static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  
  static InterstitialAd? _interstitialAd;
  static bool _isAdReady = false;

  // Load interstitial ad
  static void loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isAdReady = true;
          
          // Set full screen content callback
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              ad.dispose();
              _interstitialAd = null;
              _isAdReady = false;
              // Load next ad
              loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              ad.dispose();
              _interstitialAd = null;
              _isAdReady = false;
              // Load next ad
              loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          _isAdReady = false;
          // Retry loading after a delay
          Future.delayed(const Duration(seconds: 5), () {
            loadInterstitialAd();
          });
        },
      ),
    );
  }

  // Show interstitial ad (only if not premium)
  static Future<void> showInterstitialAd() async {
    // Check if user is premium
    final isPremium = await PremiumService.isPremium();
    if (isPremium) {
      return; // Don't show ads for premium users
    }
    
    // Jika iklan sudah ready, langsung show
    if (_isAdReady && _interstitialAd != null) {
      _interstitialAd!.show();
      return;
    }
    
    // Jika iklan belum ready, load dulu lalu show
    // (Ini untuk memastikan iklan selalu muncul)
    if (!_isAdReady) {
      // Load iklan baru
      loadInterstitialAd();
      
      // Tunggu maksimal 3 detik untuk iklan ready
      int attempts = 0;
      while (!_isAdReady && attempts < 30) {
        await Future.delayed(const Duration(milliseconds: 100));
        attempts++;
      }
      
      // Jika sudah ready, show iklan
      if (_isAdReady && _interstitialAd != null) {
        _interstitialAd!.show();
      }
    }
  }

  // Check if ad is ready
  static bool get isAdReady => _isAdReady;
}

