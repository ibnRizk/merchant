import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/store_requests/domain/entities/store_request.dart';
import 'package:ssm_merchant/features/store_requests/domain/repos/store_requests_repository.dart';

export '../../helpers/fake_dio_consumer.dart';

StoreRequest aStoreRequest(
  int id, {
  StoreRequestStatus status = StoreRequestStatus.pending,
  List<StoreRequestImage> images = const <StoreRequestImage>[],
  double? deliveryFee = 10,
}) => StoreRequest(
  id: id,
  status: status,
  requestText: '2 milk, 1 bread',
  images: images,
  imagesCount: images.length,
  deliveryFee: deliveryFee,
);

const StoreRequestQuote aStoreQuote = StoreRequestQuote(
  itemsAmount: 80,
  summary: '2 milk, 1 bread',
);

StoreRequestsPage aPage(
  List<StoreRequest> requests, {
  int page = 1,
  int totalSize = -1,
}) => StoreRequestsPage(
  requests: requests,
  page: page,
  limit: 15,
  totalSize: totalSize < 0 ? requests.length : totalSize,
);

class FakeStoreRequestsRepository implements StoreRequestsRepository {
  final Map<int, Either<Failure, StoreRequestsPage>> pages =
      <int, Either<Failure, StoreRequestsPage>>{
        1: Right(
          aPage(<StoreRequest>[
            aStoreRequest(9),
            aStoreRequest(7),
            aStoreRequest(6, status: StoreRequestStatus.quoted),
          ]),
        ),
      };
  Either<Failure, StoreRequest> requestResult = Right(aStoreRequest(9));
  Either<Failure, Unit> quoteResult = const Right(unit);
  Either<Failure, Unit> rejectResult = const Right(unit);

  /// Per image key; images not listed load `[1, 2, 3]`.
  final Map<String, Either<Failure, Uint8List>> imageResults =
      <String, Either<Failure, Uint8List>>{};

  /// When set, `getRequest` waits for it (to test overlapping reads).
  Future<Either<Failure, StoreRequest>>? pendingRequest;

  final List<int> pageCalls = <int>[];
  int requestCalls = 0;
  final List<String> imageCalls = <String>[];
  final List<StoreRequestQuote> quotes = <StoreRequestQuote>[];
  final List<String> rejects = <String>[];

  @override
  Future<Either<Failure, StoreRequestsPage>> getRequests({int page = 1}) async {
    pageCalls.add(page);
    return pages[page] ?? Right(aPage(const <StoreRequest>[], page: page));
  }

  @override
  Future<Either<Failure, StoreRequest>> getRequest(int id) async {
    requestCalls++;
    return pendingRequest ?? requestResult;
  }

  @override
  Future<Either<Failure, Uint8List>> getImage(
    int requestId,
    StoreRequestImage image,
  ) async {
    imageCalls.add(image.key);
    return imageResults[image.key] ?? Right(Uint8List.fromList(<int>[1, 2, 3]));
  }

  @override
  Future<Either<Failure, StoreRequest>> sendQuote(
    StoreRequest request,
    StoreRequestQuote quote,
  ) async {
    quotes.add(quote);
    return quoteResult.map(
      (_) => request.quoted(quote, at: DateTime(2026, 12, 14, 10)),
    );
  }

  @override
  Future<Either<Failure, StoreRequest>> reject(
    StoreRequest request, {
    String reason = '',
  }) async {
    rejects.add(reason);
    return rejectResult.map((_) => request.rejected(reason: reason));
  }
}
