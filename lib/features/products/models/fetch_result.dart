import '../../../core/network/api_exception.dart';

class FetchResult<T> {
  const FetchResult.fresh(this.data) : failure = null;
  const FetchResult.saved(this.data, ApiException this.failure);

  final T data;
  final ApiException? failure;
}
