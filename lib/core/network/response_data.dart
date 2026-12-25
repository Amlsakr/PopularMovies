import 'package:dio/dio.dart';
import 'package:popular_movies/core/error/failure.dart';

T requireResponseData<T>(
  Response<T> response, {
  required String emptyResponseMessage,
}) {
  final data = response.data;
  if (data == null) throw ServerFailure(emptyResponseMessage);
  return data;
}
