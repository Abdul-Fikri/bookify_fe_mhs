part of 'layanan_bloc.dart';

abstract class LayananEvent {}

class LayananEventLoad extends LayananEvent {
  LayananEventLoad({
    this.page = 1,
    this.perPage = 20,
    this.q,
  });

  final int page;
  final int perPage;
  final String? q;
}

class LayananEventSave extends LayananEvent {
  final int businessId;
  final Layanan layanan;

  LayananEventSave(this.businessId, this.layanan);
}

class LayananEventUpdate extends LayananEvent {
  final int businessId;
  final Layanan layanan;

  LayananEventUpdate(this.businessId, this.layanan);
}

class LayananEventDelete extends LayananEvent {
  final int businessId;
  final String id;

  LayananEventDelete(this.businessId, this.id);
}
