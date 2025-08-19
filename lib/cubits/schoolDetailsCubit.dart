
import 'package:nms_teacher/data/models/schoolDetails.dart';
import 'package:nms_teacher/data/repositories/schoolDetailsRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class SchooldetailsState  {}

class SchooldetailsInitial extends SchooldetailsState {}

class SchooldetailsFetchInProgress extends SchooldetailsState {}

class SchooldetailsFetchSuccess extends SchooldetailsState {
  final SchoolDetails schoolDetails;

  SchooldetailsFetchSuccess({required this.schoolDetails});
}

class SchooldetailsFetchFailure extends SchooldetailsState {
  final String errorMessage;

  SchooldetailsFetchFailure(this.errorMessage);
}

class SchooldetailsCubit extends Cubit<SchooldetailsState> {
  SchooldetailsCubit() : super(SchooldetailsInitial());

  Future<void> fetchSchooldetails() async {
    emit(SchooldetailsFetchInProgress());
    try {
      emit(
        SchooldetailsFetchSuccess(
          schoolDetails: await Schooldetailsfetch.fetchSchoolDetails(),
        ),
      );
    } catch (e, st) {
      print(st);
      emit(SchooldetailsFetchFailure(e.toString()));
    }
  }
}
