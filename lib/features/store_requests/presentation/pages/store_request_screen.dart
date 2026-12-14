import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/locale/locale_cubit.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../core/realtime/realtime_event.dart';
import '../../../../core/utils/bidi_text.dart';
import '../../../../core/utils/request_time.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/launch_url_method.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/back_title_bar.dart';
import '../../../../core/widgets/brand_snack_bar.dart';
import '../../../../core/widgets/quote_totals.dart';
import '../../../../core/widgets/realtime_listener.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/status_views.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../app_config/presentation/cubit/app_config_cubit.dart';
import '../../domain/entities/store_request.dart';
import '../cubit/request/store_request_cubit.dart';
import '../utils/store_request_display.dart';
import '../widgets/reject_store_request_sheet.dart';
import '../widgets/store_quote_form.dart';
import '../widgets/store_request_photos.dart';

/// One customer request: what the customer wrote and photographed, where
/// to deliver, the price with what the customer will pay, and the
/// rejection. [StoreRequestCubit] is provided by the route.
class StoreRequestScreen extends StatelessWidget {
  const StoreRequestScreen({super.key, required this.requestId});

  final int requestId;

  void _onNotice(BuildContext context, StoreRequestState state) {
    switch (state is StoreRequestLoaded ? state.notice : null) {
      case StoreQuoteSentNotice():
        showBrandSnackBar(context, Strings.quoteSent);
      case StoreRequestRejectedNotice():
        showBrandSnackBar(context, Strings.storeRequestRejected);
      case StoreQuoteInvalidNotice(:final error):
        showBrandSnackBar(context, error.message, isError: true);
      case StoreRequestNotActionableNotice():
        showBrandSnackBar(
          context,
          Strings.storeRequestNotActionable,
          isError: true,
          duration: const Duration(seconds: 4),
        );
      case StoreRequestFailureNotice(:final message):
        showBrandSnackBar(context, message, isError: true);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleCubit>();
    final StoreRequestCubit cubit = context.read<StoreRequestCubit>();

    return Scaffold(
      backgroundColor: context.colors.background,
      body: BlocListener<StoreRequestCubit, StoreRequestState>(
        listenWhen: (StoreRequestState previous, StoreRequestState current) =>
            current is StoreRequestLoaded &&
            current.notice != null &&
            !identical(
              previous is StoreRequestLoaded ? previous.notice : null,
              current.notice,
            ),
        listener: _onNotice,
        // The customer accepting, declining or cancelling arrives as a
        // notification; the request is re-read when one may concern it.
        child: RealtimeListener(
          when: (RealtimeEvent event) => event.concernsStoreRequest(requestId),
          onEvent: () => cubit.refresh(),
          child: SafeArea(
            child: RefreshIndicator(
              onRefresh: cubit.refresh,
              color: context.colors.primary,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: <Widget>[
                  BackTitleBar(
                    title:
                        '${Strings.pharmacyRequestPrefix}${'#$requestId'.ltrIsolated}',
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<StoreRequestCubit, StoreRequestState>(
                    builder: (BuildContext context, StoreRequestState state) =>
                        switch (state) {
                          StoreRequestLoading() => const SectionLoadingView(),
                          StoreRequestLoadFailure(:final message) =>
                            RetryErrorView(
                              message: message,
                              onRetry: () => cubit.load(requestId),
                            ),
                          StoreRequestLoaded() => _RequestBody(state: state),
                        },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestBody extends StatelessWidget {
  const _RequestBody({required this.state});

  final StoreRequestLoaded state;

  Future<void> _reject(BuildContext context) async {
    final StoreRequestCubit cubit = context.read<StoreRequestCubit>();
    final String? reason = await showRejectStoreRequestSheet(context);
    if (reason == null || cubit.isClosed) return;
    cubit.reject(reason: reason);
  }

  Future<void> _openMaps(double latitude, double longitude) => launchUrl(
    Uri.https('www.google.com', '/maps/search/', <String, String>{
      'api': '1',
      'query': '$latitude,$longitude',
    }),
    mode: LaunchMode.externalApplication,
  );

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final StoreRequestCubit cubit = context.read<StoreRequestCubit>();
    final StoreRequest request = state.request;
    final String currency = request.currency.isNotEmpty
        ? request.currency
        : context.currency;
    final String locale = Localizations.localeOf(context).languageCode;
    final (Color pillBackground, Color pillText) = request.status.pillColors(
      colors,
    );
    final TextStyle body = TextStyle(
      fontFamily: 'Cairo',
      fontSize: 13.5,
      color: colors.textPrimary,
    );
    final TextStyle muted = body.copyWith(
      fontSize: 12.5,
      color: colors.textSecondary,
    );
    final DateTime? submittedAt = request.submittedAt;
    final StoreRequestQuote? quote = request.quote;
    final DateTime? expiresAt = request.quoteExpiresAt;
    final int? orderId = request.orderId;
    final String rejectionReason = request.readableRejectionReason;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Customer, status, and what they asked for.
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      request.customerName.isEmpty
                          ? Strings.customerLabel
                          : request.customerName.bidiIsolated,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusPill(
                    label: request.status.label,
                    background: pillBackground,
                    textColor: pillText,
                  ),
                ],
              ),
              if (submittedAt != null)
                Text(formatRequestTime(submittedAt, locale), style: muted),
              if (request.customerPhone.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => makePhoneCall(
                      phoneNumber: request.customerPhone,
                      context: context,
                    ),
                    icon: const Icon(Icons.call_outlined, size: 18),
                    label: Text(request.customerPhone.ltrIsolated),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primary,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              if (request.requestText.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(Strings.storeRequestText, style: muted),
                const SizedBox(height: 2),
                Text(request.requestText.bidiIsolated, style: body),
              ],
            ],
          ),
        ),
        if (request.images.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SectionTitle(Strings.storeRequestPhotos),
                const SizedBox(height: 10),
                StoreRequestPhotos(
                  images: request.images,
                  loads: state.images,
                  onRetry: cubit.loadImage,
                ),
              ],
            ),
          ),
        ],
        // Where to deliver.
        if (request.deliveryAddress.isNotEmpty ||
            request.deliveryNote.isNotEmpty ||
            request.hasLocation) ...<Widget>[
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SectionTitle(Strings.deliveryAddressLabel),
                const SizedBox(height: 6),
                if (request.deliveryAddress.isNotEmpty)
                  Text(request.deliveryAddress.bidiIsolated, style: body),
                if (request.deliveryNote.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(Strings.deliveryNoteLabel, style: muted),
                  Text(request.deliveryNote.bidiIsolated, style: body),
                ],
                if (request.hasLocation)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () =>
                          _openMaps(request.latitude!, request.longitude!),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: Text(Strings.openInMaps),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.primary,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        // The price: a form while it waits for one, else what was sent.
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionTitle(Strings.priceQuote),
              const SizedBox(height: 4),
              if (request.status.canQuote) ...<Widget>[
                Text(Strings.storeQuoteHint, style: muted),
                const SizedBox(height: 12),
                StoreQuoteForm(
                  currency: currency,
                  deliveryFee: request.deliveryFee,
                  isSending: state.isSending,
                  onSubmit: cubit.sendQuote,
                ),
              ] else if (quote != null) ...<Widget>[
                if (request.status == StoreRequestStatus.quoted)
                  Text(
                    request.isQuoteExpired(DateTime.now())
                        ? Strings.quoteExpiredHint
                        : Strings.storeQuoteWaitingForCustomer,
                    style: muted,
                  ),
                const SizedBox(height: 8),
                if (quote.summary.isNotEmpty)
                  Text(quote.summary.bidiIsolated, style: body),
                if (quote.merchantNote.isNotEmpty)
                  Text(quote.merchantNote.bidiIsolated, style: muted),
                const SizedBox(height: 12),
                QuoteTotals(
                  itemsLabel: Strings.itemsAmount,
                  items: quote.itemsAmount,
                  deliveryFee: request.deliveryFee,
                  total: request.customerTotal,
                  currency: currency,
                ),
                if (expiresAt != null &&
                    request.status == StoreRequestStatus.quoted) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    '${Strings.quoteExpiresAt}: '
                    '${formatRequestTime(expiresAt, locale)}',
                    style: muted,
                  ),
                ],
              ] else
                Text(Strings.storeRequestClosed, style: muted),
              if (rejectionReason.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  '${Strings.rejectionReasonLabel}: '
                  '${rejectionReason.bidiIsolated}',
                  style: muted,
                ),
              ],
            ],
          ),
        ),
        if (request.status.canReject) ...<Widget>[
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: OutlinedButton(
              onPressed: state.isSending ? null : () => _reject(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                Strings.rejectPharmacyRequest,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
        if (request.status == StoreRequestStatus.converted &&
            orderId != null) ...<Widget>[
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: FilledButton(
              onPressed: () => context.pushNamed(
                AppRoutes.orderDetailsName,
                pathParameters: <String, String>{'id': '$orderId'},
              ),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                '${Strings.viewConvertedOrder} ${'#$orderId'.ltrIsolated}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
