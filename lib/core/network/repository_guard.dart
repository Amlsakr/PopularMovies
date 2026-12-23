import 'package:dio/dio.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/interceptors/dio_exception_mapper.dart';
import 'package:popular_movies/core/network/network_info.dart';

Future<Result<T>> guardRemoteCall<T>({
  NetworkInfo? networkInfo,
  required Future<T> Function() action,
}) async {
  if (networkInfo != null && !await networkInfo.isConnected) {
    return const Result.error(NetworkFailure());
  }

  try {
    final data = await action();
    return Result.success(data);
  } on DioException catch (e) {
    final failure = e.error is Failure ? e.error! as Failure : e.toFailure();
    return Result.error(failure);
  } on Failure catch (failure) {
    return Result.error(failure);
  } catch (e) {
    return Result.error(UnknownFailure(e.toString()));
  }
}
