import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/home_state.dart';
import '../services/recording_service.dart';
import '../services/api_service.dart';

/// Cubit za upravljanje stanjem HomeScreen-a
class HomeCubit extends Cubit<HomeState> {
  final RecordingService _recordingService = RecordingService();
  final ApiService _apiService = ApiService();

  HomeCubit() : super(const HomeState());

  Future<void> startRecording() async {
    final started = await _recordingService.startRecording();
    if (started) {
      emit(state.copyWith(
        isRecording: true,
        result: null,
        error: null,
      ));
    } else {
      showError('Ne mogu započeti snimanje. Provjerite dozvole za mikrofon.');
    }
  }

  Future<void> stopRecording() async {
    final audioFile = await _recordingService.stopRecording();

    emit(state.copyWith(isRecording: false));

    if (audioFile == null) {
      showError('Greška pri snimanju audio datoteke.');
      return;
    }

    // Pošalji na backend za obradu
    emit(state.copyWith(
      isProcessing: true,
      error: null,
    ));

    try {
      final result = await _apiService.processVoice(audioFile, state.selectedModel);
      emit(state.copyWith(
        result: result,
        isProcessing: false,
        error: null,
      ));
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(
        error: errorMessage,
        isProcessing: false,
      ));
      showError(errorMessage);
    }
  }

  Future<void> checkConnection() async {
    emit(state.copyWith(
      isCheckingConnection: true,
      error: null,
    ));

    final isHealthy = await _apiService.checkHealth();

    if (!isHealthy) {
      showError(
        'Backend server nije dostupan.\n'
        'Provjerite je li server pokrenut i IP adresa ispravna.',
      );
    } else {
      // Success - clear any previous errors
      emit(state.copyWith(error: null, isConnectionHealthy: true));
    }

    emit(state.copyWith(isCheckingConnection: false));
  }

  void showError(String message) {
    emit(state.copyWith(error: message));
  }

  void clearError() {
    emit(state.copyWith(error: null));
  }

  void setSelectedModel(String model) {
    emit(state.copyWith(selectedModel: model));
  }

  @override
  Future<void> close() {
    _recordingService.dispose();
    return super.close();
  }
}
