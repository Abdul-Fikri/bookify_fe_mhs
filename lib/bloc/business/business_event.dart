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

class BusinessEventLoadDetail extends BusinessEvent {
  final int id;

  BusinessEventLoadDetail(this.id);
}

class BusinessEventSave extends BusinessEvent {
  final Business business;
  
  BusinessEventSave(this.business);
}

class BusinessEventUpdate extends BusinessEvent {
  final Business business;

  BusinessEventUpdate(this.business);
}

class BusinessEventDelete extends BusinessEvent{
  final String id;
  BusinessEventDelete(this.id);
}