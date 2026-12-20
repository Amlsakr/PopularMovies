import 'failure.dart';

sealed class Result<T> {
  const Result();

  const factory Result.success(T value) = Success<T>;

  const factory Result.error(Failure failure) = ResultError<T>;

  S when<S>({
    required S Function(T data) success,
    required S Function(Failure failure) error,
  }) {
    return switch (this) {
      Success<T>(:final data) => success(data),
      ResultError<T>(:final failure) => error(failure),
    };
  }

  Result<S> map<S>(S Function(T data) transform) => switch (this) {
    Success<T>(:final data) => Success(transform(data)),
    ResultError<T>(:final failure) => ResultError(failure),
  };

  Result<S> flatMap<S>(Result<S> Function(T data) transform) => switch (this) {
    Success<T>(:final data) => transform(data),
    ResultError<T>(:final failure) => ResultError(failure),
  };

  bool get isSuccess => this is Success<T>;

  bool get isError => this is ResultError<T>;

  T? get valueOrNull => switch (this) {
    Success<T>(:final data) => data,
    ResultError<T>() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Success<T>() => null,
    ResultError<T>(:final failure) => failure,
  };
}

class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);
}

class ResultError<T> extends Result<T> {
  final Failure failure;

  const ResultError(this.failure);
}
