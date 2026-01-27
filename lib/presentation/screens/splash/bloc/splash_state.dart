import 'package:equatable/equatable.dart';

abstract class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object> get props => [];
}

class SplashInitial extends SplashState {}

class SplashLoading extends SplashState {}

class SplashBlockUpdate extends SplashState {}

class SplashShowUpdateMessage extends SplashState {
  final String latestVersion;

  const SplashShowUpdateMessage(this.latestVersion);

  @override
  List<Object> get props => [latestVersion];
}

class SplashDone extends SplashState {
  final bool canNavigate;

  const SplashDone({this.canNavigate = true});
  @override
  List<Object> get props => [canNavigate];
}

class SplashFoundersAvailable extends SplashState {}

class SplashFoundersSuccess extends SplashState {
  final int slotNumber;
  const SplashFoundersSuccess(this.slotNumber);
  @override
  List<Object> get props => [slotNumber];
}
