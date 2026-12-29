
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'payment_method_screen.dart';

const Color senovaPurple = Color(0xFF5420A8);
const Color senovaDark = Color(0xFF240052);
const Color senovaBackground = Color(0xFFF8F5FC);

class CoinsStoreScreen extends StatefulWidget {
  final int currentCoins;
  final Function(CoinPackage package)? onContinue;

  const CoinsStoreScreen({
    super.key,
    this.currentCoins = 250,
    this.onContinue,
  });

  @override
  State<CoinsStoreScreen> createState() => _CoinsStoreScreenState();
}

class _CoinsStoreScreenState extends State<CoinsStoreScreen> {
  int selectedIndex = 1;

  final List<CoinPackage> packages = [
    CoinPackage(
      coins: 100,
      price: 1500,
      title: 'Starter',
      description: 'A little spark to get started',
      icon: Icons.favorite_rounded,
    ),
    CoinPackage(
      coins: 500,
      price: 6500,
      title: 'Popular',
      description: 'More ways to connect',
      icon: Icons.favorite_rounded,
      bonus: 50,
      popular: true,
    ),
    CoinPackage(
      coins: 1200,
      price: 14000,
      title: 'Premium',
      description: 'For meaningful connections',
      icon: Icons.diamond_rounded,
      bonus: 200,
    ),
    CoinPackage(
      coins: 2500,
      price: 27000,
      title: 'Ultimate',
      description: 'Enjoy more of SENOVA',
      icon: Icons.workspace_premium_rounded,
      bonus: 500,
    ),
  ];

  String formatPrice(int amount) {
    return '₦${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}';
  }

  void continueToPayment() {
  final selectedPackage = packages[selectedIndex];

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PaymentMethodScreen(
        package: selectedPackage,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final selectedPackage = packages[selectedIndex];

    return Scaffold(
      backgroundColor: senovaBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWalletCard(),
                    const SizedBox(height: 28),
                    const Text(
                      'Get more coins',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: senovaDark,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Choose a coin package and keep the connections going.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildPackageGrid(),
                    const SizedBox(height: 22),
                    _buildSelectedSummary(selectedPackage),
                    const SizedBox(height: 18),
                    _buildBenefits(),
                    const SizedBox(height: 18),
                    _buildPaymentNote(),
                  ],
                ),
              ),
            ),
            _buildBottomButton(selectedPackage),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: senovaDark,
                size: 18,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'Coins Store',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: senovaDark,
              ),
            ),
          ),
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: senovaDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF702FD0), Color(0xFF35106E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: senovaPurple.withOpacity(0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -20,
            child: Icon(
              Icons.monetization_on_rounded,
              size: 120,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white70,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'YOUR COIN BALANCE',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFFD76A),
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${widget.currentCoins}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Coins',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Your next connection could be one coin away.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPackageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: packages.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 13,
        crossAxisSpacing: 13,
        childAspectRatio: 0.88,
      ),
      itemBuilder: (context, index) {
        final package = packages[index];
        final isSelected = selectedIndex == index;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedIndex = index;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? senovaPurple : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0E7FC),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        package.icon,
                        color: senovaPurple,
                        size: 23,
                      ),
                    ),
                    if (package.popular)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0D4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'POPULAR',
                          style: TextStyle(
                            color: Color(0xFFAA6B00),
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      )
                    else
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: isSelected
                            ? senovaPurple
                            : Colors.black26,
                        size: 20,
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  package.title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFFFB928),
                      size: 23,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${package.totalCoins}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: senovaDark,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                if (package.bonus > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    '+${package.bonus} bonus coins',
                    style: const TextStyle(
                      color: Color(0xFF269B65),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  formatPrice(package.price),
                  style: const TextStyle(
                    color: senovaPurple,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectedSummary(CoinPackage package) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFEFE6FA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: senovaPurple,
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selected package',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${package.totalCoins} coins · ${package.title}',
                  style: const TextStyle(
                    color: senovaDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatPrice(package.price),
            style: const TextStyle(
              color: senovaPurple,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefits() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Enjoy more with SENOVA coins',
          style: TextStyle(
            color: senovaDark,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        _benefitRow(
          Icons.favorite_rounded,
          'Send more likes',
          'Show someone you are interested.',
        ),
        _benefitRow(
          Icons.card_giftcard_rounded,
          'Send virtual gifts',
          'Make someone feel special.',
        ),
        _benefitRow(
          Icons.bolt_rounded,
          'Unlock premium interactions',
          'Enjoy more ways to connect.',
        ),
      ],
    );
  }

  Widget _benefitRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEFE6FA),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: senovaPurple),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: senovaDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentNote() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            color: senovaPurple,
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Payments are securely processed through the supported '
              'payment system for your device and app store.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(CoinPackage package) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: continueToPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: senovaPurple,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Continue to Payment',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward_rounded, size: 19),
              const SizedBox(width: 10),
              Text(
                formatPrice(package.price),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CoinPackage {
  final int coins;
  final int bonus;
  final int price;
  final String title;
  final String description;
  final IconData icon;
  final bool popular;

  const CoinPackage({
    required this.coins,
    required this.price,
    required this.title,
    required this.description,
    required this.icon,
    this.bonus = 0,
    this.popular = false,
  });

  int get totalCoins => coins + bonus;
}
