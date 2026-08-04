import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '/webservice/apiservice.dart';

class AllPayment extends StatefulWidget {
  const AllPayment({
    super.key,
    required this.payType,
    this.itemId,
    this.price,
    this.coin,
    this.itemTitle,
    this.typeId,
    this.videoType,
    this.productPackage,
  });

  final String payType;
  final String? itemId;
  final String? price;
  final String? coin;
  final String? itemTitle;
  final String? typeId;
  final String? videoType;
  final String? productPackage;

  @override
  State<AllPayment> createState() => _AllPaymentState();
}

class _AllPaymentState extends State<AllPayment> {
  static const Duration _storeTimeout = Duration(seconds: 20);

  final InAppPurchase _iap = InAppPurchase.instance;
  final ApiService _api = ApiService();

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  ProductDetails? _product;
  bool _loading = true;
  bool _purchasing = false;
  bool _crediting = false;
  String? _error;

  String get _productId => (widget.productPackage ?? '').trim();
  String get _storeName => Platform.isIOS ? 'App Store' : 'Google Play';

  @override
  void initState() {
    super.initState();
    _purchaseSubscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _purchasing = false;
          _crediting = false;
          _error = '$_storeName billing error: $error';
        });
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProduct());
  }

  Future<void> _loadProduct() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _product = null;
      _error = null;
    });

    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      setState(() {
        _loading = false;
        _error = 'In-app purchases are available only in the Android and iOS apps.';
      });
      return;
    }

    if (_productId.isEmpty || _productId.toLowerCase() == 'null') {
      setState(() {
        _loading = false;
        _error = 'This package has no $_storeName product ID. Add it under Admin → Monetization → Coins Packages.';
      });
      return;
    }

    try {
      final available = await _iap.isAvailable().timeout(_storeTimeout);
      if (!available) {
        throw StateError('$_storeName billing is unavailable. Install the app from $_storeName and sign in to a tester account.');
      }

      final response = await _iap
          .queryProductDetails({_productId})
          .timeout(_storeTimeout);

      if (response.error != null) {
        throw StateError(response.error!.message);
      }
      if (response.notFoundIDs.contains(_productId) || response.productDetails.isEmpty) {
        throw StateError(
          'Product "$_productId" was not found. The ID in Admin → Monetization → Coins Packages must exactly match an active in-app product in $_storeName.',
        );
      }

      ProductDetails? product;
      for (final item in response.productDetails) {
        if (item.id == _productId) {
          product = item;
          break;
        }
      }
      product ??= response.productDetails.first;

      if (!mounted) return;
      setState(() {
        _product = product;
        _loading = false;
        _error = null;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$_storeName did not respond. Check your internet connection, confirm the app was installed from the store, then try again.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Bad state: ', '');
      });
    }
  }

  Future<void> _startPurchase() async {
    final product = _product;
    if (product == null || _purchasing || _crediting) return;

    setState(() {
      _purchasing = true;
      _error = null;
    });

    try {
      final started = await _iap.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
        autoConsume: true,
      );
      if (!started && mounted) {
        setState(() {
          _purchasing = false;
          _error = '$_storeName could not open the payment sheet. Please try again.';
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _purchasing = false;
        _error = error.toString().replaceFirst('PlatformException', 'Store error');
      });
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != _productId) continue;

      try {
        switch (purchase.status) {
          case PurchaseStatus.pending:
            if (mounted) {
              setState(() {
                _purchasing = true;
                _error = 'Your payment is pending confirmation from $_storeName.';
              });
            }
            break;
          case PurchaseStatus.error:
            if (mounted) {
              setState(() {
                _purchasing = false;
                _crediting = false;
                _error = purchase.error?.message ?? 'Purchase failed.';
              });
            }
            break;
          case PurchaseStatus.canceled:
            if (mounted) {
              setState(() {
                _purchasing = false;
                _crediting = false;
                _error = 'Purchase cancelled.';
              });
            }
            break;
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            await _deliverPurchase(purchase);
            break;
        }
      } finally {
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
      }
    }
  }

  Future<void> _deliverPurchase(PurchaseDetails purchase) async {
    if (_crediting) return;

    final transactionId = (purchase.purchaseID?.trim().isNotEmpty ?? false)
        ? purchase.purchaseID!.trim()
        : purchase.verificationData.serverVerificationData.trim();

    if (transactionId.isEmpty) {
      if (mounted) {
        setState(() {
          _purchasing = false;
          _error = 'The store completed the payment but returned no transaction reference.';
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _crediting = true;
        _purchasing = false;
        _error = null;
      });
    }

    try {
      final result = await _api.addCoinTransaction(
        widget.coin ?? '0',
        widget.price ?? _product?.rawPrice.toString() ?? '0',
        '$_storeName in-app purchase: ${purchase.productID}',
        widget.itemId ?? '0',
        '${Platform.isIOS ? 'ios' : 'android'}:$transactionId',
      );

      if (result.status != 200) {
        throw StateError(result.message ?? 'The purchase was not credited.');
      }

      if (!mounted) return;
      setState(() => _crediting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Purchase completed successfully.')),
      );
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _crediting = false;
        _error = 'Payment succeeded, but the coins could not be added: ${error.toString().replaceFirst('Bad state: ', '')}';
      });
    }
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.itemTitle?.trim().isNotEmpty == true
        ? widget.itemTitle!.trim()
        : '${widget.coin ?? ''} Coins';
    final busy = _purchasing || _crediting;

    return Scaffold(
      appBar: AppBar(title: const Text('In-App Purchase')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Platform.isIOS ? Icons.apple : Icons.shop_rounded, size: 58),
                const SizedBox(height: 16),
                Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  _product?.price ?? (widget.price?.isNotEmpty == true ? widget.price! : ''),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 18),
                if (_loading) ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text('Connecting to $_storeName…'),
                ] else ...[
                  Text('Tap Purchase to open the secure $_storeName payment sheet.', textAlign: TextAlign.center),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _product == null || busy ? null : _startPurchase,
                      child: busy
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                                const SizedBox(width: 10),
                                Text(_crediting ? 'Adding coins…' : 'Waiting for payment…'),
                              ],
                            )
                          : Text('Purchase ${_product?.price ?? ''}'.trim()),
                    ),
                  ),
                  if (_product == null) ...[
                    const SizedBox(height: 8),
                    TextButton(onPressed: _loadProduct, child: const Text('Try again')),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
