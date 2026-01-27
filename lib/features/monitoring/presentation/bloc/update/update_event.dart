import 'package:equatable/equatable.dart';

abstract class UpdateEvent extends Equatable {
  const UpdateEvent();

  @override
  List<Object> get props => [];
}

class CheckForUpdateEvent extends UpdateEvent {
  final String currentVersion;
  const CheckForUpdateEvent({required this.currentVersion});

  @override
  List<Object> get props => [currentVersion];
}
