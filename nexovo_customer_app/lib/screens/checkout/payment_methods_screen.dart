import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SavedUpiAccount {
  const SavedUpiAccount({
    required this.id,
    required this.appName,
    required this.upiId,
    required this.iconAsset,
    this.isLinked = true,
  });

  final String id;
  final String appName;
  final String upiId;
  final String iconAsset;
  final bool isLinked;
}

class SavedPaymentCard {
  const SavedPaymentCard({
    required this.id,
    required this.bankName,
    required this.last4,
    required this.holderName,
    required this.expiry,
    required this.iconAsset,
  });

  final String id;
  final String bankName;
  final String last4;
  final String holderName;
  final String expiry;
  final String iconAsset;
}

class PaymentMethodsRepository {
  static final List<SavedUpiAccount> savedUpiAccounts = [
    const SavedUpiAccount(
      id: 'upi_1',
      appName: 'Google Pay',
      upiId: 'johnmathew@okhdfcbank',
      iconAsset: 'assets/icons/gpay_logo.png',
    ),
  ];

  static final List<SavedPaymentCard> savedCards = [
    const SavedPaymentCard(
      id: 'card_1',
      bankName: 'HDFC Bank Visa',
      last4: '4567',
      holderName: 'John Mathew',
      expiry: '08/28',
      iconAsset: 'assets/icons/card_hdfc.png',
    ),
    const SavedPaymentCard(
      id: 'card_2',
      bankName: 'ICICI Bank Visa',
      last4: '6575',
      holderName: 'John Mathew',
      expiry: '11/27',
      iconAsset: 'assets/icons/card_icici.png',
    ),
  ];
}

/// Combined Payment Methods hub allowing switching between Saved UPI IDs and Saved Cards.
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  final int initialTabIndex;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color accentBlue = Color(0xFF2E6396);
  static const Color screenBg = Color(0xFFF8FAFD);

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaymentMethodsScreen.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _BackCircleButton(
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  Text(
                    _tabIndex == 0 ? 'Saved UPI ID' : 'Saved Cards',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    _buildSegment(0, 'UPI IDs'),
                    _buildSegment(1, 'Saved Cards'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: _tabIndex == 0
                  ? const _SavedUpiBody()
                  : const _SavedCardsBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegment(int index, String label) {
    final selected = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? PaymentMethodsScreen.primaryBlue
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : const Color(0xFF334155),
            ),
          ),
        ),
      ),
    );
  }
}

/// Standalone Saved UPI ID screen matching Saved UPI ID.jpg - Saved UPI ID-2.jpg.
class SavedUpiScreen extends StatelessWidget {
  const SavedUpiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaymentMethodsScreen.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _BackCircleButton(
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  Text(
                    'Saved UPI ID',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(child: _SavedUpiBody()),
          ],
        ),
      ),
    );
  }
}

class _SavedUpiBody extends StatefulWidget {
  const _SavedUpiBody();

  @override
  State<_SavedUpiBody> createState() => _SavedUpiBodyState();
}

class _SavedUpiBodyState extends State<_SavedUpiBody> {
  Future<void> _confirmRemoveUpi(SavedUpiAccount account) async {
    final confirmed = await _showRemoveDialog(
      context,
      title: 'Remove this UPI ID?',
      message:
          'Are you sure you want to remove this payment method? You can add it again anytime.',
    );

    if (confirmed == true && mounted) {
      setState(() {
        PaymentMethodsRepository.savedUpiAccounts
            .removeWhere((item) => item.id == account.id);
      });
    }
  }

  Future<void> _openAddUpi() async {
    final added = await Navigator.push<SavedUpiAccount>(
      context,
      MaterialPageRoute(builder: (context) => const AddUpiScreen()),
    );
    if (added != null && mounted) {
      setState(() {
        PaymentMethodsRepository.savedUpiAccounts.add(added);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = PaymentMethodsRepository.savedUpiAccounts;

    return Column(
      children: [
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    'No saved UPI IDs yet',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 38,
                            height: 38,
                            child: Image.asset(
                              item.iconAsset,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.account_balance_wallet_outlined,
                                color: PaymentMethodsScreen.primaryBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.appName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.upiId,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                                if (item.isLinked) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFCCFBF1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Linked',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF10B981),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.check,
                                          size: 13,
                                          color: Color(0xFF10B981),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _confirmRemoveUpi(item),
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Color(0xFFEF4444),
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _openAddUpi,
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                'Add UPI ID',
                style: GoogleFonts.poppins(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: PaymentMethodsScreen.accentBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Add UPI ID flow matching Add upi id.jpg, verifying upi.jpg, and upi connected.jpg.
class AddUpiScreen extends StatefulWidget {
  const AddUpiScreen({
    super.key,
    this.verificationDelay = const Duration(milliseconds: 900),
  });

  final Duration verificationDelay;

  @override
  State<AddUpiScreen> createState() => _AddUpiScreenState();
}

enum _UpiStep { input, verifying, connected }

class _AddUpiScreenState extends State<AddUpiScreen> {
  final TextEditingController _upiController = TextEditingController();
  _UpiStep _step = _UpiStep.input;
  String _verifiedUpiId = '';

  @override
  void dispose() {
    _upiController.dispose();
    super.dispose();
  }

  Future<void> _verifyUpi() async {
    final upi = _upiController.text.trim();
    if (upi.isEmpty || !upi.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid UPI ID (e.g. name@bank)'),
        ),
      );
      return;
    }

    setState(() {
      _verifiedUpiId = upi;
      _step = _UpiStep.verifying;
    });

    await Future<void>.delayed(widget.verificationDelay);
    if (!mounted) return;
    setState(() => _step = _UpiStep.connected);
  }

  String _inferAppName(String upiId) {
    final lower = upiId.toLowerCase();
    if (lower.contains('paytm')) return 'Paytm';
    if (lower.contains('ybl') || lower.contains('ibl') || lower.contains('axl')) {
      return 'PhonePe';
    }
    return 'Google Pay';
  }

  String _inferIconAsset(String appName) {
    if (appName == 'Paytm') return 'assets/icons/paytm_logo.png';
    if (appName == 'PhonePe') return 'assets/icons/phonepe_logo.png';
    return 'assets/icons/gpay_logo.png';
  }

  void _finish() {
    final appName = _inferAppName(_verifiedUpiId);
    Navigator.pop(
      context,
      SavedUpiAccount(
        id: 'upi_${DateTime.now().millisecondsSinceEpoch}',
        appName: appName,
        upiId: _verifiedUpiId,
        iconAsset: _inferIconAsset(appName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_step == _UpiStep.verifying) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.sync_rounded,
                  size: 86,
                  color: PaymentMethodsScreen.primaryBlue,
                ),
                const SizedBox(height: 24),
                Text(
                  'Verifying',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Checking your UPI ID...',
                  style: GoogleFonts.poppins(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please wait',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_step == _UpiStep.connected) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFCCFBF1),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 38,
                        color: Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'UPI Connected Successfully',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _finish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PaymentMethodsScreen.accentBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Done',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: PaymentMethodsScreen.screenBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _BackCircleButton(
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  Text(
                    'Add UPI ID',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Enter Your UPI ID',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter your UPI ID linked to your bank account',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'UPI ID',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _upiController,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF0F172A),
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Enter your upi id',
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: const Color(0xFF94A3B8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: PaymentMethodsScreen.primaryBlue,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _verifyUpi,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PaymentMethodsScreen.accentBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Verify',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standalone Saved Cards screen matching Saved cards.jpg and Saved UPI ID-1.jpg.
class SavedCardsScreen extends StatelessWidget {
  const SavedCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaymentMethodsScreen.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _BackCircleButton(
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  Text(
                    'Saved Cards',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(child: _SavedCardsBody()),
          ],
        ),
      ),
    );
  }
}

class _SavedCardsBody extends StatefulWidget {
  const _SavedCardsBody();

  @override
  State<_SavedCardsBody> createState() => _SavedCardsBodyState();
}

class _SavedCardsBodyState extends State<_SavedCardsBody> {
  Future<void> _confirmRemoveCard(SavedPaymentCard card) async {
    final confirmed = await _showRemoveDialog(
      context,
      title: 'Remove Card',
      message:
          'Are you sure you want to remove this card from your saved payment methods?',
    );

    if (confirmed == true && mounted) {
      setState(() {
        PaymentMethodsRepository.savedCards
            .removeWhere((item) => item.id == card.id);
      });
    }
  }

  Future<void> _openAddCard() async {
    final added = await Navigator.push<SavedPaymentCard>(
      context,
      MaterialPageRoute(builder: (context) => const AddCardScreen()),
    );
    if (added != null && mounted) {
      setState(() {
        PaymentMethodsRepository.savedCards.add(added);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = PaymentMethodsRepository.savedCards;

    return Column(
      children: [
        Expanded(
          child: cards.isEmpty
              ? Center(
                  child: Text(
                    'No saved cards yet',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: List.generate(cards.length, (index) {
                        final card = cards[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: SizedBox(
                                  width: 44,
                                  height: 28,
                                  child: Image.asset(
                                    card.iconAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: PaymentMethodsScreen.primaryBlue,
                                      child: const Icon(
                                        Icons.credit_card,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      card.bankName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '**** **** **** ${card.last4}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.5,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _confirmRemoveCard(card),
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: Color(0xFFEF4444),
                                  size: 24,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _openAddCard,
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                'Add Card',
                style: GoogleFonts.poppins(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: PaymentMethodsScreen.accentBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Add Card flow matching add card.jpg and card added.jpg.
class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  bool _isAdded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _submitCard() {
    final name = _nameController.text.trim();
    final digits = _numberController.text.replaceAll(RegExp(r'\D'), '');
    final expiry = _expiryController.text.trim();
    final cvv = _cvvController.text.trim();

    if (name.isEmpty || digits.length < 4 || expiry.isEmpty || cvv.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter complete card details')),
      );
      return;
    }

    setState(() => _isAdded = true);
  }

  void _finish() {
    final digits = _numberController.text.replaceAll(RegExp(r'\D'), '');
    final last4 = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : digits.padLeft(4, '0');

    Navigator.pop(
      context,
      SavedPaymentCard(
        id: 'card_${DateTime.now().millisecondsSinceEpoch}',
        bankName: 'New Visa Card',
        last4: last4,
        holderName: _nameController.text.trim(),
        expiry: _expiryController.text.trim(),
        iconAsset: 'assets/icons/card_hdfc.png',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isAdded) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFCCFBF1),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 38,
                        color: Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Card Added Successfully',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _finish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PaymentMethodsScreen.accentBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Done',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: PaymentMethodsScreen.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _BackCircleButton(
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  Text(
                    'Add Card',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Enter Your Card Details',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter your card details',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 22),

                    _buildLabel('Card Holder Name'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _nameController,
                      hintText: 'Enter your card holder name',
                    ),
                    const SizedBox(height: 18),

                    _buildLabel('Card Number'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _numberController,
                      hintText: 'Enter your card number',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Expiry Date'),
                              const SizedBox(height: 8),
                              _buildTextField(
                                controller: _expiryController,
                                hintText: 'MM / YY',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('CVV'),
                              const SizedBox(height: 8),
                              _buildTextField(
                                controller: _cvvController,
                                hintText: '***',
                                keyboardType: TextInputType.number,
                                obscureText: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submitCard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PaymentMethodsScreen.accentBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Add Card',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF0F172A),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: const Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          fontSize: 13.5,
          color: const Color(0xFF94A3B8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: PaymentMethodsScreen.primaryBlue,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

Future<bool?> _showRemoveDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 14),
            Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                height: 1.5,
                color: const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Remove',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F172A),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'No, Back',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BackCircleButton extends StatelessWidget {
  const _BackCircleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.black12),
      ),
      child: IconButton(
        icon: const Icon(Icons.arrow_back, size: 20, color: Colors.black87),
        padding: EdgeInsets.zero,
        onPressed: onTap,
      ),
    );
  }
}
