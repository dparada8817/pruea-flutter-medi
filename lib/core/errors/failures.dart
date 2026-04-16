import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

class InvalidStateTransitionFailure extends Failure {
  const InvalidStateTransitionFailure(super.message);
}

class CancellationBlockedFailure extends Failure {
  const CancellationBlockedFailure(super.message);
}

class RescheduleLimitFailure extends Failure {
  const RescheduleLimitFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
