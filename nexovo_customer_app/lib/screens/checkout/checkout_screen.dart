import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/booking_draft.dart';
import '../../models/booking_record.dart';
import '../booking/booking_confirmed_screen.dart';
import 'payment_methods_screen.dart';

enum CheckoutPaymentType { upi, card, netBanking }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.draft,
    this.onPayAndConfirm,
  });

  final BookingDraft draft;
  final void Function(BookingDraft confirmedDraft, String paymentMethod)?
      onPayAndConfirm;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color accentBlue = Color(0xFF2E6396);
  static const Color screenBg = Color(0xFFF8FAFD);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final TextEditingController _promoController = TextEditingController();
  late int _discountAmount;
  String? _appliedPromoCode;

  CheckoutPaymentType _selectedPaymentType = CheckoutPaymentType.upi;
  String _selectedUpiApp = 'Google Pay';
  String _selectedCardId = PaymentMethodsRepository.savedCards.isNotEmpty
      ? PaymentMethodsRepository.savedCards.first.id
      : '';
  String _selectedBank = 'HDFC Bank';

  @override
  void initState() {
    super.initState();
    _discountAmount = widget.draft.discount;
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  int get _totalPayable {
    final total = widget.draft.serviceCharge +
        widget.draft.convenienceFee +
        widget.draft.platformFee -
        _discountAmount;
    return total < 0 ? 0 : total;
  }

  String _formatScheduleDate(DateTime date) {
    final month = _shortMonths[date.month - 1];
    final weekday = _weekdays[date.weekday - 1];
    return '${date.day} $month ${date.year} ($weekday)';
  }

  void _applyPromoCode([String? presetCode]) {
    final code = (presetCode ?? _promoController.text).trim().toUpperCase();
    if (presetCode != null) {
      _promoController.text = presetCode;
    }

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a promo code to apply')),
      );
      return;
    }

    const validCodes = {'SAVE100', 'SERVE100', 'FIRST100'};
    if (!validCodes.contains(code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid promo code. Try SAVE100 for ₹100 off'),
        ),
      );
      return;
    }

    setState(() {
      _appliedPromoCode = code;
      _discountAmount =
          widget.draft.serviceCharge >= 100 ? 100 : widget.draft.serviceCharge;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Promo code $code applied! ₹$_discountAmount off')),
    );
  }

  void _removePromoCode() {
    setState(() {
      _appliedPromoCode = null;
      _discountAmount = widget.draft.discount;
      _promoController.clear();
    });
  }

  String _activePaymentLabel() {
    switch (_selectedPaymentType) {
      case CheckoutPaymentType.upi:
        return 'UPI ($_selectedUpiApp)';
      case CheckoutPaymentType.card:
        final cards = PaymentMethodsRepository.savedCards;
        final card = cards.where((c) => c.id == _selectedCardId).firstOrNull;
        return card != null
            ? '${card.bankName} •••• ${card.last4}'
            : 'Credit / Debit Card';
      case CheckoutPaymentType.netBanking:
        return 'Net Banking ($_selectedBank)';
    }
  }

  Future<void> _openSavedUpi() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (context) => const SavedUpiScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openSavedCards() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (context) => const SavedCardsScreen()),
    );
    if (mounted) {
      setState(() {
        final cards = PaymentMethodsRepository.savedCards;
        if (cards.isNotEmpty && !cards.any((c) => c.id == _selectedCardId)) {
          _selectedCardId = cards.first.id;
        }
      });
    }
  }

  void _handlePayNow() {
    final confirmedDraft = widget.draft.copyWith(discount: _discountAmount);
    final paymentMethod = _activePaymentLabel();

    if (widget.onPayAndConfirm != null) {
      widget.onPayAndConfirm!(confirmedDraft, paymentMethod);
      return;
    }

    final booking = BookingStore.instance.createBooking(
      draft: confirmedDraft,
      paymentMethod: paymentMethod,
      amountPaid: _totalPayable,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingConfirmedScreen(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;

    return Scaffold(
      backgroundColor: CheckoutScreen.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: Colors.black12),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          size: 20,
                          color: Colors.black87,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    'Checkout',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Checkout Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Service Summary Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Service Summary',
                            style: GoogleFonts.poppins(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 84,
                                  height: 94,
                                  child: Image.asset(
                                    draft.tasker.avatarAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: const Color(0xFFE2E8F0),
                                      child: const Icon(Icons.person, size: 36),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            draft.tasker.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                        ),
                                        if (draft.tasker.isVerified) ...[
                                          const SizedBox(width: 5),
                                          const Icon(
                                            Icons.verified,
                                            size: 17,
                                            color: CheckoutScreen.primaryBlue,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      draft.serviceName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _SummaryIconRow(
                                      icon: Icons.calendar_today_outlined,
                                      text: _formatScheduleDate(
                                        draft.scheduledDate,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    _SummaryIconRow(
                                      icon: Icons.access_time_rounded,
                                      text:
                                          '${draft.timeSlot} (${draft.estimatedHours} Hour)',
                                    ),
                                    const SizedBox(height: 4),
                                    _SummaryIconRow(
                                      icon: Icons.location_on_outlined,
                                      text:
                                          '${draft.addressLabel}: ${draft.serviceAddress.title}',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 2. Promo / Coupon Input Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.local_offer_outlined,
                                size: 18,
                                color: CheckoutScreen.primaryBlue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Promo Code',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const Spacer(),
                              if (_appliedPromoCode == null)
                                GestureDetector(
                                  onTap: () => _applyPromoCode('SAVE100'),
                                  child: Text(
                                    'Use SAVE100',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: CheckoutScreen.primaryBlue,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promoController,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  enabled: _appliedPromoCode == null,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0F172A),
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    hintText: 'Enter promo code',
                                    hintStyle: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      color: const Color(0xFF94A3B8),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE2E8F0),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 40,
                                child: ElevatedButton(
                                  onPressed: _appliedPromoCode == null
                                      ? () => _applyPromoCode()
                                      : _removePromoCode,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _appliedPromoCode == null
                                        ? CheckoutScreen.primaryBlue
                                        : const Color(0xFFEF4444),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                  ),
                                  child: Text(
                                    _appliedPromoCode == null
                                        ? 'Apply'
                                        : 'Remove',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 3. Price Details Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price Details',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _PriceRow(
                            label: 'Service Charge',
                            value: '₹ ${draft.serviceCharge}',
                          ),
                          const Divider(height: 20, color: Color(0xFFF1F5F9)),
                          _PriceRow(
                            label: 'Convenience Fee',
                            value: '₹ ${draft.convenienceFee}',
                          ),
                          const Divider(height: 20, color: Color(0xFFF1F5F9)),
                          _PriceRow(
                            label: 'Platform Fee',
                            value: '₹ ${draft.platformFee}',
                          ),
                          const Divider(height: 20, color: Color(0xFFF1F5F9)),
                          _PriceRow(
                            label: 'Discount',
                            value: _discountAmount > 0
                                ? '- ₹ $_discountAmount'
                                : '₹ 0',
                            valueColor: const Color(0xFF16A34A),
                            labelColor: const Color(0xFF16A34A),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6EDF5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Payable',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                Text(
                                  '₹ $_totalPayable',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 4. Payment Method Selector Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Payment Method',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // UPI Option (expandable like checkout-10.jpg)
                          _buildUpiMethodCard(),
                          const SizedBox(height: 10),

                          // Credit / Debit Card Option
                          _buildCardMethodCard(),
                          const SizedBox(height: 10),

                          // Net Banking Option
                          _buildNetBankingMethodCard(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Bar (Total + Pay Now)
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        '₹ $_totalPayable',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _handlePayNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CheckoutScreen.accentBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          'Pay Now',
                          style: GoogleFonts.poppins(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpiMethodCard() {
    final isSelected = _selectedPaymentType == CheckoutPaymentType.upi;
    final savedUpi = PaymentMethodsRepository.savedUpiAccounts;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected
              ? CheckoutScreen.primaryBlue
              : const Color(0xFFE2E8F0),
          width: isSelected ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () =>
                setState(() => _selectedPaymentType = CheckoutPaymentType.upi),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 24,
                    child: Image.asset(
                      'assets/icons/upi_logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.qr_code_2,
                        color: CheckoutScreen.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'UPI',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Pay using any UPI app',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF1E293B),
                  ),
                ],
              ),
            ),
          ),
          if (isSelected) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildUpiAppOption(
                        'Google Pay',
                        'assets/icons/gpay_logo.png',
                      ),
                      const SizedBox(width: 10),
                      _buildUpiAppOption(
                        'Paytm',
                        'assets/icons/paytm_logo.png',
                      ),
                      const SizedBox(width: 10),
                      _buildUpiAppOption(
                        'PhonePe',
                        'assets/icons/phonepe_logo.png',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          savedUpi.isNotEmpty
                              ? 'Saved: ${savedUpi.first.upiId}'
                              : 'No UPI ID saved',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _openSavedUpi,
                        child: Text(
                          'Manage UPI',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CheckoutScreen.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpiAppOption(String name, String iconAsset) {
    final isSelected = _selectedUpiApp == name;
    return GestureDetector(
      onTap: () => setState(() => _selectedUpiApp = name),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 54,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? CheckoutScreen.primaryBlue
                    : const Color(0xFFE2E8F0),
                width: isSelected ? 1.6 : 1,
              ),
            ),
            child: Image.asset(
              iconAsset,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(Icons.payment, size: 22),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? CheckoutScreen.primaryBlue
                  : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardMethodCard() {
    final isSelected = _selectedPaymentType == CheckoutPaymentType.card;
    final cards = PaymentMethodsRepository.savedCards;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected
              ? CheckoutScreen.primaryBlue
              : const Color(0xFFE2E8F0),
          width: isSelected ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(
              () => _selectedPaymentType = CheckoutPaymentType.card,
            ),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const SizedBox(
                    width: 36,
                    child: Icon(
                      Icons.credit_card_outlined,
                      size: 24,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Credit / Debit Card',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Visa, Mastercard, RuPay',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF1E293B),
                  ),
                ],
              ),
            ),
          ),
          if (isSelected)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Column(
                children: [
                  ...cards.map((card) {
                    final selectedCard = _selectedCardId == card.id;
                    return InkWell(
                      onTap: () => setState(() => _selectedCardId = card.id),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              selectedCard
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              size: 18,
                              color: selectedCard
                                  ? CheckoutScreen.primaryBlue
                                  : const Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${card.bankName} •••• ${card.last4}',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _openSavedCards,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Manage / Add Card',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CheckoutScreen.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNetBankingMethodCard() {
    final isSelected = _selectedPaymentType == CheckoutPaymentType.netBanking;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected
              ? CheckoutScreen.primaryBlue
              : const Color(0xFFE2E8F0),
          width: isSelected ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(
              () => _selectedPaymentType = CheckoutPaymentType.netBanking,
            ),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const SizedBox(
                    width: 36,
                    child: Icon(
                      Icons.account_balance_outlined,
                      size: 24,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Net Banking',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'All major banks available',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF1E293B),
                  ),
                ],
              ),
            ),
          ),
          if (isSelected)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: ['HDFC Bank', 'ICICI Bank', 'SBI', 'Axis Bank']
                    .map((bank) {
                  final active = _selectedBank == bank;
                  return ChoiceChip(
                    label: Text(bank),
                    selected: active,
                    onSelected: (_) => setState(() => _selectedBank = bank),
                    selectedColor: CheckoutScreen.primaryBlue,
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : const Color(0xFF1E293B),
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: active
                            ? CheckoutScreen.primaryBlue
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryIconRow extends StatelessWidget {
  const _SummaryIconRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: const Color(0xFF334155),
            ),
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.labelColor = const Color(0xFF1E293B),
    this.valueColor = const Color(0xFF0F172A),
  });

  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
