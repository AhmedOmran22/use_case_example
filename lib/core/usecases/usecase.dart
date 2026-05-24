// lib/core/usecases/usecase.dart

import 'package:equatable/equatable.dart';
import '../result/result.dart';

abstract class UseCase<ReturnType, Params> {
  Future<Result<ReturnType>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
