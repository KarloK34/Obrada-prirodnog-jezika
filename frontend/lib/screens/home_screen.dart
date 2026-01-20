import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/recording_button_widget.dart';
import '../widgets/status_text_widget.dart';
import '../widgets/model_selection_dialog.dart';
import '../widgets/connection_check_button.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/transcript_card.dart';
import '../widgets/entities_card.dart';
import '../widgets/keywords_card.dart';

/// Glavni ekran aplikacije s gumbom za snimanje i prikazom rezultata
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _showModelSelectionDialog(BuildContext context, HomeCubit cubit, String currentModel) async {
    await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return ModelSelectionDialog(
          selectedModel: currentModel,
          onModelSelected: (model) {
            cubit.setSelectedModel(model);
          },
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('VoiceBrief'),
          centerTitle: true,
          elevation: 2,
        ),
        body: BlocConsumer<HomeCubit, HomeState>(
          listener: (context, state) {
            // Prikaži SnackBar za greške
            if (state.error != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error!),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 5),
                ),
              );
            }
            // Prikaži SnackBar za uspješnu provjeru veze
            if (!state.isCheckingConnection && state.isConnectionHealthy && state.error == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✓ Backend server je dostupan!'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          listenWhen: (previous, current) {
            return previous.isCheckingConnection == true && 
                   current.isCheckingConnection == false;
          },
          builder: (context, state) {
            final cubit = context.read<HomeCubit>();
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Gumb za snimanje
                  const SizedBox(height: 40),
                  RecordingButtonWidget(
                    isRecording: state.isRecording,
                    onTap: state.isRecording
                        ? () => cubit.stopRecording()
                        : () => cubit.startRecording(),
                  ),
                  const SizedBox(height: 20),

                  // Status tekst
                  StatusTextWidget(
                    isRecording: state.isRecording,
                    isProcessing: state.isProcessing,
                    isCheckingConnection: state.isCheckingConnection,
                  ),

                  // Gumb za izbor Whisper modela
                  if (!state.isRecording && !state.isProcessing)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: OutlinedButton.icon(
                        onPressed: () => _showModelSelectionDialog(
                          context,
                          cubit,
                          state.selectedModel,
                        ),
                        icon: const Icon(Icons.settings),
                        label: Text('Whisper Model: ${state.selectedModel}'),
                      ),
                    ),

                  // Gumb za provjeru veze
                  if (!state.isRecording && !state.isProcessing)
                    ConnectionCheckButton(
                      isCheckingConnection: state.isCheckingConnection,
                      onPressed: () => cubit.checkConnection(),
                    ),

                  // Indikator obrade
                  if (state.isProcessing)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Center(child: CircularProgressIndicator()),
                    ),

                  // Greška
                  if (state.error != null)
                    ErrorDisplayWidget(error: state.error!),

                  // Rezultati
                  if (state.result != null && !state.isRecording && !state.isProcessing) ...[
                    const SizedBox(height: 16),
                    TranscriptCard(transcript: state.result!.transcript),
                    const SizedBox(height: 16),
                    EntitiesCard(entities: state.result!.entities),
                    if (state.result!.entities.isNotEmpty)
                      const SizedBox(height: 16),
                    KeywordsCard(keywords: state.result!.keywords),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
