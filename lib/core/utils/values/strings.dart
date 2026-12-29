import '../../../config/locale/app_localizations.dart';

/// Translation-key wrappers. Every getter must have a matching key in
/// `lang/en.json` **and** `lang/ar.json`, or it renders `"<key> not found"`.
///
/// Keep this file and the JSON files in lockstep — that is the whole contract.
abstract class Strings {
  // --- App ---
  static const String _appName = 'app_name';
  static String get appName => _appName.tr;

  // --- Common actions ---
  static const String _ok = 'ok';
  static String get ok => _ok.tr;

  static const String _cancel = 'cancel';
  static String get cancel => _cancel.tr;

  static const String _confirm = 'confirm';
  static String get confirm => _confirm.tr;

  static const String _retry = 'retry';
  static String get retry => _retry.tr;

  static const String _save = 'save';
  static String get save => _save.tr;

  static const String _delete = 'delete';
  static String get delete => _delete.tr;

  static const String _search = 'search';
  static String get search => _search.tr;

  static const String _loading = 'loading';
  static String get loading => _loading.tr;

  // --- Errors / empty states ---
  static const String _noInternetConnection = 'no_internet_connection';
  static String get noInternetConnection => _noInternetConnection.tr;

  static const String _somethingWentWrong = 'something_went_wrong';
  static String get somethingWentWrong => _somethingWentWrong.tr;

  /// The server answered with something the app can't read (HTML error
  /// page, missing fields...). Raw details go to the logs only.
  static const String _unexpectedResponse = 'unexpected_response';
  static String get unexpectedResponse => _unexpectedResponse.tr;

  static const String _requestCancelled = 'request_cancelled';
  static String get requestCancelled => _requestCancelled.tr;

  static const String _noDataFound = 'no_data_found';
  static String get noDataFound => _noDataFound.tr;

  static const String _noResults = 'no_results';
  static String get noResults => _noResults.tr;

  // --- Settings ---
  static const String _language = 'language';
  static String get language => _language.tr;

  static const String _english = 'english';
  static String get english => _english.tr;

  static const String _arabic = 'arabic';
  static String get arabic => _arabic.tr;

  static const String _settings = 'settings';
  static String get settings => _settings.tr;

  static const String _theme = 'theme';
  static String get theme => _theme.tr;

  static const String _lightMode = 'light_mode';
  static String get lightMode => _lightMode.tr;

  static const String _darkMode = 'dark_mode';
  static String get darkMode => _darkMode.tr;

  static const String _systemMode = 'system_mode';
  static String get systemMode => _systemMode.tr;

  // --- Validation ---
  static const String _fieldRequired = 'field_required';
  static String get fieldRequired => _fieldRequired.tr;

  static const String _invalidEmail = 'invalid_email';
  static String get invalidEmail => _invalidEmail.tr;

  static const String _invalidPhone = 'invalid_phone';
  static String get invalidPhone => _invalidPhone.tr;

  static const String _invalidName = 'invalid_name';
  static String get invalidName => _invalidName.tr;

  static const String _invalidNumbers = 'invalid_numbers';
  static String get invalidNumbers => _invalidNumbers.tr;

  static const String _passwordTooShort = 'password_too_short';
  static String get passwordTooShort => _passwordTooShort.tr;

  static const String _passwordsDoNotMatch = 'passwords_do_not_match';
  static String get passwordsDoNotMatch => _passwordsDoNotMatch.tr;

  // --- Profile screen ---
  static const String _profileTitle = 'profile_title';
  static String get profileTitle => _profileTitle.tr;

  static const String _storeNameLabel = 'store_name_label';
  static String get storeNameLabel => _storeNameLabel.tr;

  static const String _categoryLabel = 'category_label';
  static String get categoryLabel => _categoryLabel.tr;

  static const String _storeDescriptionLabel = 'store_description_label';
  static String get storeDescriptionLabel => _storeDescriptionLabel.tr;

  static const String _contactNumberLabel = 'contact_number_label';
  static String get contactNumberLabel => _contactNumberLabel.tr;

  static const String _addressLabel = 'address_label';
  static String get addressLabel => _addressLabel.tr;

  static const String _categoryRestaurants = 'category_restaurants';
  static String get categoryRestaurants => _categoryRestaurants.tr;

  static const String _categoryCafes = 'category_cafes';
  static String get categoryCafes => _categoryCafes.tr;

  static const String _categorySweets = 'category_sweets';
  static String get categorySweets => _categorySweets.tr;

  static const String _categoryGrocery = 'category_grocery';
  static String get categoryGrocery => _categoryGrocery.tr;

  static const String _freeTrialBanner = 'free_trial_banner';
  static String get freeTrialBanner => _freeTrialBanner.tr;

  static const String _mapPickerComingSoon = 'map_picker_coming_soon';
  static String get mapPickerComingSoon => _mapPickerComingSoon.tr;

  static const String _profileSavedSuccess = 'profile_saved_success';
  static String get profileSavedSuccess => _profileSavedSuccess.tr;

  static const String _noChangesToSave = 'no_changes_to_save';
  static String get noChangesToSave => _noChangesToSave.tr;

  static const String _storePhoneLabel = 'store_phone_label';
  static String get storePhoneLabel => _storePhoneLabel.tr;

  static const String _storeEmailLabel = 'store_email_label';
  static String get storeEmailLabel => _storeEmailLabel.tr;

  static const String _chooseAppLanguage = 'choose_app_language';
  static String get chooseAppLanguage => _chooseAppLanguage.tr;

  static const String _logoutConfirmTitle = 'logout_confirm_title';
  static String get logoutConfirmTitle => _logoutConfirmTitle.tr;

  static const String _logoutConfirmMessage = 'logout_confirm_message';
  static String get logoutConfirmMessage => _logoutConfirmMessage.tr;

  // --- Home ---
  static const String _goodMorning = 'good_morning';
  static String get goodMorning => _goodMorning.tr;

  static const String _goodEvening = 'good_evening';
  static String get goodEvening => _goodEvening.tr;

  static const String _storeOpen = 'store_open';
  static String get storeOpen => _storeOpen.tr;

  static const String _storeClosed = 'store_closed';
  static String get storeClosed => _storeClosed.tr;

  static const String _todaysOrders = 'todays_orders';
  static String get todaysOrders => _todaysOrders.tr;

  static const String _newOrders = 'new_orders';
  static String get newOrders => _newOrders.tr;

  static const String _todaysRevenue = 'todays_revenue';
  static String get todaysRevenue => _todaysRevenue.tr;

  static const String _processingOrders = 'processing_orders';
  static String get processingOrders => _processingOrders.tr;

  static const String _needsAttention = 'needs_attention';
  static String get needsAttention => _needsAttention.tr;

  static const String _viewAll = 'view_all';
  static String get viewAll => _viewAll.tr;

  static const String _waitingForAcceptance = 'waiting_for_acceptance';
  static String get waitingForAcceptance => _waitingForAcceptance.tr;

  static const String _openOrders = 'open_orders';
  static String get openOrders => _openOrders.tr;

  static const String _processingOrdersTitle = 'processing_orders_title';
  static String get processingOrdersTitle => _processingOrdersTitle.tr;

  static const String _notifyDriverWhenReady = 'notify_driver_when_ready';
  static String get notifyDriverWhenReady => _notifyDriverWhenReady.tr;

  static const String _view = 'view';
  static String get view => _view.tr;

  static const String _nothingNeedsAttention = 'nothing_needs_attention';
  static String get nothingNeedsAttention => _nothingNeedsAttention.tr;

  // --- Orders ---
  static const String _orderHistory = 'order_history';
  static String get orderHistory => _orderHistory.tr;

  static const String _export = 'export';
  static String get export => _export.tr;

  static const String _exportComingSoon = 'export_coming_soon';
  static String get exportComingSoon => _exportComingSoon.tr;

  static const String _searchOrderNumber = 'search_order_number';
  static String get searchOrderNumber => _searchOrderNumber.tr;

  static const String _allOrders = 'all_orders';
  static String get allOrders => _allOrders.tr;

  static const String _completed = 'completed';
  static String get completed => _completed.tr;

  static const String _cancelled = 'cancelled';
  static String get cancelled => _cancelled.tr;

  static const String _today = 'today';
  static String get today => _today.tr;

  static const String _yesterday = 'yesterday';
  static String get yesterday => _yesterday.tr;

  static const String _itemsPlural = 'items_plural';
  static String get itemsPlural => _itemsPlural.tr;

  static const String _itemSingular = 'item_singular';
  static String get itemSingular => _itemSingular.tr;

  static const String _delivered = 'delivered';
  static String get delivered => _delivered.tr;

  static const String _cancelledStatus = 'cancelled_status';
  static String get cancelledStatus => _cancelledStatus.tr;

  static const String _processingStatus = 'processing_status';
  static String get processingStatus => _processingStatus.tr;

  static const String _newStatus = 'new_status';
  static String get newStatus => _newStatus.tr;

  static const String _newOrdersTitle = 'new_orders_title';
  static String get newOrdersTitle => _newOrdersTitle.tr;

  static const String _waiting = 'waiting';
  static String get waiting => _waiting.tr;

  static const String _directFromCustomer = 'direct_from_customer';
  static String get directFromCustomer => _directFromCustomer.tr;

  static const String _managementMonitors = 'management_monitors';
  static String get managementMonitors => _managementMonitors.tr;

  static const String _customerNote = 'customer_note';
  static String get customerNote => _customerNote.tr;

  static const String _acceptAndStart = 'accept_and_start';
  static String get acceptAndStart => _acceptAndStart.tr;

  static const String _rejectOrder = 'reject_order';
  static String get rejectOrder => _rejectOrder.tr;

  static const String _afterPressing = 'after_pressing';
  static String get afterPressing => _afterPressing.tr;

  static const String _readyForPickupQuoted = 'ready_for_pickup_quoted';
  static String get readyForPickupQuoted => _readyForPickupQuoted.tr;

  static const String _systemWillNotifyDriver = 'system_will_notify_driver';
  static String get systemWillNotifyDriver => _systemWillNotifyDriver.tr;

  static const String _customerPrefix = 'customer_prefix';
  static String get customerPrefix => _customerPrefix.tr;

  static const String _activeOrdersTitle = 'active_orders_title';
  static String get activeOrdersTitle => _activeOrdersTitle.tr;

  static const String _ordersCount = 'orders_count';
  static String get ordersCount => _ordersCount.tr;

  static const String _acceptOrder = 'accept_order';
  static String get acceptOrder => _acceptOrder.tr;

  static const String _startPreparing = 'start_preparing';
  static String get startPreparing => _startPreparing.tr;

  static const String _viewDetails = 'view_details';
  static String get viewDetails => _viewDetails.tr;

  static const String _loadMore = 'load_more';
  static String get loadMore => _loadMore.tr;

  static const String _noNewOrders = 'no_new_orders';
  static String get noNewOrders => _noNewOrders.tr;

  static const String _noActiveOrders = 'no_active_orders';
  static String get noActiveOrders => _noActiveOrders.tr;

  static const String _noOrdersYet = 'no_orders_yet';
  static String get noOrdersYet => _noOrdersYet.tr;

  static const String _orderAccepted = 'order_accepted';
  static String get orderAccepted => _orderAccepted.tr;

  static const String _orderRejected = 'order_rejected';
  static String get orderRejected => _orderRejected.tr;

  static const String _cancelOrder = 'cancel_order';
  static String get cancelOrder => _cancelOrder.tr;

  static const String _cancelOrderTitle = 'cancel_order_title';
  static String get cancelOrderTitle => _cancelOrderTitle.tr;

  static const String _cancelReasonLabel = 'cancel_reason_label';
  static String get cancelReasonLabel => _cancelReasonLabel.tr;

  static const String _cancelReasonCustomerRequest =
      'cancel_reason_customer_request';
  static String get cancelReasonCustomerRequest =>
      _cancelReasonCustomerRequest.tr;

  static const String _orderCancelled = 'order_cancelled';
  static String get orderCancelled => _orderCancelled.tr;

  static const String _orderUpdated = 'order_updated';
  static String get orderUpdated => _orderUpdated.tr;

  static const String _orderConflict = 'order_conflict';
  static String get orderConflict => _orderConflict.tr;

  static const String _retryDispatch = 'retry_dispatch';
  static String get retryDispatch => _retryDispatch.tr;

  static const String _dispatchRetried = 'dispatch_retried';
  static String get dispatchRetried => _dispatchRetried.tr;

  static const String _noDriverAccepted = 'no_driver_accepted';
  static String get noDriverAccepted => _noDriverAccepted.tr;

  static const String _orderDetailsTitle = 'order_details_title';
  static String get orderDetailsTitle => _orderDetailsTitle.tr;

  static const String _orderItems = 'order_items';
  static String get orderItems => _orderItems.tr;

  static const String _deliveryFee = 'delivery_fee';
  static String get deliveryFee => _deliveryFee.tr;

  static const String _orderTotal = 'order_total';
  static String get orderTotal => _orderTotal.tr;

  static const String _customerLabel = 'customer_label';
  static String get customerLabel => _customerLabel.tr;

  static const String _deliveryAddressLabel = 'delivery_address_label';
  static String get deliveryAddressLabel => _deliveryAddressLabel.tr;

  static const String _paymentMethodLabel = 'payment_method_label';
  static String get paymentMethodLabel => _paymentMethodLabel.tr;

  static const String _paymentCash = 'payment_cash';
  static String get paymentCash => _paymentCash.tr;

  static const String _paymentOnline = 'payment_online';
  static String get paymentOnline => _paymentOnline.tr;

  static const String _rejectOrderTitle = 'reject_order_title';
  static String get rejectOrderTitle => _rejectOrderTitle.tr;

  static const String _rejectReasonLabel = 'reject_reason_label';
  static String get rejectReasonLabel => _rejectReasonLabel.tr;

  static const String _rejectReasonItemUnavailable =
      'reject_reason_item_unavailable';
  static String get rejectReasonItemUnavailable =>
      _rejectReasonItemUnavailable.tr;

  static const String _rejectReasonStoreBusy = 'reject_reason_store_busy';
  static String get rejectReasonStoreBusy => _rejectReasonStoreBusy.tr;

  static const String _rejectReasonStoreClosing = 'reject_reason_store_closing';
  static String get rejectReasonStoreClosing => _rejectReasonStoreClosing.tr;

  static const String _rejectReasonOther = 'reject_reason_other';
  static String get rejectReasonOther => _rejectReasonOther.tr;

  static const String _rejectNoteHint = 'reject_note_hint';
  static String get rejectNoteHint => _rejectNoteHint.tr;

  // --- Order statuses ---
  static const String _statusAccepted = 'status_accepted';
  static String get statusAccepted => _statusAccepted.tr;

  static const String _statusPreparing = 'status_preparing';
  static String get statusPreparing => _statusPreparing.tr;

  static const String _statusReadyForPickup = 'status_ready_for_pickup';
  static String get statusReadyForPickup => _statusReadyForPickup.tr;

  static const String _statusDispatching = 'status_dispatching';
  static String get statusDispatching => _statusDispatching.tr;

  static const String _statusDriverAssigned = 'status_driver_assigned';
  static String get statusDriverAssigned => _statusDriverAssigned.tr;

  static const String _statusPickedUp = 'status_picked_up';
  static String get statusPickedUp => _statusPickedUp.tr;

  static const String _statusOutForDelivery = 'status_out_for_delivery';
  static String get statusOutForDelivery => _statusOutForDelivery.tr;

  static const String _statusRejected = 'status_rejected';
  static String get statusRejected => _statusRejected.tr;

  static const String _statusAssignmentFailed = 'status_assignment_failed';
  static String get statusAssignmentFailed => _statusAssignmentFailed.tr;

  static const String _statusRefunded = 'status_refunded';
  static String get statusRefunded => _statusRefunded.tr;

  static const String _statusUnknown = 'status_unknown';
  static String get statusUnknown => _statusUnknown.tr;

  // --- Menu ---
  static const String _menuManagement = 'menu_management';
  static String get menuManagement => _menuManagement.tr;

  static const String _addProduct = 'add_product';
  static String get addProduct => _addProduct.tr;

  static const String _searchProduct = 'search_product';
  static String get searchProduct => _searchProduct.tr;

  static const String _available = 'available';
  static String get available => _available.tr;

  static const String _unavailable = 'unavailable';
  static String get unavailable => _unavailable.tr;

  static const String _additions = 'additions';
  static String get additions => _additions.tr;

  static const String _size = 'size';
  static String get size => _size.tr;

  static const String _editProduct = 'edit_product';
  static String get editProduct => _editProduct.tr;

  static const String _tip = 'tip';
  static String get tip => _tip.tr;

  static const String _pauseProductTip = 'pause_product_tip';
  static String get pauseProductTip => _pauseProductTip.tr;

  static const String _addProductTitle = 'add_product_title';
  static String get addProductTitle => _addProductTitle.tr;

  static const String _productImage = 'product_image';
  static String get productImage => _productImage.tr;

  static const String _productName = 'product_name';
  static String get productName => _productName.tr;

  static const String _productPrice = 'product_price';
  static String get productPrice => _productPrice.tr;

  static const String _productDescription = 'product_description';
  static String get productDescription => _productDescription.tr;

  static const String _productCategory = 'product_category';
  static String get productCategory => _productCategory.tr;

  static const String _selectProductCategory = 'select_product_category';
  static String get selectProductCategory => _selectProductCategory.tr;

  static const String _noProductCategories = 'no_product_categories';
  static String get noProductCategories => _noProductCategories.tr;

  static const String _invalidPrice = 'invalid_price';
  static String get invalidPrice => _invalidPrice.tr;

  static const String _saveProduct = 'save_product';
  static String get saveProduct => _saveProduct.tr;

  static const String _saveChanges = 'save_changes';
  static String get saveChanges => _saveChanges.tr;

  static const String _productCreated = 'product_created';
  static String get productCreated => _productCreated.tr;

  static const String _productUpdated = 'product_updated';
  static String get productUpdated => _productUpdated.tr;

  static const String _productSavedStatusFailed = 'product_saved_status_failed';
  static String get productSavedStatusFailed => _productSavedStatusFailed.tr;

  static const String _deleteProduct = 'delete_product';
  static String get deleteProduct => _deleteProduct.tr;

  static const String _deleteProductConfirmTitle =
      'delete_product_confirm_title';
  static String get deleteProductConfirmTitle => _deleteProductConfirmTitle.tr;

  static const String _deleteProductConfirmMessage =
      'delete_product_confirm_message';
  static String get deleteProductConfirmMessage =>
      _deleteProductConfirmMessage.tr;

  static const String _productDeleted = 'product_deleted';
  static String get productDeleted => _productDeleted.tr;

  static const String _productLinkedToOrders = 'product_linked_to_orders';
  static String get productLinkedToOrders => _productLinkedToOrders.tr;

  static const String _noProductsYet = 'no_products_yet';
  static String get noProductsYet => _noProductsYet.tr;

  static const String _noProductsHint = 'no_products_hint';
  static String get noProductsHint => _noProductsHint.tr;

  // --- Hours ---
  static const String _workingHours = 'working_hours';
  static String get workingHours => _workingHours.tr;

  static const String _riyadhTime = 'riyadh_time';
  static String get riyadhTime => _riyadhTime.tr;

  /// Contains `{timezone}`.
  static const String _timezoneNamed = 'timezone_named';
  static String get timezoneNamed => _timezoneNamed.tr;

  static const String _hoursEditHint = 'hours_edit_hint';
  static String get hoursEditHint => _hoursEditHint.tr;

  static const String _saveWorkingHours = 'save_working_hours';
  static String get saveWorkingHours => _saveWorkingHours.tr;

  static const String _workingHoursSaved = 'working_hours_saved';
  static String get workingHoursSaved => _workingHoursSaved.tr;

  static const String _saturday = 'saturday';
  static String get saturday => _saturday.tr;

  static const String _sunday = 'sunday';
  static String get sunday => _sunday.tr;

  static const String _monday = 'monday';
  static String get monday => _monday.tr;

  static const String _tuesday = 'tuesday';
  static String get tuesday => _tuesday.tr;

  static const String _wednesday = 'wednesday';
  static String get wednesday => _wednesday.tr;

  static const String _thursday = 'thursday';
  static String get thursday => _thursday.tr;

  static const String _friday = 'friday';
  static String get friday => _friday.tr;

  static const String _closed = 'closed';
  static String get closed => _closed.tr;

  // --- Nav ---
  static const String _navHome = 'nav_home';
  static String get navHome => _navHome.tr;

  static const String _navOrders = 'nav_orders';
  static String get navOrders => _navOrders.tr;

  static const String _navMenu = 'nav_menu';
  static String get navMenu => _navMenu.tr;

  static const String _navHours = 'nav_hours';
  static String get navHours => _navHours.tr;

  static const String _navProfile = 'nav_profile';
  static String get navProfile => _navProfile.tr;

  // --- Auth ---
  static const String _resendCode = 'resend_code';
  static String get resendCode => _resendCode.tr;

  static const String _mobileNumber = 'mobile_number';
  static String get mobileNumber => _mobileNumber.tr;

  static const String _welcome = 'welcome';
  static String get welcome => _welcome.tr;

  static const String _loginToManageStore = 'login_to_manage_store';
  static String get loginToManageStore => _loginToManageStore.tr;

  static const String _enterNewPassword = 'enter_new_password';
  static String get enterNewPassword => _enterNewPassword.tr;

  static const String _confirmPasswordError = 'confirm_password_error';
  static String get confirmPasswordError => _confirmPasswordError.tr;

  static const String _passwordUpdatedSuccess = 'password_updated_success';
  static String get passwordUpdatedSuccess => _passwordUpdatedSuccess.tr;

  static const String _newPassword = 'new_password';
  static String get newPassword => _newPassword.tr;

  static const String _enterNewPasswordSubtitle = 'enter_new_password_subtitle';
  static String get enterNewPasswordSubtitle => _enterNewPasswordSubtitle.tr;

  static const String _confirmPassword = 'confirm_password';
  static String get confirmPassword => _confirmPassword.tr;

  static const String _setPassword = 'set_password';
  static String get setPassword => _setPassword.tr;

  static const String _enterFullCode = 'enter_full_code';
  static String get enterFullCode => _enterFullCode.tr;

  static const String _verificationCode = 'verification_code';
  static String get verificationCode => _verificationCode.tr;

  static const String _codeResent = 'code_resent';
  static String get codeResent => _codeResent.tr;

  static const String _enterPassword = 'enter_password';
  static String get enterPassword => _enterPassword.tr;

  static const String _password = 'password';
  static String get password => _password.tr;

  static const String _login = 'login';
  static String get login => _login.tr;

  static const String _forgotPassword = 'forgot_password';
  static String get forgotPassword => _forgotPassword.tr;

  static const String _sendVerificationCode = 'send_verification_code';
  static String get sendVerificationCode => _sendVerificationCode.tr;

  static const String _logout = 'logout';
  static String get logout => _logout.tr;

  // --- Auth: email login, registration, approval ---
  static const String _email = 'email';
  static String get email => _email.tr;

  static const String _enterEmail = 'enter_email';
  static String get enterEmail => _enterEmail.tr;

  static const String _enterEmailToReset = 'enter_email_to_reset';
  static String get enterEmailToReset => _enterEmailToReset.tr;

  static const String _enterCodeSentToEmail = 'enter_code_sent_to_email';
  static String get enterCodeSentToEmail => _enterCodeSentToEmail.tr;

  static const String _noAccount = 'no_account';
  static String get noAccount => _noAccount.tr;

  static const String _createStoreAccount = 'create_store_account';
  static String get createStoreAccount => _createStoreAccount.tr;

  static const String _registerTitle = 'register_title';
  static String get registerTitle => _registerTitle.tr;

  static const String _registerSubtitle = 'register_subtitle';
  static String get registerSubtitle => _registerSubtitle.tr;

  static const String _ownerInfoSection = 'owner_info_section';
  static String get ownerInfoSection => _ownerInfoSection.tr;

  static const String _firstName = 'first_name';
  static String get firstName => _firstName.tr;

  static const String _lastName = 'last_name';
  static String get lastName => _lastName.tr;

  static const String _storeInfoSection = 'store_info_section';
  static String get storeInfoSection => _storeInfoSection.tr;

  static const String _storeLocationSection = 'store_location_section';
  static String get storeLocationSection => _storeLocationSection.tr;

  static const String _selectCategory = 'select_category';
  static String get selectCategory => _selectCategory.tr;

  static const String _categoryRequired = 'category_required';
  static String get categoryRequired => _categoryRequired.tr;

  static const String _noCategoriesAvailable = 'no_categories_available';
  static String get noCategoriesAvailable => _noCategoriesAvailable.tr;

  static const String _categoryManagedByAdmin = 'category_managed_by_admin';
  static String get categoryManagedByAdmin => _categoryManagedByAdmin.tr;

  static const String _categoryNotSet = 'category_not_set';
  static String get categoryNotSet => _categoryNotSet.tr;

  static const String _deliveryTimeSection = 'delivery_time_section';
  static String get deliveryTimeSection => _deliveryTimeSection.tr;

  static const String _minDeliveryTime = 'min_delivery_time';
  static String get minDeliveryTime => _minDeliveryTime.tr;

  static const String _maxDeliveryTime = 'max_delivery_time';
  static String get maxDeliveryTime => _maxDeliveryTime.tr;

  static const String _deliveryTimeUnit = 'delivery_time_unit';
  static String get deliveryTimeUnit => _deliveryTimeUnit.tr;

  static const String _unitMinutes = 'unit_minutes';
  static String get unitMinutes => _unitMinutes.tr;

  static const String _unitHours = 'unit_hours';
  static String get unitHours => _unitHours.tr;

  static const String _unitDays = 'unit_days';
  static String get unitDays => _unitDays.tr;

  static const String _storeLogo = 'store_logo';
  static String get storeLogo => _storeLogo.tr;

  static const String _coverPhotoOptional = 'cover_photo_optional';
  static String get coverPhotoOptional => _coverPhotoOptional.tr;

  static const String _tapToChooseImage = 'tap_to_choose_image';
  static String get tapToChooseImage => _tapToChooseImage.tr;

  static const String _logoRequired = 'logo_required';
  static String get logoRequired => _logoRequired.tr;

  static const String _maxDeliveryLessThanMin = 'max_delivery_less_than_min';
  static String get maxDeliveryLessThanMin => _maxDeliveryLessThanMin.tr;

  static const String _passwordRequirements = 'password_requirements';
  static String get passwordRequirements => _passwordRequirements.tr;

  static const String _invalidNumber = 'invalid_number';
  static String get invalidNumber => _invalidNumber.tr;

  static const String _submitApplication = 'submit_application';
  static String get submitApplication => _submitApplication.tr;

  static const String _registrationSubmitted = 'registration_submitted';
  static String get registrationSubmitted => _registrationSubmitted.tr;

  static const String _accountPendingTitle = 'account_pending_title';
  static String get accountPendingTitle => _accountPendingTitle.tr;

  static const String _accountPendingBody = 'account_pending_body';
  static String get accountPendingBody => _accountPendingBody.tr;

  static const String _accountRejectedTitle = 'account_rejected_title';
  static String get accountRejectedTitle => _accountRejectedTitle.tr;

  static const String _accountRejectedBody = 'account_rejected_body';
  static String get accountRejectedBody => _accountRejectedBody.tr;

  static const String _backToLogin = 'back_to_login';
  static String get backToLogin => _backToLogin.tr;

  static const String _pickStoreLocation = 'pick_store_location';
  static String get pickStoreLocation => _pickStoreLocation.tr;

  static const String _moveMapToPlacePin = 'move_map_to_place_pin';
  static String get moveMapToPlacePin => _moveMapToPlacePin.tr;

  static const String _confirmLocation = 'confirm_location';
  static String get confirmLocation => _confirmLocation.tr;

  static const String _locationRequired = 'location_required';
  static String get locationRequired => _locationRequired.tr;

  static const String _mapUnavailable = 'map_unavailable';
  static String get mapUnavailable => _mapUnavailable.tr;

  static const String _locationServiceDisabled = 'location_service_disabled';
  static String get locationServiceDisabled => _locationServiceDisabled.tr;

  static const String _locationPermissionDenied = 'location_permission_denied';
  static String get locationPermissionDenied => _locationPermissionDenied.tr;

  static const String _locationPermissionDeniedForever =
      'location_permission_denied_forever';
  static String get locationPermissionDeniedForever =>
      _locationPermissionDeniedForever.tr;

  static const String _locationUnavailable = 'location_unavailable';
  static String get locationUnavailable => _locationUnavailable.tr;

  // --- Splash / onboarding ---
  static const String _splashTagline = 'splash_tagline';
  static String get splashTagline => _splashTagline.tr;

  static const String _onboardingSkip = 'onboarding_skip';
  static String get onboardingSkip => _onboardingSkip.tr;

  static const String _onboardingNext = 'onboarding_next';
  static String get onboardingNext => _onboardingNext.tr;

  static const String _onboardingGetStarted = 'onboarding_get_started';
  static String get onboardingGetStarted => _onboardingGetStarted.tr;

  static const String _onboardingOrdersTitle = 'onboarding_orders_title';
  static String get onboardingOrdersTitle => _onboardingOrdersTitle.tr;

  static const String _onboardingOrdersBody = 'onboarding_orders_body';
  static String get onboardingOrdersBody => _onboardingOrdersBody.tr;

  static const String _onboardingMenuTitle = 'onboarding_menu_title';
  static String get onboardingMenuTitle => _onboardingMenuTitle.tr;

  static const String _onboardingMenuBody = 'onboarding_menu_body';
  static String get onboardingMenuBody => _onboardingMenuBody.tr;

  static const String _onboardingStoreTitle = 'onboarding_store_title';
  static String get onboardingStoreTitle => _onboardingStoreTitle.tr;

  static const String _onboardingStoreBody = 'onboarding_store_body';
  static String get onboardingStoreBody => _onboardingStoreBody.tr;

  // --- Account status (pending screen) ---
  static const String _accountSuspendedTitle = 'account_suspended_title';
  static String get accountSuspendedTitle => _accountSuspendedTitle.tr;

  static const String _accountSuspendedBody = 'account_suspended_body';
  static String get accountSuspendedBody => _accountSuspendedBody.tr;

  static const String _accountStatusUnchanged = 'account_status_unchanged';
  static String get accountStatusUnchanged => _accountStatusUnchanged.tr;

  static const String _rejectionReasonPrefix = 'rejection_reason_prefix';
  static String get rejectionReasonPrefix => _rejectionReasonPrefix.tr;

  static const String _checkAgain = 'check_again';
  static String get checkAgain => _checkAgain.tr;

  // --- Help & legal ---
  static const String _helpAndLegal = 'help_and_legal';
  static String get helpAndLegal => _helpAndLegal.tr;

  static const String _callSupport = 'call_support';
  static String get callSupport => _callSupport.tr;

  static const String _whatsappSupport = 'whatsapp_support';
  static String get whatsappSupport => _whatsappSupport.tr;

  static const String _emailSupport = 'email_support';
  static String get emailSupport => _emailSupport.tr;

  static const String _privacyPolicy = 'privacy_policy';
  static String get privacyPolicy => _privacyPolicy.tr;

  static const String _termsOfService = 'terms_of_service';
  static String get termsOfService => _termsOfService.tr;

  static const String _linkOpenFailed = 'link_open_failed';
  static String get linkOpenFailed => _linkOpenFailed.tr;

  // --- Account deletion ---
  static const String _deleteAccount = 'delete_account';
  static String get deleteAccount => _deleteAccount.tr;

  static const String _deleteAccountTitle = 'delete_account_title';
  static String get deleteAccountTitle => _deleteAccountTitle.tr;

  static const String _deleteAccountMessage = 'delete_account_message';
  static String get deleteAccountMessage => _deleteAccountMessage.tr;

  static const String _deleteAccountReasonHint = 'delete_account_reason_hint';
  static String get deleteAccountReasonHint => _deleteAccountReasonHint.tr;

  static const String _typeToConfirm = 'type_to_confirm';
  static String get typeToConfirm => _typeToConfirm.tr;

  /// What the merchant must type to enable the delete button.
  static const String _deleteConfirmWord = 'delete_confirm_word';
  static String get deleteConfirmWord => _deleteConfirmWord.tr;

  static const String _deletionRequested = 'deletion_requested';
  static String get deletionRequested => _deletionRequested.tr;

  static const String _deletionBlockedOrders = 'deletion_blocked_orders';
  static String get deletionBlockedOrders => _deletionBlockedOrders.tr;

  static const String _deletionBlockedWallet = 'deletion_blocked_wallet';
  static String get deletionBlockedWallet => _deletionBlockedWallet.tr;

  // --- Wallet ---

  static const String _walletTitle = 'wallet_title';
  static String get walletTitle => _walletTitle.tr;

  static const String _availableBalance = 'available_balance';
  static String get availableBalance => _availableBalance.tr;

  static const String _totalEarning = 'total_earning';
  static String get totalEarning => _totalEarning.tr;

  static const String _totalWithdrawn = 'total_withdrawn';
  static String get totalWithdrawn => _totalWithdrawn.tr;

  static const String _pendingWithdraw = 'pending_withdraw';
  static String get pendingWithdraw => _pendingWithdraw.tr;

  static const String _collectedCash = 'collected_cash';
  static String get collectedCash => _collectedCash.tr;

  static const String _requestPayout = 'request_payout';
  static String get requestPayout => _requestPayout.tr;

  static const String _payoutAmount = 'payout_amount';
  static String get payoutAmount => _payoutAmount.tr;

  static const String _submitPayout = 'submit_payout';
  static String get submitPayout => _submitPayout.tr;

  static const String _payoutRequested = 'payout_requested';
  static String get payoutRequested => _payoutRequested.tr;

  static const String _noBalanceToWithdraw = 'no_balance_to_withdraw';
  static String get noBalanceToWithdraw => _noBalanceToWithdraw.tr;

  static const String _payoutHistory = 'payout_history';
  static String get payoutHistory => _payoutHistory.tr;

  static const String _noPayoutsYet = 'no_payouts_yet';
  static String get noPayoutsYet => _noPayoutsYet.tr;

  static const String _withdrawPending = 'withdraw_pending';
  static String get withdrawPending => _withdrawPending.tr;

  static const String _withdrawApproved = 'withdraw_approved';
  static String get withdrawApproved => _withdrawApproved.tr;

  static const String _withdrawDenied = 'withdraw_denied';
  static String get withdrawDenied => _withdrawDenied.tr;

  static const String _withdrawAmountInvalid = 'withdraw_amount_invalid';
  static String get withdrawAmountInvalid => _withdrawAmountInvalid.tr;

  static const String _withdrawAmountTooLow = 'withdraw_amount_too_low';
  static String get withdrawAmountTooLow => _withdrawAmountTooLow.tr;

  static const String _withdrawAmountAboveBalance =
      'withdraw_amount_above_balance';
  static String get withdrawAmountAboveBalance =>
      _withdrawAmountAboveBalance.tr;

  // --- Analytics ---

  static const String _performance = 'performance';
  static String get performance => _performance.tr;

  static const String _last7Days = 'last_7_days';
  static String get last7Days => _last7Days.tr;

  static const String _last30Days = 'last_30_days';
  static String get last30Days => _last30Days.tr;

  static const String _last90Days = 'last_90_days';
  static String get last90Days => _last90Days.tr;

  static const String _totalSales = 'total_sales';
  static String get totalSales => _totalSales.tr;

  static const String _averageOrderValue = 'average_order_value';
  static String get averageOrderValue => _averageOrderValue.tr;

  static const String _ordersInPeriod = 'orders_in_period';
  static String get ordersInPeriod => _ordersInPeriod.tr;

  static const String _otherOrders = 'other_orders';
  static String get otherOrders => _otherOrders.tr;

  static const String _topItems = 'top_items';
  static String get topItems => _topItems.tr;

  static const String _unitsSold = 'units_sold';
  static String get unitsSold => _unitsSold.tr;

  static const String _noSalesInPeriod = 'no_sales_in_period';
  static String get noSalesInPeriod => _noSalesInPeriod.tr;

  // --- Product options ---

  static const String _sizesAndAddOns = 'sizes_and_add_ons';
  static String get sizesAndAddOns => _sizesAndAddOns.tr;

  static const String _sizes = 'sizes';
  static String get sizes => _sizes.tr;

  static const String _sizesHint = 'sizes_hint';
  static String get sizesHint => _sizesHint.tr;

  static const String _optionGroupTitle = 'option_group_title';
  static String get optionGroupTitle => _optionGroupTitle.tr;

  static const String _sizeTitleDefault = 'size_title_default';
  static String get sizeTitleDefault => _sizeTitleDefault.tr;

  static const String _sizeNameHint = 'size_name_hint';
  static String get sizeNameHint => _sizeNameHint.tr;

  static const String _addSize = 'add_size';
  static String get addSize => _addSize.tr;

  static const String _addOns = 'add_ons';
  static String get addOns => _addOns.tr;

  static const String _addOnsHint = 'add_ons_hint';
  static String get addOnsHint => _addOnsHint.tr;

  static const String _addOnNameHint = 'add_on_name_hint';
  static String get addOnNameHint => _addOnNameHint.tr;

  static const String _addAddOn = 'add_add_on';
  static String get addAddOn => _addAddOn.tr;

  static const String _optionPrice = 'option_price';
  static String get optionPrice => _optionPrice.tr;

  static const String _removeOption = 'remove_option';
  static String get removeOption => _removeOption.tr;

  static const String _saveOptions = 'save_options';
  static String get saveOptions => _saveOptions.tr;

  static const String _optionsSaved = 'options_saved';
  static String get optionsSaved => _optionsSaved.tr;

  static const String _optionNameRequired = 'option_name_required';
  static String get optionNameRequired => _optionNameRequired.tr;

  static const String _optionPriceInvalid = 'option_price_invalid';
  static String get optionPriceInvalid => _optionPriceInvalid.tr;

  static const String _optionTitleRequired = 'option_title_required';
  static String get optionTitleRequired => _optionTitleRequired.tr;

  static const String _optionDuplicateName = 'option_duplicate_name';
  static String get optionDuplicateName => _optionDuplicateName.tr;

  // --- Pharmacy requests ---

  static const String _pharmacyRequestsTitle = 'pharmacy_requests_title';
  static String get pharmacyRequestsTitle => _pharmacyRequestsTitle.tr;

  static const String _pharmacyShortcutSubtitle = 'pharmacy_shortcut_subtitle';
  static String get pharmacyShortcutSubtitle => _pharmacyShortcutSubtitle.tr;

  static const String _pharmacyRequestPrefix = 'pharmacy_request_prefix';
  static String get pharmacyRequestPrefix => _pharmacyRequestPrefix.tr;

  static const String _noPharmacyRequests = 'no_pharmacy_requests';
  static String get noPharmacyRequests => _noPharmacyRequests.tr;

  static const String _pharmacyAwaitingPrice = 'pharmacy_awaiting_price';
  static String get pharmacyAwaitingPrice => _pharmacyAwaitingPrice.tr;

  static const String _pharmacyWaitingForPrice = 'pharmacy_waiting_for_price';
  static String get pharmacyWaitingForPrice => _pharmacyWaitingForPrice.tr;

  static const String _pharmacyQuoted = 'pharmacy_quoted';
  static String get pharmacyQuoted => _pharmacyQuoted.tr;

  static const String _pharmacyConverted = 'pharmacy_converted';
  static String get pharmacyConverted => _pharmacyConverted.tr;

  static const String _prescriptionAttached = 'prescription_attached';
  static String get prescriptionAttached => _prescriptionAttached.tr;

  static const String _prescription = 'prescription';
  static String get prescription => _prescription.tr;

  static const String _prescriptionLoadFailed = 'prescription_load_failed';
  static String get prescriptionLoadFailed => _prescriptionLoadFailed.tr;

  static const String _customerRequestNote = 'customer_request_note';
  static String get customerRequestNote => _customerRequestNote.tr;

  static const String _priceQuote = 'price_quote';
  static String get priceQuote => _priceQuote.tr;

  static const String _quoteHint = 'quote_hint';
  static String get quoteHint => _quoteHint.tr;

  static const String _quoteWaitingForCustomer = 'quote_waiting_for_customer';
  static String get quoteWaitingForCustomer => _quoteWaitingForCustomer.tr;

  static const String _quoteAmount = 'quote_amount';
  static String get quoteAmount => _quoteAmount.tr;

  static const String _quoteSummary = 'quote_summary';
  static String get quoteSummary => _quoteSummary.tr;

  static const String _quoteSummaryHint = 'quote_summary_hint';
  static String get quoteSummaryHint => _quoteSummaryHint.tr;

  static const String _quoteNote = 'quote_note';
  static String get quoteNote => _quoteNote.tr;

  static const String _quoteNoteHint = 'quote_note_hint';
  static String get quoteNoteHint => _quoteNoteHint.tr;

  static const String _sendQuote = 'send_quote';
  static String get sendQuote => _sendQuote.tr;

  static const String _updateQuote = 'update_quote';
  static String get updateQuote => _updateQuote.tr;

  static const String _quoteSent = 'quote_sent';
  static String get quoteSent => _quoteSent.tr;

  static const String _quoteAmountInvalid = 'quote_amount_invalid';
  static String get quoteAmountInvalid => _quoteAmountInvalid.tr;

  static const String _quoteSummaryRequired = 'quote_summary_required';
  static String get quoteSummaryRequired => _quoteSummaryRequired.tr;

  static const String _pharmacyRequestNotActionable =
      'pharmacy_request_not_actionable';
  static String get pharmacyRequestNotActionable =>
      _pharmacyRequestNotActionable.tr;

  static const String _pharmacyRequestClosed = 'pharmacy_request_closed';
  static String get pharmacyRequestClosed => _pharmacyRequestClosed.tr;

  // --- Notifications ---
  static const String _notificationsTitle = 'notifications_title';
  static String get notificationsTitle => _notificationsTitle.tr;

  static const String _markAllRead = 'mark_all_read';
  static String get markAllRead => _markAllRead.tr;

  static const String _noNotifications = 'no_notifications';
  static String get noNotifications => _noNotifications.tr;

  static const String _noNotificationsHint = 'no_notifications_hint';
  static String get noNotificationsHint => _noNotificationsHint.tr;

  static const String _notificationsEarlier = 'notifications_earlier';
  static String get notificationsEarlier => _notificationsEarlier.tr;

  static const String _notificationViewOrder = 'notification_view_order';
  static String get notificationViewOrder => _notificationViewOrder.tr;

  static const String _notificationKindNewOrder = 'notification_kind_new_order';
  static String get notificationKindNewOrder => _notificationKindNewOrder.tr;

  static const String _notificationKindOrderUpdate =
      'notification_kind_order_update';
  static String get notificationKindOrderUpdate =>
      _notificationKindOrderUpdate.tr;

  static const String _notificationKindDelivery = 'notification_kind_delivery';
  static String get notificationKindDelivery => _notificationKindDelivery.tr;

  static const String _notificationKindWallet = 'notification_kind_wallet';
  static String get notificationKindWallet => _notificationKindWallet.tr;

  static const String _notificationKindGeneral = 'notification_kind_general';
  static String get notificationKindGeneral => _notificationKindGeneral.tr;

  static const String _notificationKindPharmacy = 'notification_kind_pharmacy';
  static String get notificationKindPharmacy => _notificationKindPharmacy.tr;

  static const String _notificationViewPharmacyRequest =
      'notification_view_pharmacy_request';
  static String get notificationViewPharmacyRequest =>
      _notificationViewPharmacyRequest.tr;

  // --- Store availability button ---
  static const String _availabilityLoadFailed = 'availability_load_failed';
  static String get availabilityLoadFailed => _availabilityLoadFailed.tr;

  static const String _availabilityModeOpen = 'availability_mode_open';
  static String get availabilityModeOpen => _availabilityModeOpen.tr;

  static const String _availabilityModeSchedule = 'availability_mode_schedule';
  static String get availabilityModeSchedule => _availabilityModeSchedule.tr;

  static const String _availabilityModeClosed = 'availability_mode_closed';
  static String get availabilityModeClosed => _availabilityModeClosed.tr;

  static const String _availabilityOpenHint = 'availability_open_hint';
  static String get availabilityOpenHint => _availabilityOpenHint.tr;

  static const String _availabilityClosedHint = 'availability_closed_hint';
  static String get availabilityClosedHint => _availabilityClosedHint.tr;

  static const String _availabilityScheduleOpenHint =
      'availability_schedule_open_hint';
  static String get availabilityScheduleOpenHint =>
      _availabilityScheduleOpenHint.tr;

  static const String _availabilityScheduleClosedHint =
      'availability_schedule_closed_hint';
  static String get availabilityScheduleClosedHint =>
      _availabilityScheduleClosedHint.tr;

  static const String _availabilityNoHoursHint = 'availability_no_hours_hint';
  static String get availabilityNoHoursHint => _availabilityNoHoursHint.tr;

  // --- Pharmacy reject & totals ---
  static const String _rejectPharmacyRequestTitle =
      'reject_pharmacy_request_title';
  static String get rejectPharmacyRequestTitle =>
      _rejectPharmacyRequestTitle.tr;

  static const String _rejectPharmacyRequest = 'reject_pharmacy_request';
  static String get rejectPharmacyRequest => _rejectPharmacyRequest.tr;

  static const String _pharmacyRejectMedicineUnavailable =
      'pharmacy_reject_medicine_unavailable';
  static String get pharmacyRejectMedicineUnavailable =>
      _pharmacyRejectMedicineUnavailable.tr;

  static const String _pharmacyRejectPrescriptionUnclear =
      'pharmacy_reject_prescription_unclear';
  static String get pharmacyRejectPrescriptionUnclear =>
      _pharmacyRejectPrescriptionUnclear.tr;

  static const String _pharmacyRejectPrescriptionRequired =
      'pharmacy_reject_prescription_required';
  static String get pharmacyRejectPrescriptionRequired =>
      _pharmacyRejectPrescriptionRequired.tr;

  static const String _pharmacyRequestRejected = 'pharmacy_request_rejected';
  static String get pharmacyRequestRejected => _pharmacyRequestRejected.tr;

  static const String _medicinesAmount = 'medicines_amount';
  static String get medicinesAmount => _medicinesAmount.tr;

  static const String _customerTotal = 'customer_total';
  static String get customerTotal => _customerTotal.tr;

  static const String _viewConvertedOrder = 'view_converted_order';
  static String get viewConvertedOrder => _viewConvertedOrder.tr;

  // --- Cancelled orders ---
  /// Fallback when a refused accept carries no server message.
  static const String _orderNoLongerAcceptable = 'order_no_longer_acceptable';
  static String get orderNoLongerAcceptable => _orderNoLongerAcceptable.tr;

  static const String _pharmacyRejectOtherHint = 'pharmacy_reject_other_hint';
  static String get pharmacyRejectOtherHint => _pharmacyRejectOtherHint.tr;

  static const String _cancelledByLabel = 'cancelled_by_label';
  static String get cancelledByLabel => _cancelledByLabel.tr;

  static const String _cancellationReasonLabel = 'cancellation_reason_label';
  static String get cancellationReasonLabel => _cancellationReasonLabel.tr;

  static const String _cancelledByCustomer = 'cancelled_by_customer';
  static String get cancelledByCustomer => _cancelledByCustomer.tr;

  static const String _cancelledByAdmin = 'cancelled_by_admin';
  static String get cancelledByAdmin => _cancelledByAdmin.tr;

  static const String _cancelledByStore = 'cancelled_by_store';
  static String get cancelledByStore => _cancelledByStore.tr;

  static const String _cancelledByDriver = 'cancelled_by_driver';
  static String get cancelledByDriver => _cancelledByDriver.tr;

  static const String _cancelReasonDeliveryFailed =
      'cancel_reason_delivery_failed';
  static String get cancelReasonDeliveryFailed =>
      _cancelReasonDeliveryFailed.tr;

  // --- Store requests ---
  static const String _storeRequestsTitle = 'store_requests_title';
  static String get storeRequestsTitle => _storeRequestsTitle.tr;

  static const String _storeRequestsAwaitingPrice =
      'store_requests_awaiting_price';
  static String get storeRequestsAwaitingPrice =>
      _storeRequestsAwaitingPrice.tr;

  static const String _storeRequestsOthers = 'store_requests_others';
  static String get storeRequestsOthers => _storeRequestsOthers.tr;

  static const String _storeRequestsShortcutSubtitle =
      'store_requests_shortcut_subtitle';
  static String get storeRequestsShortcutSubtitle =>
      _storeRequestsShortcutSubtitle.tr;

  static const String _storeRequestsWaitingForPrice =
      'store_requests_waiting_for_price';
  static String get storeRequestsWaitingForPrice =>
      _storeRequestsWaitingForPrice.tr;

  static const String _noStoreRequests = 'no_store_requests';
  static String get noStoreRequests => _noStoreRequests.tr;

  static const String _storeRequestPending = 'store_request_pending';
  static String get storeRequestPending => _storeRequestPending.tr;

  static const String _storeRequestQuoted = 'store_request_quoted';
  static String get storeRequestQuoted => _storeRequestQuoted.tr;

  static const String _storeRequestConverted = 'store_request_converted';
  static String get storeRequestConverted => _storeRequestConverted.tr;

  static const String _storeRequestDeclined = 'store_request_declined';
  static String get storeRequestDeclined => _storeRequestDeclined.tr;

  static const String _storeRequestCancelled = 'store_request_cancelled';
  static String get storeRequestCancelled => _storeRequestCancelled.tr;

  static const String _storeRequestExpired = 'store_request_expired';
  static String get storeRequestExpired => _storeRequestExpired.tr;

  static const String _storeRequestText = 'store_request_text';
  static String get storeRequestText => _storeRequestText.tr;

  static const String _storeRequestPhotos = 'store_request_photos';
  static String get storeRequestPhotos => _storeRequestPhotos.tr;

  static const String _storeRequestPhotosAttached =
      'store_request_photos_attached';
  static String get storeRequestPhotosAttached =>
      _storeRequestPhotosAttached.tr;

  static const String _storeRequestPhotoFailed = 'store_request_photo_failed';
  static String get storeRequestPhotoFailed => _storeRequestPhotoFailed.tr;

  static const String _deliveryNoteLabel = 'delivery_note_label';
  static String get deliveryNoteLabel => _deliveryNoteLabel.tr;

  static const String _openInMaps = 'open_in_maps';
  static String get openInMaps => _openInMaps.tr;

  static const String _itemsAmount = 'items_amount';
  static String get itemsAmount => _itemsAmount.tr;

  static const String _storeQuoteAmount = 'store_quote_amount';
  static String get storeQuoteAmount => _storeQuoteAmount.tr;

  static const String _storeQuoteSummary = 'store_quote_summary';
  static String get storeQuoteSummary => _storeQuoteSummary.tr;

  static const String _storeQuoteSummaryHint = 'store_quote_summary_hint';
  static String get storeQuoteSummaryHint => _storeQuoteSummaryHint.tr;

  static const String _storeQuoteHint = 'store_quote_hint';
  static String get storeQuoteHint => _storeQuoteHint.tr;

  static const String _quoteValidMinutes = 'quote_valid_minutes';
  static String get quoteValidMinutes => _quoteValidMinutes.tr;

  static const String _quoteValidMinutesInvalid =
      'quote_valid_minutes_invalid';
  static String get quoteValidMinutesInvalid => _quoteValidMinutesInvalid.tr;

  static const String _quoteExpiresAt = 'quote_expires_at';
  static String get quoteExpiresAt => _quoteExpiresAt.tr;

  static const String _quoteExpiredHint = 'quote_expired_hint';
  static String get quoteExpiredHint => _quoteExpiredHint.tr;

  static const String _storeQuoteWaitingForCustomer =
      'store_quote_waiting_for_customer';
  static String get storeQuoteWaitingForCustomer =>
      _storeQuoteWaitingForCustomer.tr;

  static const String _storeRequestNotActionable =
      'store_request_not_actionable';
  static String get storeRequestNotActionable =>
      _storeRequestNotActionable.tr;

  static const String _storeRequestClosed = 'store_request_closed';
  static String get storeRequestClosed => _storeRequestClosed.tr;

  static const String _storeRequestRejected = 'store_request_rejected';
  static String get storeRequestRejected => _storeRequestRejected.tr;

  static const String _rejectionReasonLabel = 'rejection_reason_label';
  static String get rejectionReasonLabel => _rejectionReasonLabel.tr;

  static const String _storeRejectItemsUnavailable =
      'store_reject_items_unavailable';
  static String get storeRejectItemsUnavailable =>
      _storeRejectItemsUnavailable.tr;

  static const String _storeRejectCantDeliver = 'store_reject_cant_deliver';
  static String get storeRejectCantDeliver => _storeRejectCantDeliver.tr;

  static const String _storeRejectBusy = 'store_reject_busy';
  static String get storeRejectBusy => _storeRejectBusy.tr;

  static const String _notificationKindStoreRequest =
      'notification_kind_store_request';
  static String get notificationKindStoreRequest =>
      _notificationKindStoreRequest.tr;

  static const String _notificationViewStoreRequest =
      'notification_view_store_request';
  static String get notificationViewStoreRequest =>
      _notificationViewStoreRequest.tr;

  static const String _chatWithCustomer = 'chat_with_customer';
  static String get chatWithCustomer => _chatWithCustomer.tr;

  static const String _chatClosed = 'chat_closed';
  static String get chatClosed => _chatClosed.tr;

  static const String _chatEmpty = 'chat_empty';
  static String get chatEmpty => _chatEmpty.tr;

  static const String _chatMessageHint = 'chat_message_hint';
  static String get chatMessageHint => _chatMessageHint.tr;

  static const String _chatSend = 'chat_send';
  static String get chatSend => _chatSend.tr;

  static const String _chatAttachPhoto = 'chat_attach_photo';
  static String get chatAttachPhoto => _chatAttachPhoto.tr;

  static const String _chatRemovePhoto = 'chat_remove_photo';
  static String get chatRemovePhoto => _chatRemovePhoto.tr;

  static const String _chatPhoto = 'chat_photo';
  static String get chatPhoto => _chatPhoto.tr;

  static const String _takePhoto = 'take_photo';
  static String get takePhoto => _takePhoto.tr;

  static const String _chooseFromGallery = 'choose_from_gallery';
  static String get chooseFromGallery => _chooseFromGallery.tr;

  static const String _chatRateLimited = 'chat_rate_limited';
  static String get chatRateLimited => _chatRateLimited.tr;

  static const String _chatImageTooLarge = 'chat_image_too_large';
  static String get chatImageTooLarge => _chatImageTooLarge.tr;

  static const String _notificationKindMessage = 'notification_kind_message';
  static String get notificationKindMessage => _notificationKindMessage.tr;

  static const String _notificationViewChat = 'notification_view_chat';
  static String get notificationViewChat => _notificationViewChat.tr;

  static const String _offer = 'offer';
  static String get offer => _offer.tr;

  static const String _offerHint = 'offer_hint';
  static String get offerHint => _offerHint.tr;

  static const String _addOffer = 'add_offer';
  static String get addOffer => _addOffer.tr;

  static const String _deleteOffer = 'delete_offer';
  static String get deleteOffer => _deleteOffer.tr;

  static const String _deleteOfferConfirmTitle = 'delete_offer_confirm_title';
  static String get deleteOfferConfirmTitle => _deleteOfferConfirmTitle.tr;

  static const String _deleteOfferConfirmMessage =
      'delete_offer_confirm_message';
  static String get deleteOfferConfirmMessage => _deleteOfferConfirmMessage.tr;

  static const String _offerDeleted = 'offer_deleted';
  static String get offerDeleted => _offerDeleted.tr;

  static const String _offerDiscount = 'offer_discount';
  static String get offerDiscount => _offerDiscount.tr;

  static const String _offerDiscountType = 'offer_discount_type';
  static String get offerDiscountType => _offerDiscountType.tr;

  static const String _offerTypePercent = 'offer_type_percent';
  static String get offerTypePercent => _offerTypePercent.tr;

  static const String _offerTypeAmount = 'offer_type_amount';
  static String get offerTypeAmount => _offerTypeAmount.tr;

  static const String _offerStartsAt = 'offer_starts_at';
  static String get offerStartsAt => _offerStartsAt.tr;

  static const String _offerEndsAt = 'offer_ends_at';
  static String get offerEndsAt => _offerEndsAt.tr;

  static const String _offerStartsNow = 'offer_starts_now';
  static String get offerStartsNow => _offerStartsNow.tr;

  static const String _offerNoEnd = 'offer_no_end';
  static String get offerNoEnd => _offerNoEnd.tr;

  static const String _offerClearDate = 'offer_clear_date';
  static String get offerClearDate => _offerClearDate.tr;

  static const String _offerActive = 'offer_active';
  static String get offerActive => _offerActive.tr;

  static const String _offerScheduled = 'offer_scheduled';
  static String get offerScheduled => _offerScheduled.tr;

  static const String _offerExpired = 'offer_expired';
  static String get offerExpired => _offerExpired.tr;

  static const String _offerInvalidDiscount = 'offer_invalid_discount';
  static String get offerInvalidDiscount => _offerInvalidDiscount.tr;

  static const String _offerPercentTooHigh = 'offer_percent_too_high';
  static String get offerPercentTooHigh => _offerPercentTooHigh.tr;

  static const String _offerAmountTooHigh = 'offer_amount_too_high';
  static String get offerAmountTooHigh => _offerAmountTooHigh.tr;

  static const String _offerEndBeforeStart = 'offer_end_before_start';
  static String get offerEndBeforeStart => _offerEndBeforeStart.tr;

  static const String _offerEndInPast = 'offer_end_in_past';
  static String get offerEndInPast => _offerEndInPast.tr;

  static const String _offerSaveFailed = 'offer_save_failed';
  static String get offerSaveFailed => _offerSaveFailed.tr;
}
