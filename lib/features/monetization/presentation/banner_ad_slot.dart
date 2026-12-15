import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../app/app_scope.dart';
import '../../../core/monetization/ads_bootstrap.dart';
import '../../../core/monetization/entitlement_service.dart';
import '../../../core/monetization/monetization_config.dart';

/// Non-intrusive banner for free-tier list screens. Hides itself on failure/Pro.
class BannerAdSlot extends StatelessWidget {
  const BannerAdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    final entitlements = AppScope.of(context).entitlements;
    if (entitlements == null) {
      return const SizedBox.shrink();
    }
    return ListenableBuilder(
      listenable: entitlements,
      builder: (context, _) {
        if (!entitlements.showAds) {
          return const SizedBox.shrink();
        }
        return _BannerAdHost(entitlements: entitlements);
      },
    );
  }
}

class _BannerAdHost extends StatefulWidget {
  const _BannerAdHost({required this.entitlements});

  final EntitlementService entitlements;

  @override
  State<_BannerAdHost> createState() => _BannerAdHostState();
}

class _BannerAdHostState extends State<_BannerAdHost> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    AdsBootstrap.ready.addListener(_onAdsReady);
    AdsBootstrap.start();
    _ensureLoaded();
  }

  @override
  void didUpdateWidget(covariant _BannerAdHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.entitlements.showAds) {
      _disposeAd();
    } else {
      _ensureLoaded();
    }
  }

  void _onAdsReady() {
    if (AdsBootstrap.ready.value) {
      _ensureLoaded();
    }
  }

  void _ensureLoaded() {
    if (_ad != null || _loading || kIsWeb || !Platform.isAndroid) return;
    if (!AdsBootstrap.ready.value) {
      // AdMob still warming up after launch — retry when ready.
      return;
    }
    _loading = true;
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: MonetizationConfig.admobAndroidBannerUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad = ad as BannerAd;
            _loaded = true;
            _loading = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _loading = false;
          if (mounted) {
            setState(() {
              _ad = null;
              _loaded = false;
            });
          }
        },
      ),
    );
    ad.load();
  }

  void _disposeAd() {
    _ad?.dispose();
    _ad = null;
    _loaded = false;
    _loading = false;
  }

  @override
  void dispose() {
    AdsBootstrap.ready.removeListener(_onAdsReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      top: false,
      child: RepaintBoundary(
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          child: SizedBox(
            width: _ad!.size.width.toDouble(),
            height: _ad!.size.height.toDouble(),
            child: AdWidget(ad: _ad!),
          ),
        ),
      ),
    );
  }
}
