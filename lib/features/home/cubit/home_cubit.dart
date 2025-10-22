import 'package:bloc/bloc.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  void loadSkills() async {
    emit(HomeLoading());
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      final skills = [
        {'title': 'Web Development', 'category': 'Programming'},
        {'title': 'Graphic Design', 'category': 'Design'},
        {'title': 'Mobile App Development', 'category': 'Programming'},
        {'title': 'Digital Marketing', 'category': 'Marketing'},
        {'title': 'Photography', 'category': 'Creative'},
        {'title': 'Content Writing', 'category': 'Writing'},
      ];
      emit(HomeLoaded(skills));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}