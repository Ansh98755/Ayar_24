import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/profile/view/widgets/address_bottom_sheet.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BillingAddressDropdown extends StatefulWidget {
  const BillingAddressDropdown({
    super.key,
    required this.addresses,
    required this.selectedAddressId,
    required this.onAddressSelected,
    required this.onAddressSaved,
    this.loading = false,
  });

  final List<AddressDto> addresses;
  final int? selectedAddressId;
  final ValueChanged<int> onAddressSelected;
  final Future<bool> Function({int? addressId, AddressRequest? request})
  onAddressSaved;
  final bool loading;

  @override
  State<BillingAddressDropdown> createState() => _BillingAddressDropdownState();
}

class _BillingAddressDropdownState extends State<BillingAddressDropdown> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  AddressDto? get _selectedAddress {
    if (widget.selectedAddressId == null) return null;
    try {
      return widget.addresses.firstWhere(
        (addr) => addr.id == widget.selectedAddressId,
      );
    } catch (_) {
      return null;
    }
  }

  String get _displayText {
    if (widget.loading) return 'Loading addresses...';
    if (widget.addresses.isEmpty) {
      debugPrint(
        'BillingAddressDropdown: No addresses available. Addresses count: ${widget.addresses.length}',
      );
      return 'Add Billing Address';
    }
    final selected = _selectedAddress;
    if (selected == null) {
      debugPrint(
        'BillingAddressDropdown: No address selected. Available addresses: ${widget.addresses.length}',
      );
      return 'Select Billing Address';
    }
    final displayText =
        selected.addressLine ??
        _formatAddress(selected) ??
        '${selected.firstName ?? ''} ${selected.lastName ?? ''}'.trim();
    debugPrint('BillingAddressDropdown: Display text: $displayText');
    return displayText;
  }

  String? _formatAddress(AddressDto address) {
    final parts =
        [
          address.address1,
          address.address2,
          address.city,
          address.stateProvinceName,
        ].where((value) => value != null && value.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(', ');
  }

  void _showDropdown() {
    if (_overlayEntry != null) return;

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder:
          (context) => Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 4),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  decoration: BoxDecoration(
                    color: AyarTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: ListView(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          children: [
                            // Add new address option
                            InkWell(
                              onTap: () async {
                                _hideDropdown();
                                await _handleAddAddress();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AyarTheme.gold,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        size: 14,
                                        color: AyarTheme.gold,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Add New Billing Address',
                                        style: AyarTheme.body.copyWith(
                                          color: AyarTheme.gold,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (widget.addresses.isNotEmpty)
                              const Divider(
                                color: Color(0xFF555555),
                                height: 1,
                                thickness: 1,
                              ),
                            // Existing addresses
                            ...widget.addresses.map((address) {
                              final isSelected =
                                  address.id == widget.selectedAddressId;
                              return Column(
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      _hideDropdown();
                                      widget.onAddressSelected(address.id);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          // Radio button
                                          Container(
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color:
                                                    isSelected
                                                        ? AyarTheme.gold
                                                        : Colors.white54,
                                                width: 1.5,
                                              ),
                                            ),
                                            child:
                                                isSelected
                                                    ? Center(
                                                      child: Container(
                                                        width: 10,
                                                        height: 10,
                                                        decoration:
                                                            const BoxDecoration(
                                                              color:
                                                                  AyarTheme
                                                                      .gold,
                                                              shape:
                                                                  BoxShape
                                                                      .circle,
                                                            ),
                                                      ),
                                                    )
                                                    : null,
                                          ),
                                          const SizedBox(width: 12),
                                          // Address details
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  address.phoneNumber ??
                                                      '${address.firstName ?? ''} ${address.lastName ?? ''}'
                                                          .trim(),
                                                  style: AyarTheme.body
                                                      .copyWith(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 18,
                                                      ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                if ((address
                                                            .addressLine
                                                            ?.isNotEmpty ==
                                                        true) ||
                                                    _formatAddress(address) !=
                                                        null)
                                                  Padding(
                                                    padding: const EdgeInsets.only(
                                                      top:
                                                          1, // Reduced vertical space
                                                    ),
                                                    child: Text(
                                                      address.addressLine ??
                                                          (_formatAddress(
                                                                address,
                                                              ) ??
                                                              ''),
                                                      style: AyarTheme.body
                                                          .copyWith(
                                                            color:
                                                                Colors.white70,
                                                            fontSize: 18.sp,
                                                          ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          // Edit button
                                          TextButton(
                                            onPressed: () async {
                                              _hideDropdown();
                                              await _handleEditAddress(address);
                                            },
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: Text(
                                              'Edit',
                                              style: AyarTheme.body.copyWith(
                                                color: AyarTheme.gold,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (address != widget.addresses.last)
                                    const Divider(
                                      color: Color(0xFF555555),
                                      height: 1,
                                      thickness: 1,
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }

  Future<void> _handleAddAddress() async {
    final request = await AddressBottomSheet.show(context);
    if (request == null) return;

    // Create a new request with id: 0 for adding new address
    final billingRequest = AddressRequest(
      id: 0,
      firstName: request.firstName,
      lastName: request.lastName,
      email: request.email,
      company: request.company,
      countryId: request.countryId,
      stateProvinceId: request.stateProvinceId,
      county: request.county,
      city: request.city,
      address1: request.address1,
      address2: request.address2,
      zipPostalCode: request.zipPostalCode,
      phoneNumber: request.phoneNumber,
      faxNumber: request.faxNumber,
    );

    final success = await widget.onAddressSaved(request: billingRequest);
    if (success && mounted) {
      // After adding, the addresses will be reloaded
      // The newly added address will be selected if it's the only one
      // or we can select the first one if none was selected
    }
  }

  Future<void> _handleEditAddress(AddressDto address) async {
    final customerAddress = _customerAddressFromDto(address);
    final request = await AddressBottomSheet.show(
      context,
      address: customerAddress,
    );
    if (request == null) return;

    // Create a new request with id: 0 since billingAddressId identifies the address
    final billingRequest = AddressRequest(
      id: 0, // Set to 0 since billingAddressId identifies which address to update
      firstName: request.firstName,
      lastName: request.lastName,
      email: request.email,
      company: request.company,
      countryId: request.countryId,
      stateProvinceId: request.stateProvinceId,
      county: request.county,
      city: request.city,
      address1: request.address1,
      address2: request.address2,
      zipPostalCode: request.zipPostalCode,
      phoneNumber: request.phoneNumber,
      faxNumber: request.faxNumber,
    );

    final success = await widget.onAddressSaved(
      addressId: address.id,
      request: billingRequest,
    );
    if (success && mounted) {
      // Keep the same address selected after edit
      widget.onAddressSelected(address.id);
    }
  }

  CustomerAddress _customerAddressFromDto(AddressDto dto) {
    final osm =
        dto.addressLine ??
        [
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

  @override
  void dispose() {
    _hideDropdown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap:
            widget.loading
                ? null
                : () {
                  if (_overlayEntry == null) {
                    _showDropdown();
                  } else {
                    _hideDropdown();
                  }
                },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AyarTheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _displayText,
                  style: AyarTheme.body.copyWith(
                    color: widget.loading ? Colors.white54 : Colors.white,
                    fontSize: 18,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                _overlayEntry == null
                    ? Icons.keyboard_arrow_down
                    : Icons.keyboard_arrow_up,
                color: Colors.white70,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
