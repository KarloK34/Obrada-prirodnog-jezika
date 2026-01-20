import 'package:equatable/equatable.dart';
import '../models/voice_response.dart';

/// State klasa za HomeScreen
class HomeState extends Equatable {
  final bool isRecording;
  final bool isProcessing;
  final bool isCheckingConnection;
  final bool isConnectionHealthy;
  final VoiceProcessResponse? result;
  final String? error;
  final String selectedModel;

  const HomeState({
    this.isRecording = false,
    this.isProcessing = false,
    this.isCheckingConnection = false,
    this.isConnectionHealthy = false,
    this.result,
    this.error,
    this.selectedModel = 'turbo',
  });

  HomeState copyWith({
    bool? isRecording,
    bool? isProcessing,
    bool? isCheckingConnection,
    bool? isConnectionHealthy,
    VoiceProcessResponse? result,
    String? error,
    String? selectedModel,
  }) {
    return HomeState(
      isRecording: isRecording ?? this.isRecording,
      isProcessing: isProcessing ?? this.isProcessing,
      isCheckingConnection: isCheckingConnection ?? this.isCheckingConnection,
      isConnectionHealthy: isConnectionHealthy ?? this.isConnectionHealthy,
      result: result ?? this.result,
      error: error ?? this.error,
      selectedModel: selectedModel ?? this.selectedModel,
    );
  }

  @override
  List<Object?> get props => [
        isRecording,
        isProcessing,
        isCheckingConnection,
        isConnectionHealthy,
        result,
        error,
        selectedModel,
      ];
}
