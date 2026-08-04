import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '/model/coinpackagemodel.dart' as coin_model;
import '/pages/transactionlist.dart';
import '/provider/walletprovider.dart';
import '/subscription/allpayment.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';

class Wallet extends StatefulWidget {
  const Wallet({super.key});

  @override
  State<Wallet> createState() => _WalletState();
}

class _WalletState extends State<Wallet> with WidgetsBindingObserver {
  late WalletProvider walletProvider;
  final ApiService _apiService = ApiService();

  bool _openingCoinStore = false;
  bool _openingPayout = false;
  bool _refreshOnResume = false;
  int? _selectedPackageIndex;

  @override
  void initState() {
    super.initState();
    walletProvider = Provider.of<WalletProvider>(context, listen: false);
    WidgetsBinding.instance.addObserver(this);
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    await Future.wait([
      walletProvider.getprofile(Constant.userID),
      walletProvider.getCoinPackage(),
    ]);
    if (!mounted) return;
    final packages = walletProvider.coinPackageModel.result ?? const [];
    if (packages.isNotEmpty && _selectedPackageIndex == null) {
      setState(() => _selectedPackageIndex = 0);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _refreshOnResume) {
      _refreshOnResume = false;
      walletProvider.refreshWallet(force: true);
      walletProvider.refreshPurchaseHistory();
      _loadWallet();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _launchCoinsLink() async {
    if (_openingCoinStore) return;
    setState(() => _openingCoinStore = true);
    try {
      final loginUrl = await _apiService.createCoinWebLoginUrl();
      final opened = await launchUrl(
        Uri.parse(loginUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw StateError('Could not open the custom coin store.');
      _refreshOnResume = true;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _openingCoinStore = false);
    }
  }

  Future<void> _launchPayoutLink() async {
    if (_openingPayout) return;
    if (!Utils.checkLoginUser(context)) return;

    setState(() => _openingPayout = true);
    try {
      final loginUrl = await _apiService.createPayoutWebLoginUrl();
      final opened = await launchUrl(
        Uri.parse(loginUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw StateError('Could not open the payout website.');
      _refreshOnResume = true;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _openingPayout = false);
    }
  }

  coin_model.Result? get _selectedPackage {
    final packages = walletProvider.coinPackageModel.result ?? const [];
    final index = _selectedPackageIndex;
    if (index == null || index < 0 || index >= packages.length) return null;
    return packages[index];
  }

  String _productIdFor(coin_model.Result package) {
    if (kIsWeb) return package.webProductPackage?.trim() ?? '';
    if (Platform.isIOS) return package.iosProductPackage?.trim() ?? '';
    return package.androidProductPackage?.trim() ?? '';
  }

  Future<void> _purchaseSelectedPackage() async {
    final package = _selectedPackage;
    if (package == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a coin package first.')),
      );
      return;
    }
    if (!Utils.checkLoginUser(context)) return;

    final productId = _productIdFor(package);
    if (productId.isEmpty || productId.toLowerCase() == 'null') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This package has no store product ID. Configure it under Admin → Monetization → Coins Packages.',
          ),
        ),
      );
      return;
    }

    final purchased = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AllPayment(
          payType: 'coin',
          itemId: package.id?.toString(),
          price: package.price?.toString(),
          coin: package.coin?.toString(),
          itemTitle: package.name?.toString(),
          typeId: '',
          videoType: '',
          productPackage: productId,
        ),
      ),
    );

    if (purchased == true && mounted) {
      await walletProvider.refreshWallet(force: true);
      await walletProvider.getprofile(Constant.userID);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF5F5F5),
        surfaceTintColor: transparent,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFFF5F5F5),
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
        ),
        title: const Text(
          'Get Coins',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Purchase history',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TranscationList(type: 'coin_type'),
              ),
            ),
            icon: const Icon(Icons.receipt_long_outlined, color: Colors.black),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Consumer<WalletProvider>(
        builder: (context, provider, child) {
          return SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadWallet,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      children: [
                        _balanceCard(provider),
                        const SizedBox(height: 12),
                        _exchangeCard(),
                        const SizedBox(height: 18),
                        _rechargeSection(provider),
                      ],
                    ),
                  ),
                ),
                _bottomPurchaseArea(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _balanceCard(WalletProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Coin balance',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Image.asset(
                'assets/images/ic_coin.png',
                width: 42,
                height: 42,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/noto_coin.png',
                  width: 42,
                  height: 42,
                ),
              ),
              const SizedBox(width: 10),
              if (provider.loading)
                Container(
                  width: 100,
                  height: 35,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEDED),
                    borderRadius: BorderRadius.circular(8),
                  ),
                )
              else
                Text(
                  provider.walletBalance.toString(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 42,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _exchangeCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _openingPayout ? null : _launchPayoutLink,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorPrimary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.currency_exchange_rounded,
                  color: colorPrimary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Exchange',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (_openingPayout)
                const SizedBox(
                  width: 21,
                  height: 21,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              else
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: Color(0xFF9A9A9A),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rechargeSection(WalletProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recharge',
            style: TextStyle(
              color: Colors.black,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          if (provider.coinLoading)
            _packageLoadingGrid()
          else if ((provider.coinPackageModel.result ?? const []).isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No coin packages are available.',
                  style: TextStyle(color: Color(0xFF777777)),
                ),
              ),
            )
          else
            _packageGrid(provider.coinPackageModel.result!),
        ],
      ),
    );
  }

  Widget _packageGrid(List<coin_model.Result> packages) {
    final itemCount = packages.length + 1;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.04,
      ),
      itemBuilder: (context, index) {
        if (index == packages.length) return _customPackageTile();
        return _coinPackageTile(packages[index], index);
      },
    );
  }

  Widget _coinPackageTile(coin_model.Result package, int index) {
    final selected = _selectedPackageIndex == index;
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: () => setState(() => _selectedPackageIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF9E3) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? colorPrimary : Colors.transparent,
            width: selected ? 1.7 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/ic_coin.png',
                    width: 22,
                    height: 22,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.monetization_on_rounded,
                      size: 22,
                      color: colorPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatNumber(package.coin ?? 0),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${Constant.currencySymbol}${_formatPrice(package.price)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF777777),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _customPackageTile() {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: _openingCoinStore ? null : _launchCoinsLink,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Center(
          child: _openingCoinStore
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Custom',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Larger amounts\nsupported',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF777777),
                        fontSize: 13,
                        height: 1.18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _packageLoadingGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.04,
      ),
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    );
  }

  Widget _bottomPurchaseArea(WalletProvider provider) {
    final package = _selectedPackage;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        14 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE8E8E8))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            package == null
                ? 'Select a package to continue.'
                : 'By tapping “Recharge”, you agree to purchase ${_formatNumber(package.coin ?? 0)} coins through your app store payment method.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF666666),
              fontSize: 12.5,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: provider.coinLoading || package == null
                  ? null
                  : _purchaseSelectedPackage,
              style: FilledButton.styleFrom(
                backgroundColor: colorPrimary,
                foregroundColor: Colors.black,
                disabledBackgroundColor: const Color(0xFFE4E4E4),
                disabledForegroundColor: const Color(0xFF999999),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: const Text(
                'Recharge',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int value) {
    final text = value.toString();
    return text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  String _formatPrice(int? value) {
    if (value == null) return '0.00';
    return value.toStringAsFixed(2);
  }
}
