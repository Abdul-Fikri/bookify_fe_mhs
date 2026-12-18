part of 'layanan_bloc.dart';

abstract class LayananState {}

class LayananStateInitial extends LayananState {}

class LayananStateLoading extends LayananState {}

class LayananStateLoaded extends LayananState {
  LayananStateLoaded(this.result);

  final PaginatedResponse<Layanan> result;
}

class LayananStateSaved extends LayananState {
  LayananStateSaved(this.message);

  final String message;
}

class LayananStateUpdated extends LayananState {
  LayananStateUpdated(this.layanan);

  final Layanan layanan;
}

class LayananStateDeleted extends LayananState {
  LayananStateDeleted(this.message);

  final String message;
}

class LayananStateError extends LayananState {
  LayananStateError(this.message);

  final String message;
}
