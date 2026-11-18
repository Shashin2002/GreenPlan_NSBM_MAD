import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

/// Base class for all use cases.
/// Use cases represent application-specific business rules.
/// They orchestrate the flow of data to and from entities,
/// and direct those entities to use their enterprise-wide business rules.
// Injectable contract shared by production implementations and test doubles.
// ignore: one_member_abstracts
abstract class UseCase<Result, Params> {
  /// Execute the use case with given parameters.
  /// Returns Either<Failure, Result> for functional error handling.
  Future<Either<Failure, Result>> call(Params params);
}

/// Use this when the use case doesn't require any parameters.
class NoParams {
  const NoParams();
}

/// Base class for stream-based use cases (real-time data).
// Injectable contract shared by production implementations and test doubles.
// ignore: one_member_abstracts
abstract class StreamUseCase<Result, Params> {
  Stream<Either<Failure, Result>> call(Params params);
}

/// Base class for synchronous use cases.
// Injectable contract shared by production implementations and test doubles.
// ignore: one_member_abstracts
abstract class SyncUseCase<Result, Params> {
  Either<Failure, Result> call(Params params);
}
