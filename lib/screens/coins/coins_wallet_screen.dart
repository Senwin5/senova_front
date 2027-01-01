import 'package:flutter/material.dart';

import 'coins_store_screen.dart';

class CoinsWalletScreen extends StatefulWidget {
  final int currentCoins;

  const CoinsWalletScreen({super.key, this.currentCoins = 250});

  @override
  State<CoinsWalletScreen> createState() => _CoinsWalletScreenState();
}

class _CoinsWalletScreenState extends State<CoinsWalletScreen> {
  static const Color senovaPurple = Color(0xFF5420A8);
  static const Color senovaDark = Color(0xFF240052);
  static const Color senovaBackground = Color(0xFFF8F5FC);

  String selectedFilter = 'All';

  // Sample transactions. These will later come from your Django backend.
  final List<WalletTransaction> transactions = [
    WalletTransaction(
      title: 'Welcome Bonus',
      description: 'Welcome to SENOVA',
      amount: 250,
      date: 'Today',
      type: TransactionType.earned,
      icon: Icons.card_giftcard_rounded,
    ),
    WalletTransaction(
      title: 'Sent a Gift',
      description: 'Gift sent to Sophia',
      amount: -20,
      date: 'Yesterday',
      type: TransactionType.spent,
      icon: Icons.card_giftcard_rounded,
    ),
    WalletTransaction(
      title: 'Coin Purchase',
      description: 'Premium coin package',
      amount: 1200,
      date: '12 Dec 2026',
      type: TransactionType.earned,
      icon: Icons.shopping_bag_outlined,
    ),
    WalletTransaction(
      title: 'Profile Boost',
      description: 'Boosted your profile',
      amount: -50,
      date: '10 Dec 2026',
      type: TransactionType.spent,
      icon: Icons.rocket_launch_rounded,
    ),
  ];

  List<WalletTransaction> get filteredTransactions {
    if (selectedFilter == 'Earned') {
      return transactions
          .where((transaction) => transaction.amount > 0)
          .toList();
    }

    if (selectedFilter == 'Spent') {
      return transactions
          .where((transaction) => transaction.amount < 0)
          .toList();
    }

    return transactions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,
      appBar: AppBar(
        backgroundColor: senovaBackground,
        elevation: 0,
        centerTitle: true,
        foregroundColor: senovaDark,
        title: const Text(
          'My Wallet',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            _buildBalanceCard(),
            const SizedBox(height: 25),
            _buildQuickActions(),
            const SizedBox(height: 28),
            _buildSectionHeading('Transaction History'),
            const SizedBox(height: 14),
            _buildFilters(),
            const SizedBox(height: 15),
            _buildTransactionList(),
            const SizedBox(height: 28),
            _buildHowCoinsWork(),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [senovaPurple, senovaDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: senovaPurple.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AVAILABLE BALANCE',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white70,
                size: 25,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: Colors.amber,
                size: 42,
              ),
              const SizedBox(width: 12),
              Text(
                widget.currentCoins.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Text(
            'SENOVA Coins',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 25),
          const Divider(color: Colors.white30),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.shield_outlined, color: Colors.white70, size: 17),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your coins are stored securely in your wallet.',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _quickAction(
            icon: Icons.add_circle_outline_rounded,
            title: 'Buy Coins',
            subtitle: 'Get more coins',
            onTap: _openCoinStore,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickAction(
            icon: Icons.history_rounded,
            title: 'History',
            subtitle: 'View transactions',
            onTap: () {
              setState(() {
                selectedFilter = 'All';
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFF1ECF9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: senovaPurple),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: senovaDark,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: senovaDark,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildFilters() {
    const filters = ['All', 'Earned', 'Spent'];

    return Row(
      children: filters.map((filter) {
        final isSelected = selectedFilter == filter;

        return Padding(
          padding: const EdgeInsets.only(right: 9),
          child: ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (_) {
              setState(() {
                selectedFilter = filter;
              });
            },
            selectedColor: senovaPurple,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : senovaDark,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: isSelected ? senovaPurple : Colors.grey.shade200,
            ),
            showCheckmark: false,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTransactionList() {
    if (filteredTransactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: const Column(
          children: [
            Icon(Icons.receipt_long_outlined, color: Colors.grey, size: 40),
            SizedBox(height: 10),
            Text(
              'No transactions found',
              style: TextStyle(color: senovaDark, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: filteredTransactions.map((transaction) {
            final isEarned = transaction.amount > 0;

            return Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 7,
                  ),
                  leading: Container(
                    height: 43,
                    width: 43,
                    decoration: BoxDecoration(
                      color: isEarned
                          ? const Color(0xFFE8F7EE)
                          : const Color(0xFFFFEEEE),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      transaction.icon,
                      color: isEarned
                          ? Colors.green.shade600
                          : Colors.red.shade400,
                    ),
                  ),
                  title: Text(
                    transaction.title,
                    style: const TextStyle(
                      color: senovaDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 3),
                      Text(
                        transaction.description,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        transaction.date,
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  trailing: Text(
                    '${isEarned ? '+' : ''}${transaction.amount}',
                    style: TextStyle(
                      color: isEarned
                          ? Colors.green.shade600
                          : Colors.red.shade400,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (transaction != filteredTransactions.last)
                  Divider(height: 1, indent: 70, color: Colors.grey.shade100),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildHowCoinsWork() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE6F8),
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: senovaPurple),
              SizedBox(width: 9),
              Text(
                'How to use your coins',
                style: TextStyle(
                  color: senovaDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          SizedBox(height: 13),
          _CoinUsageItem(
            icon: Icons.card_giftcard_rounded,
            text: 'Send virtual gifts to people you like.',
          ),
          SizedBox(height: 9),
          _CoinUsageItem(
            icon: Icons.rocket_launch_rounded,
            text: 'Boost your profile and get noticed.',
          ),
          SizedBox(height: 9),
          _CoinUsageItem(
            icon: Icons.favorite_rounded,
            text: 'Unlock special dating experiences.',
          ),
        ],
      ),
    );
  }

  void _openCoinStore() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CoinsStoreScreen(currentCoins: widget.currentCoins),
      ),
    );
  }
}

enum TransactionType { earned, spent }

class WalletTransaction {
  final String title;
  final String description;
  final int amount;
  final String date;
  final TransactionType type;
  final IconData icon;

  const WalletTransaction({
    required this.title,
    required this.description,
    required this.amount,
    required this.date,
    required this.type,
    required this.icon,
  });
}

class _CoinUsageItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CoinUsageItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Color(0xFF5420A8), size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF240052), fontSize: 12),
          ),
        ),
      ],
    );
  }
}
