part of 'business_bloc.dart';

abstract class BusinessEvent {}

class BusinessEventLoad extends BusinessEvent {
  BusinessEventLoad({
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
