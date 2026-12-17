part of 'layanan_bloc.dart';

abstract class LayananState {}

class LayananStateInitial extends LayananState {}

class LayananStateLoading extends LayananState {}

class LayananStateLoaded extends LayananState {
  LayananStateLoaded(this.result);

  final PaginatedResponse<Layanan> result;
}

class LayananStateError extends LayananState {
  LayananStateError(this.message);

  final String message;
}
