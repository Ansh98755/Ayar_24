import 'dart:convert';

import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/cart_models.dart';
import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:ayar_app/features/collection/repository/checkout_repository.dart';
import 'package:ayar_app/features/collection/view/widgets/billing_address_dropdown.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/profile/data/delivery_delegate_models.dart';
import 'package:ayar_app/features/profile/view/widgets/address_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/delegate_bottom_sheet.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

TextStyle _dropdownTextStyle({
  double fontSize = 20,
  FontWeight fontWeight = FontWeight.w400,
  Color color = Colors.white,
  double letterSpacing = 0.4,
}) {
  return TextStyle(
    fontFamily: AyarTheme.primaryFontFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    height: 1,
    color: color,
  );
}

class DeliveryView extends ConsumerStatefulWidget {
  const DeliveryView({super.key, required this.onNext});

  final void Function(int selectedIndex) onNext;

  @override
  ConsumerState<DeliveryView> createState() => _DeliveryViewState();
}

class _DeliveryViewState extends ConsumerState<DeliveryView> {
  int _selected = 0;
  CheckoutShippingMethodDto? _shippingMethods;
  bool _loading = true;
  bool _itemsExpanded = false;
  bool _pickupExpanded = false;
  bool _deliveryExpanded = false;
  bool _billingLoading = true;
  bool _savingBilling = false;
  CheckoutBillingAddressDto? _billingData;
  int? _selectedBillingAddressId;
  bool _sameAsBillingAddress = true;
  CheckoutShippingAddressDto? _shippingAddressData;
  bool _shippingAddressLoading = true;
  bool _shippingAddressError = false;
  bool _savingShippingAddress = false;
  int? _selectedShippingAddressId;
  int? _selectedPickupPointId;
  int? _selectedDelegateId;

  @override
  void initState() {
    super.initState();
    _loadShippingMethods();
    _loadBillingAddresses();
    _loadShippingAddresses();
  }

  Future<void> _loadShippingMethods() async {
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final methods = await checkoutRepo.getShippingMethods();
      if (mounted) {
        setState(() {
          _shippingMethods = methods;
          _loading = false;
          // Select first selected method or first method
          if (methods.shippingMethods != null &&
              methods.shippingMethods!.isNotEmpty) {
            final selectedIndex = methods.shippingMethods!.indexWhere(
              (m) => m.selected,
            );
            _selected = selectedIndex >= 0 ? selectedIndex : 0;
          }
          // Do not auto-select a pickup point. User must explicitly choose one
          // when "Pick up from store" is selected.
        });
      }
    } catch (e) {
      debugPrint('Error loading shipping methods: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadBillingAddresses({bool silent = false}) async {
    if (!mounted) return;
    final previousSelectedId = _selectedBillingAddressId;
    if (!silent) {
      setState(() => _billingLoading = true);
    }
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final checkout = await checkoutRepo.getCheckout();
      if (!mounted) return;

      debugPrint(
        'Checkout data received: billingAddress = ${checkout.billingAddress != null}',
      );
      debugPrint(
        'BillingAddress existingAddresses count: ${checkout.billingAddress?.existingAddresses?.length ?? 0}',
      );

      setState(() {
        _billingData = checkout.billingAddress;
        if (!silent) _billingLoading = false;
        final addresses = _billingData?.existingAddresses ?? [];
        debugPrint('Loaded ${addresses.length} billing addresses');
        if (addresses.isNotEmpty) {
          debugPrint(
            'First address ID: ${addresses.first.id}, Name: ${addresses.first.firstName} ${addresses.first.lastName}',
          );
          if (previousSelectedId != null) {
            final stillExists = addresses.any(
              (addr) => addr.id == previousSelectedId,
            );
            if (stillExists) {
              _selectedBillingAddressId = previousSelectedId;
            } else {
              _selectedBillingAddressId = addresses.first.id;
              if (!silent) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _selectBillingAddress(addresses.first.id);
                });
              }
            }
          } else {
            _selectedBillingAddressId = addresses.first.id;
            if (!silent) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _selectBillingAddress(addresses.first.id);
              });
            }
          }
        } else {
          _selectedBillingAddressId = null;
          debugPrint('No billing addresses available');
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _billingLoading = false);
    }
  }

  Future<bool> _saveBillingAddress({
    int? addressId,
    AddressRequest? request,
  }) async {
    if (!mounted) return false;
    final isAddingNew = addressId == null && request != null;
    final previousAddressCount = _billingData?.existingAddresses?.length ?? 0;

    setState(() => _savingBilling = true);
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final billingData = _billingData;

      await checkoutRepo.saveBillingAddress(
        SaveBillingAddressRequestDto(
          billingAddressId: addressId,
          billingNewAddress: request,
          shipToSameAddress: billingData?.shipToSameAddress ?? true,
        ),
      );
      await _loadBillingAddresses(silent: true);

      // If we added a new address, select the last one (newly added)
      if (isAddingNew && mounted) {
        final newAddresses = _billingData?.existingAddresses ?? [];
        if (newAddresses.length > previousAddressCount &&
            newAddresses.isNotEmpty) {
          // Select the last address (should be the newly added one)
          final newAddress = newAddresses.last;
          // Save the selection via API
          await _selectBillingAddress(newAddress.id);
        }
      }

      return true;
    } catch (e) {
      if (mounted) {
        await showApiErrorDialog(context, message: e.toString());
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _savingBilling = false);
      }
    }
  }

  Future<void> _selectBillingAddress(int addressId) async {
    if (_savingBilling) return;
    final previous = _selectedBillingAddressId;
    setState(() => _selectedBillingAddressId = addressId);
    // Always call saveBillingAddress API when user selects an address from dropdown
    final success = await _saveBillingAddress(addressId: addressId);
    if (!success && mounted) {
      setState(() => _selectedBillingAddressId = previous);
    }
  }

  CustomerAddress _customerAddressFromDto(AddressDto dto) {
    final osm = [
      dto.address1,
      dto.address2,
      dto.city,
    ].where((value) => value != null && value.isNotEmpty).join(', ');
    return CustomerAddress(
      id: dto.id,
      firstName: dto.firstName,
      lastName: dto.lastName,
      email: dto.email,
      countryId: dto.countryId,
      countryName: dto.countryName,
      stateProvinceId: dto.stateProvinceId,
      stateProvinceName: dto.stateProvinceName,
      city: dto.city,
      address1: dto.address1,
      address2: dto.address2,
      zipPostalCode: dto.zipPostalCode,
      phoneNumber: dto.phoneNumber,
      addressLine: osm.isEmpty ? null : osm,
    );
  }

  Future<void> _loadShippingAddresses({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      setState(() {
        _shippingAddressLoading = true;
        _shippingAddressError = false;
      });
    }
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final data = await checkoutRepo.getShippingAddress();
      if (!mounted) return;
      final addresses = data.existingAddresses ?? [];
      debugPrint(
        '[DELIVERY] Loaded shipping addresses: ${addresses.length} addresses',
      );
      if (addresses.isNotEmpty) {
        debugPrint(
          '[DELIVERY] First shipping address - ID: ${addresses.first.id}, Name: ${addresses.first.firstName} ${addresses.first.lastName}',
        );
      }
      setState(() {
        _shippingAddressData = data;
        if (!silent) _shippingAddressLoading = false;
        // Do NOT auto-select shipping address - user must explicitly choose one
        // when "Deliver at home" is selected and "Same as billing address" is false
        // Do not auto-select a pickup point. User must explicitly choose one
        // when "Pick up from store" is selected.
        final pickupModel = _shippingAddressData?.pickupPointsModel;
        final delegates = pickupModel?.deliveryDelegates ?? [];
        if (_selectedDelegateId == null && delegates.isNotEmpty) {
          _selectedDelegateId = delegates.first.id;
        }
      });
    } catch (e) {
      debugPrint('[DELIVERY] Error loading shipping addresses: $e');
      if (!mounted) return;
      setState(() {
        _shippingAddressLoading = false;
        _shippingAddressError = true;
      });
    }
  }

  Future<bool> _saveShippingAddress({
    int? addressId,
    AddressRequest? request,
  }) async {
    if (!mounted) return false;
    final isAddingNew = addressId == null && request != null;
    final previousAddressCount =
        _shippingAddressData?.existingAddresses?.length ?? 0;
    setState(() => _savingShippingAddress = true);
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);

      // Determine if pickup or delivery
      final isPickup = _pickupExpanded;
      final isDelivery = _deliveryExpanded && !_sameAsBillingAddress;

      // Build request with all necessary fields
      final saveRequest = SaveShippingAddressRequestDto(
        shippingAddressId: addressId ?? 0,
        shippingNewAddress: request,
        pickupInStore: isPickup,
        pickupPointId:
            isPickup && _selectedPickupPointId != null
                ? _selectedPickupPointId.toString()
                : null,
        deliveryDelegateId:
            isPickup && _selectedDelegateId != null
                ? _selectedDelegateId
                : null,
      );

      // Log complete request body
      final requestBody = saveRequest.toJson();
      debugPrint(
        '[DELIVERY] ========== SaveShippingAddress Request ==========',
      );
      try {
        final jsonString = const JsonEncoder.withIndent(
          '  ',
        ).convert(requestBody);
        debugPrint('[DELIVERY] Complete Request Body (JSON):');
        debugPrint('[DELIVERY] $jsonString');
      } catch (e) {
        debugPrint('[DELIVERY] Request Body: ${requestBody.toString()}');
      }
      debugPrint(
        '[DELIVERY] =================================================',
      );

      await checkoutRepo.saveShippingAddress(saveRequest);
      await _loadShippingAddresses(silent: true);

      // If we added a new address, select it after refresh
      if (isAddingNew && mounted) {
        final newAddresses = _shippingAddressData?.existingAddresses ?? [];
        if (newAddresses.length > previousAddressCount &&
            newAddresses.isNotEmpty) {
          // Select the last address (should be the newly added one)
          final newAddress = newAddresses.last;
          // Set saving to false before selecting, then select and save via API
          if (mounted) {
            setState(() => _savingShippingAddress = false);
          }
          await _selectShippingAddress(newAddress.id);
          return true;
        }
      }

      return true;
    } catch (e) {
      if (mounted) {
        await showApiErrorDialog(context, message: e.toString());
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _savingShippingAddress = false);
      }
    }
  }

  Future<void> _selectShippingAddress(int addressId) async {
    if (_savingShippingAddress || _selectedShippingAddressId == addressId)
      return;
    final previous = _selectedShippingAddressId;
    setState(() => _selectedShippingAddressId = addressId);
    final success = await _saveShippingAddress(addressId: addressId);
    if (!success && mounted) {
      setState(() => _selectedShippingAddressId = previous);
    }
  }

  Future<void> _handleEditShippingAddress(AddressDto address) async {
    final customerAddress = _customerAddressFromDto(address);
    final request = await AddressBottomSheet.show(
      context,
      address: customerAddress,
    );
    if (request == null) return;
    final success = await _saveShippingAddress(
      addressId: address.id,
      request: request,
    );
    if (success && mounted) {
      setState(() => _selectedShippingAddressId = address.id);
    }
  }

  Future<void> _handleAddDeliveryAddress() async {
    final request = await AddressBottomSheet.show(context);
    if (request == null) return;
    // Save the new address - _saveShippingAddress will handle selecting it
    await _saveShippingAddress(request: request);
  }

  Future<void> _selectPickupPoint(int pointId) async {
    if (_selectedPickupPointId == pointId) return;
    setState(() => _selectedPickupPointId = pointId);

    // Save shipping address with pickup point via SaveShippingAddress API
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      await checkoutRepo.saveShippingAddress(
        SaveShippingAddressRequestDto(
          shippingAddressId: 0,
          pickupInStore: true,
          pickupPointId: pointId.toString(),
          deliveryDelegateId: _selectedDelegateId,
        ),
      );
    } catch (e) {
      debugPrint('Error saving pickup point: $e');
      // Continue even if API fails
    }
  }

  Future<void> _selectDelegate(int delegateId) async {
    if (_selectedDelegateId == delegateId) return;
    setState(() => _selectedDelegateId = delegateId);

    // Save shipping address with delegate via SaveShippingAddress API
    if (_pickupExpanded && _selectedPickupPointId != null) {
      try {
        final checkoutRepo = ref.read(checkoutRepositoryProvider);
        await checkoutRepo.saveShippingAddress(
          SaveShippingAddressRequestDto(
            shippingAddressId: 0,
            pickupInStore: true,
            pickupPointId: _selectedPickupPointId.toString(),
            deliveryDelegateId: delegateId,
          ),
        );
      } catch (e) {
        debugPrint('Error saving delegate: $e');
        // Continue even if API fails
      }
    }
  }

  void _toggleSameAsBillingAddress(bool value) {
    debugPrint(
      '[DELIVERY] Toggling same as billing address: $_sameAsBillingAddress -> $value',
    );
    setState(() => _sameAsBillingAddress = value);
    // If user enables "different shipping address", ensure addresses are loaded
    if (!value && _shippingAddressData == null && !_shippingAddressLoading) {
      debugPrint('[DELIVERY] Loading shipping addresses after toggle');
      _loadShippingAddresses();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);
    final subtotal = cart.subtotalValue;
    final subtotalLabelRaw =
        cart.subtotalLabel.isNotEmpty
            ? cart.subtotalLabel
            : '${subtotal.toStringAsFixed(3)} KWD';
    final subtotalLabel = formatCurrencyForLanguage(context, subtotalLabelRaw);

    final scrollChildren = <Widget>[
      _CheckoutTile(
        title: 'Items',
        onTap: () => setState(() => _itemsExpanded = !_itemsExpanded),
        trailing: _expandIcon(_itemsExpanded),
      ),
      if (_itemsExpanded) ...[
        const SizedBox(height: 8),
        _buildCartItemsSection(cart),
      ],
      const SizedBox(height: 16),
      Text('Billing Address', style: _dropdownTextStyle(fontSize: 20)),
      const SizedBox(height: 12),
      _buildBillingDropdown(),
      const SizedBox(height: 24),
      Text(
        'How would like to have your items?',
        style: _dropdownTextStyle(fontSize: 20),
      ),
      const SizedBox(height: 12),
      if (_loading)
        const Center(child: CircularProgressIndicator(color: AyarTheme.gold))
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CheckoutTile(
              title: 'Pick-up from store',
              onTap: () => _handleDeliveryOptionToggle(true),
              trailing: _expandIcon(_pickupExpanded),
            ),
            if (_pickupExpanded) ...[
              const SizedBox(height: 8),
              _buildPickupContent(),
            ],
            const SizedBox(height: 16),
            _CheckoutTile(
              title: 'Deliver at home',
              onTap: () => _handleDeliveryOptionToggle(false),
              trailing: _expandIcon(_deliveryExpanded),
            ),
            if (_deliveryExpanded) ...[
              const SizedBox(height: 8),
              _buildDeliveryContent(),
            ],
          ],
        ),
      const SizedBox(height: 16),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: scrollChildren,
            ),
          ),
        ),
        _BottomTotalBar(
          label: 'Total item price',
          value: subtotalLabel,
          buttonLabel: 'Proceed',
          onTap: _handleProceed,
        ),
      ],
    );
  }

  Future<void> _handleAddDelegate() async {
    await DelegateBottomSheet.show(
      context,
      delegate: null, // null means adding new delegate
    );

    // Refresh both sources so the existing delegate list is updated after add
    if (mounted) {
      await _loadShippingMethods();
      if (!mounted) return;
      await _loadShippingAddresses();
      if (!mounted) return;
      setState(() {});

      // Select the newly added delegate if available
      final delegates =
          _shippingMethods?.pickupPointsModel?.deliveryDelegates ??
          _shippingAddressData?.pickupPointsModel?.deliveryDelegates ??
          [];
      if (delegates.isNotEmpty && _selectedDelegateId == null) {
        final lastDelegate = delegates.last;
        _selectDelegate(lastDelegate.id);
      }
    }
  }

  Future<void> _handleEditDelegate(DeliveryDelegateDto delegate) async {
    // Convert DeliveryDelegateDto to DeliveryDelegate for the bottom sheet
    final deliveryDelegate = DeliveryDelegate(
      id: delegate.id,
      customerId:
          delegate.customerId ?? 0, // Use customerId from DTO or default to 0
      fullName: delegate.fullName ?? delegate.name ?? '',
      phone: delegate.phone ?? delegate.phoneNumber ?? '',
      identificationDocumentUrl: delegate.identificationDocumentUrl,
    );

    await DelegateBottomSheet.show(context, delegate: deliveryDelegate);

    // Refresh both sources so the existing delegate list is updated after edit
    if (mounted) {
      await _loadShippingMethods();
      if (!mounted) return;
      await _loadShippingAddresses();
      if (!mounted) return;
      setState(() {});
    }
  }

  Widget _expandIcon(bool expanded) {
    return AnimatedRotation(
      turns: expanded ? 0.25 : 0,
      duration: const Duration(milliseconds: 200),
      child: const Icon(
        Icons.arrow_forward_ios,
        color: Colors.white54,
        size: 16,
      ),
    );
  }

  Widget _buildCartItemsSection(CartController cart) {
    final items = cart.items;
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'No items in the cart.',
          style: AyarTheme.body.copyWith(color: Colors.white70),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: List.generate(items.length * 2 - 1, (index) {
          if (index.isEven) {
            final item = items[index ~/ 2];
            return _CartItemRow(item: item);
          }
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Divider(color: Color(0xFF555555), height: 1, thickness: 1),
          );
        }),
      ),
    );
  }

  Widget _buildBillingDropdown() {
    final addresses = _billingData?.existingAddresses ?? [];
    debugPrint(
      '_buildBillingDropdown: addresses count = ${addresses.length}, selectedId = $_selectedBillingAddressId',
    );
    if (addresses.isNotEmpty) {
      debugPrint(
        '_buildBillingDropdown: First address - ID: ${addresses.first.id}, Name: ${addresses.first.firstName} ${addresses.first.lastName}',
      );
    }
    return BillingAddressDropdown(
      addresses: addresses,
      selectedAddressId: _selectedBillingAddressId,
      loading: _billingLoading,
      onAddressSelected: _selectBillingAddress,
      onAddressSaved: _saveBillingAddress,
    );
  }

  void _handleDeliveryOptionToggle(bool isPickup) {
    setState(() {
      if (isPickup) {
        _pickupExpanded = !_pickupExpanded;
        if (_pickupExpanded) {
          _deliveryExpanded = false;
          _selected = _pickupMethodIndex;
        }
      } else {
        _deliveryExpanded = !_deliveryExpanded;
        if (_deliveryExpanded) {
          _pickupExpanded = false;
          _selected = _deliveryMethodIndex;
        }
      }
    });
  }

  Widget _buildPickupContent() {
    // Get pickup points from shipping methods (primary source) or shipping address data (fallback)
    final pickupPoints =
        _shippingMethods?.pickupPointsModel?.pickupPoints ??
        _shippingAddressData?.pickupPointsModel?.pickupPoints ??
        [];
    final delegates =
        _shippingMethods?.pickupPointsModel?.deliveryDelegates ??
        _shippingAddressData?.pickupPointsModel?.deliveryDelegates ??
        [];
    final pickupTextStyle = _dropdownTextStyle(fontSize: 20);
    final delegatesKey = ValueKey<String>(
      'delegates_${delegates.length}_${delegates.map((d) => d.id).join(",")}',
    );
    return Container(
      key: delegatesKey,
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pickupPoints.isEmpty)
            Text(
              'No pickup points available',
              style: AyarTheme.body.copyWith(color: Colors.white70),
            )
          else
            ...List.generate(pickupPoints.length, (index) {
              final point = pickupPoints[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SelectableCircleRow(
                    label: point.name ?? 'Pickup Point ${point.id}',
                    isSelected: _selectedPickupPointId == point.id,
                    onSelect: () => _selectPickupPoint(point.id),
                  ),
                  if (point.address != null || point.city != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 32,
                        top: 4,
                        bottom: 8,
                      ),
                      child: Text(
                        [
                          point.address,
                          point.city,
                          point.countryName,
                        ].where((v) => v != null && v.isNotEmpty).join(', '),
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  if (index != pickupPoints.length - 1)
                    const Divider(
                      color: Color(0xFF555555),
                      height: 1,
                      thickness: 1,
                    ),
                ],
              );
            }),
          const SizedBox(height: 16),
          InkWell(
            onTap: _handleAddDelegate,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AyarTheme.charcoal.withAlpha(128),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AyarTheme.gold, width: 1),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 18,
                      color: AyarTheme.gold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'A delegate will receive my order.',
                      style: pickupTextStyle,
                    ),
                  ),
                  const Icon(
                    Icons.delivery_dining,
                    color: Colors.white54,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (delegates.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Delivery Delegate', style: _dropdownTextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            ...delegates.map(
              (delegate) => Column(
                children: [
                  _DeliveryDelegateRow(
                    delegate: delegate,
                    isSelected: _selectedDelegateId == delegate.id,
                    onSelect: () => _selectDelegate(delegate.id),
                    onEdit: () => _handleEditDelegate(delegate),
                  ),
                  if (delegate != delegates.last)
                    const Divider(
                      color: Color(0xFF555555),
                      height: 1,
                      thickness: 1,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeliveryContent() {
    final addresses = _shippingAddressData?.existingAddresses ?? [];
    debugPrint(
      '[DELIVERY] _buildDeliveryContent - addresses count: ${addresses.length}, sameAsBilling: $_sameAsBillingAddress',
    );
    final addressesKey = ValueKey<String>(
      'delivery_addresses_${addresses.length}_${addresses.map((a) => a.id).join(",")}',
    );
    return Container(
      key: addressesKey,
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Same As Billing Address',
                  style: _dropdownTextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                  ),
                ),
              ),
              Switch(
                value: _sameAsBillingAddress,
                onChanged: _toggleSameAsBillingAddress,
                activeColor: AyarTheme.gold,
              ),
            ],
          ),
          if (!_sameAsBillingAddress) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _handleAddDeliveryAddress,
              icon: const Icon(Icons.add, color: AyarTheme.gold),
              label: Text(
                'Add delivery address',
                style: _dropdownTextStyle(fontSize: 20, color: AyarTheme.gold),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              ),
            ),
            const SizedBox(height: 8),
            if (_shippingAddressLoading)
              const Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              )
            else if (_shippingAddressError)
              Text(
                'Failed to load delivery addresses',
                style: AyarTheme.body.copyWith(color: Colors.white70),
              )
            else if (addresses.isEmpty)
              Text(
                'No delivery addresses found',
                style: AyarTheme.body.copyWith(color: Colors.white70),
              )
            else
              Column(
                children:
                    addresses.map((address) {
                      return _BillingAddressRow(
                        address: address,
                        label: 'Delivery Address',
                        isSelected: _selectedShippingAddressId == address.id,
                        onSelect: () => _selectShippingAddress(address.id),
                        onEdit: () => _handleEditShippingAddress(address),
                      );
                    }).toList(),
              ),
          ],
        ],
      ),
    );
  }

  int _methodIndex(List<String> keywords, int fallbackIndex) {
    final methods = _shippingMethods?.shippingMethods ?? [];
    for (var keyword in keywords) {
      final idx = methods.indexWhere(
        (method) => method.name.toLowerCase().contains(keyword),
      );
      if (idx >= 0) return idx;
    }
    if (fallbackIndex >= 0 && fallbackIndex < methods.length) {
      return fallbackIndex;
    }
    return methods.isNotEmpty ? 0 : 0;
  }

  int get _pickupMethodIndex => _methodIndex(['pick'], 0);
  int get _deliveryMethodIndex =>
      _methodIndex(['deliver', 'home'], _pickupMethodIndex + 1);

  Future<void> _handleProceed() async {
    final snackBarStyle = TextStyle(
      color: Colors.black,
      fontFamily: AyarTheme.primaryFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
    );

    // Validate that billing address is selected
    if (_selectedBillingAddressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a billing address',
            style: snackBarStyle,
          ),
          backgroundColor: AyarTheme.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // User must choose at least one: Pick up from store or Deliver at home
    if (!_pickupExpanded && !_deliveryExpanded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please choose Pick up from store or Deliver at home before proceeding',
            style: snackBarStyle,
          ),
          backgroundColor: AyarTheme.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // If pickup is selected, validate pickup point
    if (_pickupExpanded && _selectedPickupPointId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a pickup point', style: snackBarStyle),
          backgroundColor: AyarTheme.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // If delivery is selected and not same as billing, validate shipping address
    if (_deliveryExpanded &&
        !_sameAsBillingAddress &&
        _selectedShippingAddressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a delivery address',
            style: snackBarStyle,
          ),
          backgroundColor: AyarTheme.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Save shipping address with all necessary fields before proceeding
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);

      if (_pickupExpanded) {
        // Save pickup in store with pickup point and delegate
        await checkoutRepo.saveShippingAddress(
          SaveShippingAddressRequestDto(
            shippingAddressId: 0,
            pickupInStore: true,
            pickupPointId: _selectedPickupPointId?.toString(),
            deliveryDelegateId: _selectedDelegateId,
          ),
        );
      } else if (_deliveryExpanded) {
        // Save delivery address (if not same as billing)
        if (!_sameAsBillingAddress && _selectedShippingAddressId != null) {
          await checkoutRepo.saveShippingAddress(
            SaveShippingAddressRequestDto(
              shippingAddressId: _selectedShippingAddressId,
              pickupInStore: false,
            ),
          );
        }
        // Also save shipping method for delivery
        final shippingMethods = _shippingMethods?.shippingMethods ?? [];
        if (shippingMethods.isNotEmpty) {
          final deliveryMethod =
              shippingMethods[_deliveryMethodIndex >= 0 &&
                      _deliveryMethodIndex < shippingMethods.length
                  ? _deliveryMethodIndex
                  : 0];
          await checkoutRepo.saveShippingMethod(
            SaveShippingMethodRequestDto(
              shippingOption: deliveryMethod.shippingOption,
              pickupInStore: false,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error saving shipping address/method: $e');
      // Continue even if API fails
    }

    // Proceed to next step
    widget.onNext(_selected);
  }
}

class _CheckoutTile extends StatelessWidget {
  const _CheckoutTile({required this.title, this.trailing, this.onTap});

  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AyarTheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Text(
                title,
                style: _dropdownTextStyle(fontSize: 20, color: Colors.white),
              ),
              const Spacer(),
              trailing ?? const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item});

  final CartItemModel item;

  @override
  Widget build(BuildContext context) {
    final priceLabel =
        item.subTotal?.trim().isNotEmpty == true
            ? item.subTotal!.trim()
            : '${item.subTotalValue.toStringAsFixed(3)} KWD';
    final nameStyle = _dropdownTextStyle(fontSize: 20, color: Colors.white);
    final attributeStyle = _dropdownTextStyle(
      fontSize: 20,
      color: Colors.white70,
    );
    final quantityStyle = _dropdownTextStyle(
      fontSize: 20,
      color: Colors.white,
      letterSpacing: 0,
    );
    final priceStyle = _dropdownTextStyle(fontSize: 20, color: Colors.white);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: nameStyle),
                if (item.attributeInfo?.trim().isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(item.attributeInfo!, style: attributeStyle),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'x ${item.quantity}',
              style: quantityStyle,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              priceLabel,
              style: priceStyle,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomTotalBar extends StatelessWidget {
  const _BottomTotalBar({
    required this.label,
    required this.value,
    required this.buttonLabel,
    required this.onTap,
  });

  final String label;
  final String value;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 72.h,
      margin: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h + bottomPadding),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: BorderRadius.circular(20.r),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AyarTheme.hint.copyWith(
                      fontSize: 14.sp,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    value,
                    style: AyarTheme.title.copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: AyarTheme.gold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 140.w,
              child: AyarButton(
                label: buttonLabel,
                onPressed: onTap,
                expanded: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableCircleRow extends StatelessWidget {
  const _SelectableCircleRow({
    required this.label,
    required this.isSelected,
    required this.onSelect,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AyarTheme.gold : Colors.white54,
                  width: 1.5,
                ),
              ),
              child:
                  isSelected
                      ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AyarTheme.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                      : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: _dropdownTextStyle(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryDelegateRow extends StatelessWidget {
  const _DeliveryDelegateRow({
    required this.delegate,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
  });

  final DeliveryDelegateDto delegate;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;

  String get _name {
    if (delegate.fullName?.isNotEmpty == true) {
      return delegate.fullName!;
    }
    if (delegate.name?.isNotEmpty == true) {
      return delegate.name!;
    }
    return '';
  }

  String get _phone {
    if (delegate.phone?.isNotEmpty == true) {
      return delegate.phone!;
    }
    if (delegate.phoneNumber?.isNotEmpty == true) {
      return delegate.phoneNumber!;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AyarTheme.gold : Colors.white54,
                  width: 1.5,
                ),
              ),
              child:
                  isSelected
                      ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AyarTheme.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                      : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery Delegate',
                    style: _dropdownTextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _name.isNotEmpty ? _name : 'Delivery Delegate',
                          style: _dropdownTextStyle(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_phone.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          '-',
                          style: _dropdownTextStyle(color: Colors.white70),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _phone,
                            style: _dropdownTextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                  // (If you want to add other fields in the future, add them below)
                ],
              ),
            ),
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Edit',
                style: _dropdownTextStyle(color: AyarTheme.gold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillingAddressRow extends StatelessWidget {
  const _BillingAddressRow({
    required this.address,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
    this.label = 'Billing Address',
  });

  final AddressDto address;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final String label;

  String get _nameAndPhone {
    final nameParts =
        [
          address.firstName,
          address.lastName,
        ].where((value) => value?.isNotEmpty == true).toList();
    final name = nameParts.isNotEmpty ? nameParts.join(' ') : null;
    final phone = address.phoneNumber;

    if (name != null && phone != null && phone.isNotEmpty) {
      return '$name | $phone';
    } else if (name != null) {
      return name;
    } else if (phone != null && phone.isNotEmpty) {
      return phone;
    }
    return label;
  }

  String get _fullAddressLine {
    final parts =
        [
          address.address1,
          address.address2,
          address.city,
          address.stateProvinceName,
          address.countryName,
        ].where((value) => value?.isNotEmpty == true).toList();

    if (parts.isNotEmpty) {
      return parts.join(', ');
    }

    // Fallback to AddressLine if available
    if (address.addressLine != null && address.addressLine!.isNotEmpty) {
      return address.addressLine!;
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Radio button - golden outline
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AyarTheme.gold, width: 1.5),
              ),
              child:
                  isSelected
                      ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AyarTheme.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                      : null,
            ),
            const SizedBox(width: 12),
            // Address content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // First line: Name and Phone
                  Text(
                    _nameAndPhone,
                    style: _dropdownTextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Second line: Full address
                  if (_fullAddressLine.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _fullAddressLine,
                      style: _dropdownTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Edit link - underlined, light grey
            InkWell(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'Edit',
                  style: _dropdownTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                  ).copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
