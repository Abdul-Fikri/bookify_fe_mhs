part of 'layanan_bloc.dart';

abstract class LayananEvent {}

class LayananEventLoad extends LayananEvent {
  LayananEventLoad({
    this.page = 1,
    this.perPage = 20,
    this.q,
    this.city,
  });

  final int page;
  final int perPage;
  final String? q;
  final String? city;
}