import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kissanfresh/features/catalog/application/homepage_controller.dart';
import 'package:kissanfresh/core/utils/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:kissanfresh/core/navigation.dart';
import 'package:kissanfresh/core/observable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kissanfresh/features/cart/application/cart_controller.dart';
import 'package:kissanfresh/features/auth/application/auth_controller.dart';
import 'package:kissanfresh/routes/app_routes.dart';
import 'package:kissanfresh/features/cart/domain/coupon_model.dart';

class CartSummaryWidget extends StatelessWidget {
  const CartSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController controller = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(cartControllerProvider);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Coupon Section
              _buildCouponSection(context, controller),

              const SizedBox(height: 20),

              // Price Summary
              _buildPriceSummary(context, controller),

              const SizedBox(height: 20),

              // Checkout Button
              _buildCheckoutButton(context, controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCouponSection(BuildContext context, CartController controller) {
    return FieldBuilder(() {
      final bool hasCoupon = controller.appliedCoupon.value.isNotEmpty;

      return InkWell(
        onTap: () => _showCouponBottomSheet(context, controller),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: hasCoupon
                ? Theme.of(context).primaryColor.withValues(alpha: 0.05)
                : Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasCoupon
                  ? Theme.of(context).primaryColor.withValues(alpha: 0.3)
                  : Theme.of(context).dividerColor.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: hasCoupon
                      ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                      : Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasCoupon
                      ? Icons.check_circle_rounded
                      : Icons.confirmation_num_outlined,
                  color: hasCoupon
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).primaryColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasCoupon
                          ? 'Coupon "${controller.appliedCoupon.value}" applied'
                          : 'Apply Coupon',
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: hasCoupon
                            ? Theme.of(context).primaryColor
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      hasCoupon
                          ? 'You saved ₹${controller.discount.toStringAsFixed(0)}!'
                          : 'Save more on your order',
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: hasCoupon
                            ? Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.8)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasCoupon)
                TextButton(
                  onPressed: () {
                    controller.removeCoupon();
                  },
                  child: Text(
                    'REMOVE',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                )
              else
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Theme.of(context).primaryColor,
                  size: 14,
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPriceSummary(BuildContext context, CartController controller) {
    return FieldBuilder(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.walletBalancePaise.value > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kissan Wallet Balance',
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF065F46),
                          ),
                        ),
                        Text(
                          'Available: ₹${controller.walletBalanceAmount.toStringAsFixed(2)}',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 0.85,
                    child: Switch(
                      value: controller.useWallet.value,
                      onChanged: (val) => controller.useWallet.value = val,
                      activeThumbColor: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            'Bill Details',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          _buildPriceRow(
            context,
            controller,
            'Item Total',
            '₹${controller.subtotal.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 12),
          _buildPriceRow(
            context,
            controller,
            'Delivery Fee',
            controller.deliveryFee == 0
                ? 'FREE'
                : '₹${controller.deliveryFee.toStringAsFixed(0)}',
            isDelivery: controller.deliveryFee == 0,
            originalPrice: controller.deliveryFee == 0 ? '₹30' : null,
          ),
          if (controller.discount > 0) const SizedBox(height: 12),
          if (controller.discount > 0)
            _buildPriceRow(
              context,
              controller,
              controller.activeCouponModel.value?.applicableCategory != null
                  ? 'Coupon Discount (${controller.activeCouponModel.value!.applicableCategory} only)'
                  : controller.appliedCoupon.value.isNotEmpty
                  ? 'Coupon Discount (${controller.appliedCoupon.value})'
                  : 'Discount',
              '-₹${controller.discount.toStringAsFixed(0)}',
              isDiscount: true,
            ),
          if (controller.appliedWalletAmount > 0) ...[
            const SizedBox(height: 12),
            _buildPriceRow(
              context,
              controller,
              'Wallet Deduction',
              '-₹${controller.appliedWalletAmount.toStringAsFixed(0)}',
              isDiscount: true,
            ),
          ],
          const SizedBox(height: 12),
          Divider(color: Theme.of(context).dividerColor.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'To Pay',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                '₹${controller.payableAmount.toStringAsFixed(0)}',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(
    BuildContext context,
    CartController controller,
    String label,
    String amount, {
    bool isDelivery = false,
    bool isDiscount = false,
    String? originalPrice,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
            letterSpacing: 0.1,
          ),
        ),
        Row(
          children: [
            if (isDelivery && originalPrice != null) ...[
              Text(
                originalPrice,
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade400,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              amount,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: isDiscount || isDelivery
                    ? FontWeight.w800
                    : FontWeight.w600,
                color: isDiscount || isDelivery
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).colorScheme.onSurface,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCheckoutButton(BuildContext context, CartController controller) {
    return FieldBuilder(() {
      final outOfStockItems = controller.cartItems
          .where((item) => !item.inStock)
          .toList();
      final insufficientStockItems = controller.cartItems
          .where((item) => item.count > item.availableStock)
          .toList();
      final bool isCheckoutDisabled =
          outOfStockItems.isNotEmpty || insufficientStockItems.isNotEmpty;

      String errorMessage = 'FINAL TOTAL';
      if (outOfStockItems.isNotEmpty) {
        errorMessage = 'ITEMS OUT OF STOCK';
      } else if (insufficientStockItems.isNotEmpty) {
        errorMessage = 'INSUFFICIENT STOCK';
      }

      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: isCheckoutDisabled
                ? [Colors.grey.shade400, Colors.grey.shade500]
                : [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withValues(alpha: 0.4),
                  ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: isCheckoutDisabled
              ? []
              : [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isCheckoutDisabled
                ? null
                : () {
                    // Check if user is logged in
                    if (ProviderScope.containerOf(
                          context,
                          listen: false,
                        ).read(authControllerProvider).firebaseUser.value ==
                        null) {
                      AppNavigator.toNamed(AppRoutes.loginScreen);
                      CustomSnackBar.show(
                        'Login Required',
                        'Please login to proceed with checkout',
                        snackPosition: SnackPosition.bottom,
                        backgroundColor: Colors.orange,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 2),
                        margin: const EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                      return;
                    }

                    // Show Order Summary
                    _showOrderSummaryPopup(context, controller);
                  },
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left Side - Final Total
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isCheckoutDisabled ? errorMessage : 'FINAL TOTAL',
                          style: GoogleFonts.montserrat(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.4),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isCheckoutDisabled
                                  ? 'CHECK ITEMS'
                                  : '₹${controller.payableAmount.toStringAsFixed(0)}',
                              style: GoogleFonts.montserrat(
                                fontSize: isCheckoutDisabled ? 18 : 26,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                                height: 1.2,
                              ),
                            ),
                            if (!isCheckoutDisabled &&
                                controller.appliedWalletAmount > 0) ...[
                              const SizedBox(width: 6),
                              Text(
                                '(-₹${controller.appliedWalletAmount.toStringAsFixed(0)} wallet)',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Right Side - Proceed to Pay
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isCheckoutDisabled ? 'DISABLED' : 'PROCEED',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isCheckoutDisabled
                              ? Icons.lock_outline
                              : Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  void _showOrderSummaryPopup(BuildContext context, CartController controller) {
    AppNavigator.bottomSheet(
      FieldBuilder(
        () => Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Order Summary',
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please confirm your items and total price',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              // Items List Summary
              Container(
                constraints: BoxConstraints(
                  maxHeight: AppNavigator.height * 0.25,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: controller.cartItems.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = controller.cartItems[index];
                    return Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: item.image,
                              fit: BoxFit.cover,
                              memCacheWidth: 150,
                              memCacheHeight: 150,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${item.count} x ₹${item.price.toStringAsFixed(0)}',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  if (item.mrp != null &&
                                      item.mrp! > item.price) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '₹${item.mrp!.toStringAsFixed(0)}',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey.shade400,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${(item.price * item.count).toStringAsFixed(0)}',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(),
              ),

              // Full Price Breakdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bill Details',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPriceRow(
                    context,
                    controller,
                    'Item Total',
                    '₹${controller.subtotal.toStringAsFixed(0)}',
                  ),
                  const SizedBox(height: 12),
                  _buildPriceRow(
                    context,
                    controller,
                    'Delivery Fee',
                    controller.deliveryFee == 0
                        ? 'FREE'
                        : '₹${controller.deliveryFee.toStringAsFixed(0)}',
                    isDelivery: controller.deliveryFee == 0,
                    originalPrice: controller.deliveryFee == 0 ? '₹30' : null,
                  ),
                  if (controller.discount > 0) ...[
                    const SizedBox(height: 12),
                    _buildPriceRow(
                      context,
                      controller,
                      controller.appliedCoupon.value.isNotEmpty
                          ? 'Coupon Savings'
                          : 'Discount',
                      '-₹${controller.discount.toStringAsFixed(0)}',
                      isDiscount: true,
                    ),
                  ],
                  if (controller.appliedWalletAmount > 0) ...[
                    const SizedBox(height: 12),
                    _buildPriceRow(
                      context,
                      controller,
                      'Wallet Deduction',
                      '-₹${controller.appliedWalletAmount.toStringAsFixed(0)}',
                      isDiscount: true,
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // Final Total Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Amount Payable',
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '₹${controller.payableAmount.toStringAsFixed(0)}',
                      style: GoogleFonts.montserrat(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Confirm Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    AppNavigator.back(); // Close bottom sheet
                    AppNavigator.toNamed(AppRoutes.slotSelectionRoute);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'CONFIRM ORDER',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => AppNavigator.back(),
                  child: Text(
                    'Wait, I want to add more',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showCouponBottomSheet(BuildContext context, CartController controller) {
    final homepageController = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(homepageControllerProvider);
    final allCoupons = homepageController.activeCoupons;

    // Pagination: Show first 5
    final displayedCoupons = allCoupons.take(5).toList();
    final couponCodeController = TextEditingController();
    bool isApplyingTypedCoupon = false;

    AppNavigator.bottomSheet(
      StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
          final maxSheetHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxSheetHeight),
            child: Container(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Available Coupons',
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (allCoupons.length > 5)
                    Text(
                      'Showing 5 of ${allCoupons.length}',
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                'Have a coupon code?',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: couponCodeController,
                      textCapitalization: TextCapitalization.characters,
                      enabled: !isApplyingTypedCoupon,
                      autocorrect: false,
                      decoration: InputDecoration(
                        hintText: 'Enter coupon code',
                        prefixIcon: const Icon(Icons.local_offer_outlined),
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: isApplyingTypedCoupon
                          ? null
                          : () async {
                              final code = couponCodeController.text.trim();
                              if (code.isEmpty) {
                                CustomSnackBar.show(
                                  'Enter Coupon',
                                  'Please enter a coupon code.',
                                  backgroundColor: Colors.orange,
                                  colorText: Colors.white,
                                );
                                return;
                              }

                              setSheetState(() => isApplyingTypedCoupon = true);
                              await controller.applyCoupon(code);

                              if (controller.appliedCoupon.value ==
                                  code.toUpperCase()) {
                                couponCodeController.clear();
                                AppNavigator.back();
                              } else {
                                setSheetState(
                                  () => isApplyingTypedCoupon = false,
                                );
                              }
                            },
                      child: isApplyingTypedCoupon
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('APPLY'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (displayedCoupons.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.confirmation_num_outlined,
                          size: 48,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No coupons available right now',
                          style: GoogleFonts.montserrat(
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: AppNavigator.height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: displayedCoupons.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final coupon = displayedCoupons[index];
                      final validationError = controller.getCouponValidation(
                        coupon,
                      );
                      final bool isApplicable = validationError == null;

                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isApplicable
                                ? Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.3)
                                : Theme.of(
                                    context,
                                  ).dividerColor.withValues(alpha: 0.5),
                          ),
                          color: isApplicable
                              ? Theme.of(
                                  context,
                                ).primaryColor.withValues(alpha: 0.02)
                              : Theme.of(
                                  context,
                                ).disabledColor.withValues(alpha: 0.05),
                        ),
                        child: Column(
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                onTap: isApplicable
                                    ? () {
                                        AppNavigator.back();
                                        controller.applyCouponModel(coupon);
                                      }
                                    : null,
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isApplicable
                                        ? Theme.of(
                                            context,
                                          ).primaryColor.withValues(alpha: 0.1)
                                        : Theme.of(context).disabledColor
                                              .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.local_offer_outlined,
                                    color: isApplicable
                                        ? Theme.of(context).primaryColor
                                        : Colors.grey,
                                    size: 20,
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(
                                      coupon.code,
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                        color: isApplicable
                                            ? Theme.of(
                                                context,
                                              ).colorScheme.onSurface
                                            : Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withValues(alpha: 0.3),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (coupon.applicableCategory != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          '${coupon.applicableCategory} Only',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 8,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.orange,
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    if (controller.appliedCoupon.value ==
                                        coupon.code)
                                      TextButton(
                                        onPressed: () {
                                          AppNavigator.back();
                                          controller.removeCoupon();
                                        },
                                        child: Text(
                                          'REMOVE',
                                          style: GoogleFonts.montserrat(
                                            color: const Color(0xFFEF4444),
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                          ),
                                        ),
                                      )
                                    else if (isApplicable)
                                      Text(
                                        'APPLY',
                                        style: GoogleFonts.montserrat(
                                          color: Theme.of(context).primaryColor,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      coupon.description,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 12,
                                        color: isApplicable
                                            ? Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withValues(alpha: 0.7)
                                            : Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withValues(alpha: 0.3),
                                      ),
                                    ),
                                    if (!isApplicable) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.info_outline,
                                            size: 12,
                                            color: Colors.orange,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              validationError,
                                              style: GoogleFonts.montserrat(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.orange.shade700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 1),
                            InkWell(
                              onTap: () =>
                                  _showCouponDetailDialog(context, coupon),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'View More Information',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down,
                                      size: 14,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  void _showCouponDetailDialog(BuildContext context, CouponModel coupon) {
    AppNavigator.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.confirmation_num_outlined,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coupon.code,
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'Coupon Details',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => AppNavigator.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailItem(context, 'Description', coupon.description),
              _buildDetailItem(
                context,
                'Discount',
                coupon.discountType == 'percentage'
                    ? '${coupon.discountValue}% Off'
                    : '₹${coupon.discountValue} Off',
              ),
              if (coupon.minOrderValue != null)
                _buildDetailItem(
                  context,
                  'Minimum Order',
                  '₹${coupon.minOrderValue}',
                ),
              _buildDetailItem(context, 'Valid For', coupon.productType),
              if (coupon.applicableCategory != null)
                _buildDetailItem(
                  context,
                  'Applicable Category',
                  coupon.applicableCategory!,
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => AppNavigator.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'GOT IT',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.montserrat(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.grey,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
