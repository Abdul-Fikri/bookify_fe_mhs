import 'package:bloc/bloc.dart';
import 'package:bookify_fe_mhs/models/paginated_response.dart';
import 'package:bookify_fe_mhs/models/layanan.dart';

part 'layanan_event.dart';
part 'layanan_state.dart';

class LayananBloc extends Bloc<LayananEvent, LayananState> {
  LayananBloc() : super(LayananStateInitial());
}
