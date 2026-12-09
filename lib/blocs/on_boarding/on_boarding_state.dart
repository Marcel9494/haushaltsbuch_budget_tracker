import '../../data/enums/onboarding_step_status.dart';

class OnboardingState {
  final int step;
  final int totalSteps;
  final bool finished;
  final String message;

  double get progress => step / totalSteps;

  /// Status des Schritts mit dem Index [stepIndex] (0 = Ausgabekategorien, 1 = Einnahmekategorien, 2 = Dashboard).
  ///
  /// Schritte vor dem aktuellen [step] sind erledigt, der aktuelle Schritt läuft,
  /// alle weiteren stehen noch aus.
  OnboardingStepStatus statusOfStep(int stepIndex) {
    if (stepIndex < step) {
      return OnboardingStepStatus.completed;
    }
    if (stepIndex == step && finished == false) {
      return OnboardingStepStatus.inProgress;
    }
    return OnboardingStepStatus.pending;
  }

  const OnboardingState({
    required this.step,
    required this.totalSteps,
    required this.finished,
    required this.message,
  });

  OnboardingState copyWith({
    int? step,
    bool? finished,
    String? message,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      totalSteps: totalSteps,
      finished: finished ?? this.finished,
      message: message ?? this.message,
    );
  }
}
